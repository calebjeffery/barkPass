#!/usr/bin/env bash
set -euo pipefail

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
CONTAINER_BASIC="woof-test-basic"
CONTAINER_BARKPASS="woof-test-barkpass"

"${PODMAN}" rm -f "${CONTAINER_BASIC}" "${CONTAINER_BARKPASS}" 2>/dev/null || true
echo "Removed ${CONTAINER_BASIC} and ${CONTAINER_BARKPASS}"
