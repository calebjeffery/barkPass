#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

bash "${ROOT}/scripts/podman-up.sh"
trap 'bash "${ROOT}/scripts/podman-down.sh"' EXIT

bash "${ROOT}/tests/barkpass-prompt.test.sh"
echo "barkPass verify.sh: OK"
