# aws-devsecops-infra

Reusable Terraform modules and environment composition for AWS: VPC/networking today,
EKS next. Plan-only CI, linting, and a Floci-first local workflow — £0 until M2.

## Layout
modules/network   # VPC + public/private subnets + routing (inputs validated, outputs mapped by AZ)
modules/eks       # skeleton — full implementation in M4 (see roadmap)
envs/dev|prod     # thin roots; all config via tfvars; backend stub ready for M2

## Quickstart (Floci, no AWS account needed)
floci start
eval "$(make floci-env)"
make init ENV=dev
make plan ENV=dev

## Quickstart (real AWS, from M2)
aws configure   # or SSO
make init ENV=prod && make plan ENV=prod

## Design decisions & trade-offs
- Subnets as map(AZ -> CIDR): caller controls placement explicitly; module never guesses AZs.
- Single NAT gateway (cost-bounded); per-AZ RTs deliberately deferred — documented, not forgotten.
- Plan-only CI, no credentials in M1; OIDC in M2+.
- Lock files committed; state local in M1, S3+DynamoDB in M2.

## Roadmap (honest status)
- [x] M1: Floci skeleton + lint + plan CI
- [ ] M2: remote state (S3 versioned + encrypted, DynamoDB lock)
- [ ] M3: security layer (checkov hard gate, IAM least-privilege, SOPS)
- [ ] M4: EKS module + documented upgrade path