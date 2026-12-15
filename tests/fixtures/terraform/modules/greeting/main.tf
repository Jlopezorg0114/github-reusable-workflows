# A fixture module with no cloud provider: it only builds a string.
locals {
  greeting = "Hello, ${var.name}!"
}
