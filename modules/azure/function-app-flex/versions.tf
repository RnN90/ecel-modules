terraform {
  required_version = ">= 1.15.8, < 2.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.14.0, < 6.0"
    }
    azapi = {
      source  = "Azure/azapi"
      version = ">= 2.14.0, < 3.0"
    }
  }
}
