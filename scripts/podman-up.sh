#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=/dev/null
source "${ROOT}/config/expected.env"

if [[ -z "${PODMAN:-}" ]]; then
	if command -v podman >/dev/null 2>&1; then
		PODMAN=podman
	elif command -v podman.exe >/dev/null 2>&1; then
		PODMAN=podman.exe
	elif [[ -x "/c/Program Files/RedHat/Podman/podman.exe" ]]; then
		PODMAN="/c/Program Files/RedHat/Podman/podman.exe"
	elif [[ -x "/mnt/c/Program Files/RedHat/Podman/podman.exe" ]]; then
		PODMAN="/mnt/c/Program Files/RedHat/Podman/podman.exe"
	else
		echo "podman not found; set PODMAN to your podman executable" >&2
		exit 127
	fi
fi
IMAGE_BASIC="localhost/woof-ssh-basic:latest"
IMAGE_BARKPASS="localhost/woof-ssh-barkpass:latest"
CONTAINER_BASIC="woof-test-basic"
CONTAINER_BARKPASS="woof-test-barkpass"

"${PODMAN}" build -f "${ROOT}/podman/Containerfile.sshd-basic" -t "${IMAGE_BASIC}" "${ROOT}"
"${PODMAN}" build -f "${ROOT}/podman/Containerfile.sshd-barkpass" -t "${IMAGE_BARKPASS}" "${ROOT}"

"${PODMAN}" rm -f "${CONTAINER_BASIC}" "${CONTAINER_BARKPASS}" 2>/dev/null || true

"${PODMAN}" run -d --name "${CONTAINER_BASIC}" \
	-p "127.0.0.1:${BASIC_PORT}:22" \
	"${IMAGE_BASIC}"

"${PODMAN}" run -d --name "${CONTAINER_BARKPASS}" \
	-p "127.0.0.1:${BARKPASS_PORT}:22" \
	-e "BARKPASS_PASSWORD=${BARKPASS_PASSWORD}" \
	"${IMAGE_BARKPASS}"

echo "Started ${CONTAINER_BASIC} on 127.0.0.1:${BASIC_PORT}"
echo "Started ${CONTAINER_BARKPASS} on 127.0.0.1:${BARKPASS_PORT}"

# Wait for sshd and published ports
for _ in $(seq 1 30); do
	if "${PODMAN}" exec "${CONTAINER_BASIC}" pgrep sshd >/dev/null 2>&1; then
		break
	fi
	sleep 1
done
sleep 2
