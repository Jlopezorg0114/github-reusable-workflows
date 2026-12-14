run "greets_by_name" {
  command = plan

  variables {
    name = "Azure"
  }

  assert {
    condition     = output.greeting == "Hello, Azure!"
    error_message = "Unexpected greeting."
  }
}

run "rejects_empty_name" {
  command = plan

  variables {
    name = ""
  }

  expect_failures = [var.name]
}
