# Fixture unit (never applied). Used by validate-terragrunt-target and
# terragrunt-validate.yml tests.
include "root" {
  path = find_in_parent_folders("root.hcl")
}

inputs = {
  name = "rg-fixture-dev"
}
