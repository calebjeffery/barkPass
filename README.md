# barkPass

Pure **Bash** + **Podman** SSH test lab mimicking Authy-**style** post-login MFA (not Authy APIs).

Flow on `woof-test-barkpass`:

1. System SSH password login
2. `barkPass password:` prompt (ForceCommand gate)
3. Interactive `bash`

## Requirements

- Podman
- Bash
- OpenSSH client (`ssh`)
- `timeout` (coreutils)

## Quick start

```bash
./scripts/verify.sh
```

## Test hosts

| Container | SSH alias | Port | User | Notes |
|-----------|-----------|------|------|-------|
| `woof-test-basic` | `woof-test-basic` | 2222 | `test` | Password auth only |
| `woof-test-barkpass` | `woof-test-barkpass` | 2223 | `test` | + barkPass gate |

Secrets in [`config/expected.env`](config/expected.env) — **lab only**.

## woofSSH integration

Set `BARKPASS_ROOT` to this directory. woofSSH `test/podman/*.ps1` delegate here.

Repository: https://github.com/calebjeffery/barkPass
