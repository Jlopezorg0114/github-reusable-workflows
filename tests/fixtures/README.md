# Test fixtures

Tiny sample projects used ONLY by this repo's own CI (`.github/workflows/ci.yml`)
to prove the reusable workflows and composite actions work, before a release.
They create nothing anywhere.

| Folder | Exercised by |
|---|---|
| `terraform/` | terraform-validate, terraform-lint, iac-security-scan |
| `python-app/` | python-test |
| `docker/` | docker-build-scan (docker-build + docker-scan actions) |
