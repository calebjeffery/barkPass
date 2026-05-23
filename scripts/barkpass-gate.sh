#!/usr/bin/env bash
set -euo pipefail

expected="${BARKPASS_PASSWORD:-barkpass-test}"

printf 'barkPass password: '
IFS= read -r answer || true
if [[ "${answer}" != "${expected}" ]]; then
	printf 'barkPass: authentication failed\n' >&2
	exit 1
fi

# Ready marker for woofSSH (post-login app auth complete)
printf 'woof\n'
exec bash -l
