# Changelog

All notable changes. Versions follow [semantic versioning](https://semver.org/).

## v2.7.0

- `terragrunt-plan`, `terragrunt-apply`, `terragrunt-destroy`: install kubelogin `v0.2.22` (pinned) after the Azure sign-in, so Terraform's Helm/Kubernetes providers can authenticate to AKS (Entra ID) with the job's `az` login.
- Same three: pass the optional GitHub environment variable `INFRA_PRINCIPAL_ID` (the pipeline's own service principal object ID) to Terragrunt, for role assignments to the pipeline itself (e.g. AKS RBAC Cluster Admin for Helm). Empty when not set, so existing callers are unchanged.

## v2.6.1

- Fix: `promote-image` copies with `docker buildx imagetools create --prefer-index=false`. Without it, buildx wraps a single-platform image (like our arm64 build) in a new image index, so the copy in the target registry got a **different digest**, and the digest check correctly failed the promotion. Now the copy is byte-for-byte, same digest.

## v2.6.0

- `k8s-deploy`: optional Kubernetes Secret. New inputs `secret-name` and `secret-keys`: before the manifests are applied, the named GitHub environment secrets are copied into that Secret (created or updated), so secret values never live in Git. Values are masked, written only to a private temp file that is deleted right away, and must be single-line. Needs `secrets: inherit` in the caller. Empty `secret-name` (the default) skips it, so existing callers are unchanged.

## v2.5.0

- `terragrunt-plan`, `terragrunt-apply`, `terragrunt-destroy`: pass the optional GitHub environment variable `AKS_READER_PRINCIPAL_ID` to Terragrunt as an environment variable. The live repo can then grant a person read-only Kubernetes access without writing their object ID into the repo. Empty when not set, so existing callers are unchanged.

## v2.4.1

- Fix: `k8s-deploy` pins kubelogin to `v0.2.22`. Without a version, `azure/use-kubelogin` looks up the latest release on the GitHub API, which fails with "GITHUB_TOKEN is not set" in a called workflow. A fixed version is also repeatable.

## v2.4.0

- `docker-build-scan.yml`: new `arch` input (`amd64` default, or `arm64`). `arm64` runs the job on GitHub's native Arm runner (`ubuntu-24.04-arm`) and builds `linux/arm64`, with no emulation. Existing callers are unchanged.
- `docker-build` action: new `platform` input (`linux/amd64`, `linux/arm64`, or empty for the runner's own), validated.
- CI builds and scans the fixture for arm64 and checks that the saved image really is `linux/arm64`.

## v2.3.1

- Fix: `docker-publish` no longer calls `az acr show` (it needs read access to the registry resource, which an identity with only AcrPush lacks: "resource could not be found"). The login server is built from the registry name and the cloud's ACR suffix. Same in `promote-image`.

## v2.3.0

- New `python-lint.yml`: code quality with Ruff (`ruff check` + `ruff format --check`), pinned version, app's own settings.
- New `promote-image.yml`: copy an image by digest between registries (dev ACR -> prod ACR) without rebuilding, verifying the digest is unchanged; runs in the target environment, so its approval applies.
- `k8s-deploy.yml`: optional health validation after the rollout (`health-service`, `health-path`, `version-path`, `expected-commit`): waits for the Service's public IP, requires HTTP 200 on the health path, and checks the version path reports the deployed commit. New output `url`.
- `docker-build` action / `docker-build-scan.yml`: new `build-args` input (one `KEY=value` per line, validated), e.g. to stamp the commit into the image.
- CI runs python-lint on the fixture app.

## v2.2.0

- New reusable workflow `terragrunt-destroy.yml`: same target checks as
  plan/apply, plus a typed confirmation (`destroy <env>/<dir>`); shares the
  apply concurrency group, so apply and destroy never overlap.
- New input `feature-flags` on plan, apply and destroy (e.g.
  `deploy_aks=true`), checked by `validate-terragrunt-target` (each flag must
  be `name=true|false`) and passed as `--feature`. Default: none, so existing
  callers behave exactly as before.
- CI tests good and bad feature flags.

## v2.1.0

- New reusable workflow `terragrunt-validate.yml`: `terragrunt hcl fmt --check`
  and `terragrunt hcl validate`, with no Azure sign-in (a dummy
  `ARM_SUBSCRIPTION_ID` satisfies `get_env()`). Made to be a required pull
  request check on Terragrunt live repos.
- CI calls it against the Terragrunt fixtures (now with a `root.hcl`).

## v2.0.0

**Breaking:** `terragrunt-plan.yml` and `terragrunt-apply.yml` replace the
`working-directory` input with `directory` (a folder INSIDE the environment;
`environment` is now also the top-level folder). Callers change:
`working-directory: dev/network/vnet` -> `environment: dev` + `directory: network/vnet`.

- New composite action `validate-terragrunt-target`: refuses paths outside
  the environment, `..`, odd characters, folders without units, a directory
  naming another environment, and main-only environments (default `prod`)
  from any other branch. Runs before any Azure sign-in.
- New input `main-only-environments` (default `prod`).
- Azure IDs are read from secrets first (`secrets.AZURE_* || vars.AZURE_*`)
  and masked in logs (public repos have public logs).
- CI tests the validation with good and bad inputs.

## v1.0.0

First release.

- Composite actions: `setup-terraform`, `setup-terragrunt` (checksum-verified),
  `azure-login` (OIDC), `docker-build`, `docker-scan`, `docker-publish`.
- Reusable workflows: `terraform-validate`, `terraform-lint`,
  `iac-security-scan`, `terragrunt-plan`, `terragrunt-apply`, `python-test`,
  `docker-build-scan`, `docker-publish`, `k8s-deploy`.
- Self-test CI with actionlint and fixtures.
