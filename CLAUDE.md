# github-reusable-workflows

Shared GitHub Actions: reusable workflows in `.github/workflows/` (called with `jobs.<id>.uses: ...@vX.Y.Z`) and composite actions in `actions/`. Used by `terraform-azure-live` and `python-demo-app`. `tests/fixtures/` holds the sample code CI runs the workflows against.

## Rules for workflows here

- **Third-party actions are pinned by full commit SHA**, with the version in a comment (`@<sha> # v7.0.1`). Tools (Terraform, Terragrunt, kubelogin, actionlint, Trivy) are pinned by version and verified where possible.
- Least privilege: set `permissions:` per job; OIDC (`id-token: write`) only where a job signs in to Azure.
- Inputs are validated before use. Secrets are never echoed.
- Comment the *why* in each file's header; the callers' authors read them.

## Checks

CI runs actionlint and calls every reusable workflow against the fixtures (Terraform, Terragrunt, Python, Docker amd64 and arm64). A new workflow gets a CI job that exercises it.

## Releasing

Record the change in `CHANGELOG.md`. After the student merges: `git tag -a vX.Y.Z -m "..."`, `git push origin vX.Y.Z`, `gh release create vX.Y.Z ...`. Callers then move their `@vX.Y.Z` in a PR. A caller PR that uses a new tag fails CI until the tag exists.

## Project rules (all four repos)

This is a beginner DevOps learning project built from a teacher's brief. Explain plainly and step by step before doing anything.

- **Azure resources are created only by GitHub Actions.** Never locally, never by a script. Only exceptions: the Terraform state storage (`rg-tfstate`) and the bootstrap scripts, which the student runs.
- **Never run a local `apply` or `destroy`.** Read-only commands (`az ... show/list`, `kubectl get/describe/logs`, `validate`, `test`, plans) are fine.
- **Plan before every apply**, and read the plan with the student.
- **Ask before installing anything.**
- **The student merges PRs, pushes tags, creates releases and runs pipelines and bootstrap scripts.** Claude prepares branches and PRs and gives the exact commands.
- **This repo is public:** no secrets, and no private IDs (email, subscription, tenant or object IDs) in code, docs or outputs. Object IDs go in GitHub environment variables.
- Pin everything: module and workflow versions, actions by commit SHA, tools, chart versions. "Latest" is never used.
- Subscription **lopez-test**, region **eastus2**.
- Commits end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; PR bodies end with `🤖 Generated with [Claude Code](https://claude.com/claude-code)`.
- Don't run commands or deploy configurations you don't understand (teacher, Section 13).

The other repos: `terraform-azure-modules` (modules), `terraform-azure-live` (environments), `github-reusable-workflows` (shared CI/CD), `python-demo-app` (the app). They live side by side in `~/azure-platform`.
