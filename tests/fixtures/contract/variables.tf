variable "label" {
  type        = string
  default     = "synthetic"
  description = "Synthetic provider-free contract label."
  validation {
    condition     = var.label == "synthetic"
    error_message = "Only synthetic fixture input is accepted."
  }
}
