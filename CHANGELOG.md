# Changelog

All notable changes. Versions follow [semantic versioning](https://semver.org/).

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
