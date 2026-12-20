# github-reusable-workflows

[![CI](https://github.com/Jlopezorg0114/github-reusable-workflows/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/Jlopezorg0114/github-reusable-workflows/actions/workflows/ci.yml)

Shared CI/CD building blocks for the other repositories in this project
(`terraform-azure-modules`, `terraform-azure-live`, `python-demo-app`).
They call these instead of copying the same steps, so a fix or upgrade made
here reaches every repo through a new release.

## Three kinds of GitHub Actions automation

| | Regular workflow | Reusable workflow | Composite action |
|---|---|---|---|
| What it is | A pipeline with its own triggers | A set of **jobs** another workflow calls | A bundle of **steps** |
| Lives in | `.github/workflows/*.yml` | `.github/workflows/*.yml` with `on: workflow_call` | `<folder>/action.yml` with `runs: using: composite` |
| Starts on | push, pull request, schedule, button... | Only when called | Only as a step in a job |
| Used with | (runs by itself) | `jobs.<id>.uses:` | `steps[*].uses:` |
| Has its own runner/VM | Yes | Yes, each of its jobs | No, it runs inside the caller's job |
| Can use environments, approvals, secrets | Yes | Yes | Only what the job gives it |
| Good for | A repo's own pipeline | A whole stage (plan, test, deploy) | A repeated small task (install a tool, sign in) |

In this repo, the **reusable workflows** are the stages, and they are built
from the **composite actions**. `ci.yml` is a **regular workflow** that tests
everything here.

## Catalog

### Composite actions (`actions/`)

| Action | Does |
|---|---|
| `setup-terraform` | Installs an exact Terraform version (default 1.17.3) |
| `setup-terragrunt` | Downloads Terragrunt (default v1.2.4) and **verifies its SHA-256 checksum** |
| `azure-login` | Signs in to Azure with **OIDC** (no secrets) and sets `ARM_*` for Terraform |
| `validate-terragrunt-target` | Checks environment, branch and directory before a Terragrunt run (prod only from `main`, no `..`, folder must contain units) |
| `docker-build` | Builds an image locally (never pushes), tagged with the commit SHA |
| `docker-scan` | Trivy vulnerability scan; HIGH/CRITICAL fail |
| `docker-publish` | Pushes to Azure Container Registry; outputs the image **digest** |

### Reusable workflows (`.github/workflows/`)

| Workflow | Does | Signs in to Azure |
|---|---|---|
| `terraform-validate.yml` | `fmt -check`, then `validate` + `test` per module (parallel) | No |
| `terraform-lint.yml` | TFLint with the caller's config | No |
| `iac-security-scan.yml` | Trivy config scan of Terraform/Docker/Kubernetes files | No |
| `terragrunt-validate.yml` | `terragrunt hcl fmt --check` + `terragrunt hcl validate`, offline: for pull requests | No |
| `terragrunt-plan.yml` | Validates the target, then `terragrunt run --all plan` in an environment or a folder inside it | Yes (OIDC) |
| `terragrunt-apply.yml` | Validates the target, then `terragrunt run --all apply`, in dependency order, one at a time per environment | Yes (OIDC) |
| `terragrunt-destroy.yml` | Validates the target and a typed confirmation (`destroy <env>/<dir>`), then `terragrunt run --all destroy`, in reverse dependency order | Yes (OIDC) |
| `python-lint.yml` | Code quality: `ruff check` (lint) + `ruff format --check`, pinned Ruff, settings from the app's `pyproject.toml` | No |
| `python-test.yml` | Installs requirements, runs pytest | No |
| `docker-build-scan.yml` | Build + scan; optionally saves the scanned image as an artifact. `arch: arm64` builds an Arm image on a native Arm runner | No |
| `docker-publish.yml` | Pushes that scanned image (no rebuild) to ACR | Yes (OIDC) |
| `k8s-deploy.yml` | Optional Kubernetes Secret from GitHub environment secrets (`secret-name`, `secret-keys`; never in Git), server-side dry run, `kubectl apply`, set image by digest, wait for rollout; optional health validation through the Service's public IP (`/health` 200, `/version` contains the deployed commit) | Yes (OIDC) |
| `promote-image.yml` | Copies an image **by digest** from one ACR to another (dev -> prod) without rebuilding; verifies the digest is unchanged; runs in the target environment (approval) | Yes (OIDC) |

Brief requirements map: Terraform/Terragrunt installation = `setup-terraform`,
`setup-terragrunt`; Azure authentication = `azure-login`; Docker build / scan /
publish = `docker-build`, `docker-scan`, `docker-publish` (and their two
workflows); the rest are the workflows of the same name.

## How to use

Always pin a **release tag** (or a commit SHA), never `main`:

```yaml
jobs:
  validate:
    uses: Jlopezorg0114/github-reusable-workflows/.github/workflows/terraform-validate.yml@v2.3.0
    with:
      modules-path: modules

  plan-dev:
    permissions:
      contents: read
      id-token: write # Needed for the OIDC sign-in
    uses: Jlopezorg0114/github-reusable-workflows/.github/workflows/terragrunt-plan.yml@v2.3.0
    with:
      environment: dev           # GitHub environment AND top-level folder
      directory: network/vnet    # runs dev/network/vnet; "." = all of dev
```

A composite action on its own:

```yaml
steps:
  - uses: Jlopezorg0114/github-reusable-workflows/actions/setup-terragrunt@v2.3.0
```

### Azure sign-in contract

Workflows that sign in read `AZURE_CLIENT_ID`, `AZURE_TENANT_ID` and
`AZURE_SUBSCRIPTION_ID` from the GitHub **environment** they run in (or the
repo). They are IDs, not passwords, so either **secrets** or **variables**
work; secrets are read first. In a **public** repo, store them as secrets:
anyone can read the workflow logs, and only secrets are blanked out (`***`). The Azure
app registration trusts GitHub through **federated credentials**, so no
password or client secret exists anywhere. Set up in Section 5.

### How the workflows find their composite actions

A reusable workflow runs in the **caller's** repository, so `./actions/...`
would look in the wrong repo. Each job checks out this repository at
`job.workflow_repository` + `job.workflow_sha` (the exact commit of the
workflow version the caller pinned) into `.reusable/`, and the caller's code
into `src/`. So `@v2.3.0` of a workflow always uses `v2.0.0` of the actions.

## Versioning

- Releases follow **semantic versioning**: `vMAJOR.MINOR.PATCH`.
  - PATCH (`v1.0.1`): fixes, no change for callers.
  - MINOR (`v1.1.0`): new optional inputs or new workflows.
  - MAJOR (`v2.0.0`): a breaking change (renamed/removed input, new requirement).
- Each release is an annotated git tag plus a GitHub release with notes; see `CHANGELOG.md`.
- Tags are never moved or reused. Callers upgrade on purpose by changing the tag.

## Security

- Every third-party action is pinned to a full commit SHA (with the version in a comment).
- `permissions` are minimal: `contents: read`, plus `id-token: write` only where Azure sign-in is needed.
- Inputs reach shell scripts only through `env:` (never pasted into scripts), and are validated (paths stay inside the repo, names match allowed patterns).
- `persist-credentials: false` on every checkout.
- Downloaded tools (Terragrunt, actionlint) are verified against published checksums.

## Troubleshooting

Real failures from this project and how they were fixed.

| Error | Cause | Fix |
|---|---|---|
| A called workflow sees no `AZURE_*` values | A reusable workflow gets no secrets unless the caller passes them | `secrets: inherit` in the caller |
| `AADSTS700213` at Azure sign-in | The federated credential's subject doesn't match what GitHub sends (immutable subjects include owner and repo IDs) | Read the real format: `gh api repos/<owner>/<repo>/actions/oidc/customization/sub`; match it exactly |
| `docker-publish`: "resource could not be found" | `az acr show` needs read access to the registry resource; an identity with only AcrPush lacks it | Fixed in v2.3.1: the login server is built from the name |
| `k8s-deploy`: "GITHUB_TOKEN is not set, unable to resolve the latest version of kubelogin" | With no version, `azure/use-kubelogin` asks the GitHub API for the latest release | Fixed in v2.4.1: kubelogin pinned to `v0.2.22` |
| `k8s-deploy`: "GitHub secret X is not set on environment ..." | `secret-keys` lists a secret the environment doesn't have, or the caller didn't use `secrets: inherit` | `gh secret set X --env <env>` in the app repo |
| `promote-image`: "Digest changed during the copy" | `imagetools create` wrapped the single-platform image in a new image index | Fixed in v2.6.1: `--prefer-index=false` (carbon copy) |
| A caller's CI fails right after a new release is referenced | The tag doesn't exist yet | Tag and release first, then re-run the caller's CI |
| Arm64 image won't start on amd64 (or the reverse) | Image built for the wrong platform | `arch: arm64` in `docker-build-scan`; CI checks the saved image's platform |

## Testing

`ci.yml` runs on every pull request: actionlint on every workflow, and each
Azure-free workflow called against `tests/fixtures/`. The Azure workflows are
syntax-checked only until OIDC exists (Section 5); they are exercised for
real by `terraform-azure-live` and `python-demo-app`.
