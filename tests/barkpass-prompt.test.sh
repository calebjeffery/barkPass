#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=/dev/null
source "${ROOT}/config/expected.env"

SSH_OPTS=(-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR)

askpass_file=""
askpass_idx_file=""
cleanup() {
	rm -f "${askpass_file}" "${askpass_idx_file}"
}

make_ssh_askpass() {
	local password="$1"
	askpass_file="$(mktemp)"
	askpass_idx_file="$(mktemp)"
	cat >"${askpass_file}" <<EOF
#!/usr/bin/env bash
echo '${password}'
EOF
	chmod +x "${askpass_file}"
}

ssh_basic() {
	local port="$1"
	local remote_cmd="$2"
	make_ssh_askpass "${SSH_PASSWORD}"
	trap cleanup RETURN
	export SSH_ASKPASS="${askpass_file}"
	export SSH_ASKPASS_REQUIRE=force
	export DISPLAY="${DISPLAY:-:0}"
	if command -v timeout >/dev/null 2>&1; then
		timeout 30 ssh "${SSH_OPTS[@]}" -p "${port}" "${SSH_USER}@127.0.0.1" "${remote_cmd}"
	else
		ssh "${SSH_OPTS[@]}" -p "${port}" "${SSH_USER}@127.0.0.1" "${remote_cmd}"
	fi
}

ssh_barkpass() {
	local barkpass_pw="$1"
	shift
	local remote_lines=("$@")
	make_ssh_askpass "${SSH_PASSWORD}"
	trap cleanup RETURN
	export SSH_ASKPASS="${askpass_file}"
	export SSH_ASKPASS_REQUIRE=force
	export DISPLAY="${DISPLAY:-:0}"
	{
		printf '%s\n' "${barkpass_pw}"
		printf '%s\n' "${remote_lines[@]}"
	} | if command -v timeout >/dev/null 2>&1; then
		timeout 30 ssh "${SSH_OPTS[@]}" -tt -p "${BARKPASS_PORT}" "${SSH_USER}@127.0.0.1"
	else
		ssh "${SSH_OPTS[@]}" -tt -p "${BARKPASS_PORT}" "${SSH_USER}@127.0.0.1"
	fi
}

echo "== basic host: Debian check =="
out="$(ssh_basic "${BASIC_PORT}" 'cat /etc/debian_version && uname -s')"
echo "${out}" | grep -qE 'bookworm|12|Debian'
echo "${out}" | grep -q 'Linux'

echo "== barkpass host: prompt order =="
transcript="$(mktemp)"
trap 'rm -f "${transcript}"; cleanup' EXIT

make_ssh_askpass "${SSH_PASSWORD}"
export SSH_ASKPASS="${askpass_file}"
export SSH_ASKPASS_REQUIRE=force
export DISPLAY="${DISPLAY:-:0}"

set +e
if command -v timeout >/dev/null 2>&1; then
	timeout 10 ssh "${SSH_OPTS[@]}" -tt -p "${BARKPASS_PORT}" "${SSH_USER}@127.0.0.1" 'exit' >"${transcript}" 2>&1 || true
else
	ssh "${SSH_OPTS[@]}" -tt -p "${BARKPASS_PORT}" "${SSH_USER}@127.0.0.1" 'exit' >"${transcript}" 2>&1 || true
fi
set -e

grep -q 'barkPass password:' "${transcript}" || {
	echo "Expected barkPass password prompt in transcript:" >&2
	cat "${transcript}" >&2
	exit 1
}

echo "== barkpass host: success path =="
result="$(ssh_barkpass "${BARKPASS_PASSWORD}" 'echo BARKPASS_OK' 'exit')"
echo "${result}" | grep -q 'BARKPASS_OK'

echo "== barkpass host: failure path =="
set +e
bad="$(ssh_barkpass 'wrong-secret' 'echo should-not-run' 'exit' 2>&1)"
set -e
echo "${bad}" | grep -qi 'authentication failed'

echo "All barkPass prompt tests passed."
