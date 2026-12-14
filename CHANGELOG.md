# Changelog

All notable changes. Versions follow [semantic versioning](https://semver.org/).

## v1.0.0

First release.

- Composite actions: `setup-terraform`, `setup-terragrunt` (checksum-verified),
  `azure-login` (OIDC), `docker-build`, `docker-scan`, `docker-publish`.
- Reusable workflows: `terraform-validate`, `terraform-lint`,
  `iac-security-scan`, `terragrunt-plan`, `terragrunt-apply`, `python-test`,
  `docker-build-scan`, `docker-publish`, `k8s-deploy`.
- Self-test CI with actionlint and fixtures.
