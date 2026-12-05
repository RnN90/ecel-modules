resource "terraform_data" "baseline" {
  input = {
    program     = "ECEL"
    label       = var.label
    environment = "validation"
    purpose     = "native-version-pinning"
  }
}

output "baseline" {
  value = terraform_data.baseline.output
}
