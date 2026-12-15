# aws-devsecops-infra

Reusable Terraform modules and environment composition for AWS: VPC/networking today,
EKS next. Plan-only CI, linting, and a Floci-first local workflow — £0 until M2.

## Layout

```
modules/network   # VPC + public/private subnets + routing (inputs validated, outputs mapped by AZ)
modules/eks       # skeleton — full implementation in M4 (see roadmap)
envs/dev|prod     # thin roots; all config via tfvars; backend stub ready for M2
```

## Quickstart (Floci, no AWS account needed)

```bash
floci start
eval "$(make floci-env)"
make init ENV=dev
make plan ENV=dev
```
> **Note:** The AWS provider requires *some* credential shape to exist before
> it will skip validation, even in CI mode (`-var ci=true`). The dummy creds
> above satisfy this. If you see "No valid credential sources found", your
> env vars were lost (new shell, reboot, etc.) — re-run `eval "$(make floci-env)"`.

## Quickstart (real AWS, from M2)

```bash
aws configure   # or SSO
make init ENV=prod && make plan ENV=prod
```

## Troubleshooting: Fedora + Podman

This repo assumes an AWS-shaped local toolchain. On Fedora the defaults differ
from Ubuntu/WSL in four ways. All fixes below were verified on Fedora 43 with
rootless Podman.

### 1. Use the Podman shim, not real Docker

Fedora ships Podman as the default, rootless, daemonless container engine.
Installing `docker-ce` on top is redundant and fights the OS. The shim is all
Floci needs:

```bash
sudo dnf install podman-docker
```

### 2. Enable the rootless Podman socket

Floci talks to a Docker-style API. On Fedora that socket exists but is disabled
by default:

```bash
systemctl --user enable --now podman.socket
ls -l /run/user/$(id -u)/podman/podman.sock   # verify it exists
```

### 3. Short-name resolution fails in non-interactive shells

Fedora's default `registries.conf` lists both `docker.io` and `quay.io` as
unqualified-search registries. When Podman has to choose between them in a
script or CI job (no TTY), it fails with:

```
Error: short-name resolution enforced but cannot prompt without a TTY
```

Fix: pin a single search registry for the user:

```bash
mkdir -p ~/.config/containers
cat > ~/.config/containers/registries.conf <<'EOF'
unqualified-search-registries = ["docker.io"]
EOF
```

### 4. Point Floci at the Podman socket

Floci's default Docker host is `/var/run/docker.sock`, which doesn't exist for
a rootless user:

```bash
export DOCKER_HOST=unix:///run/user/$(id -u)/podman/podman.sock
```

Persist it in `~/.bashrc` (or `~/.config/floci/application.yml` with
`floci.docker.docker-host`) so every new shell picks it up.

### Verifying the fix

```bash
floci start
floci doctor
```

`floci doctor` should report all checks green. The one warning you may see —
`Docker 5.8.11 is below the recommended minimum (20.10)` — is a false positive:
doctor is reading Podman's version string as if it were Docker's. Safe to ignore.

### AWS CLI against Floci

Floci uses dummy credentials. Create a named profile so you don't pollute your
default AWS config:

```bash
aws configure --profile floci
# Access Key: test, Secret Key: test, region: eu-west-2
```

Then always pass `--profile floci --endpoint-url=http://localhost:4566` (or
export `AWS_PROFILE=floci` and `AWS_ENDPOINT_URL=http://localhost:4566`).

## Design decisions & trade-offs

- Subnets as map(AZ -> CIDR): caller controls placement explicitly; module never guesses AZs.
- Single NAT gateway (cost-bounded); per-AZ RTs deliberately deferred — documented, not forgotten.
- Plan-only CI, no credentials in M1; OIDC in M2+.
- Lock files committed; state local in M1, S3+DynamoDB in M2.
- CI pins Terraform version (`TF_VERSION` in the workflow) so plan output is
  reproducible; keep local `terraform` on the same minor or note the delta.
- CI runs `terraform plan` with `-var ci=true`, which sets
  `skip_credentials_validation`/`skip_requesting_account_id`/`skip_metadata_api_check`
  on the provider. This makes plan truly credential-free (no STS call), matching
  the "no credentials in M1" claim. Local dev uses real Floci creds and leaves
  validation on.

## Roadmap (honest status)

- [x] M1: Floci skeleton + lint + plan CI
- [ ] M2: remote state (S3 versioned + encrypted, DynamoDB lock)
- [ ] M3: security layer (checkov hard gate, IAM least-privilege, SOPS)
- [ ] M4: EKS module + documented upgrade path
