# Fixture root config: reads the subscription ID like the real live repo, to
# prove terragrunt-validate.yml works offline with its dummy ARM_SUBSCRIPTION_ID.
locals {
  subscription_id = get_env("ARM_SUBSCRIPTION_ID")
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF
    provider "azurerm" {
      features {}
      subscription_id = "${local.subscription_id}"
    }
  EOF
}
