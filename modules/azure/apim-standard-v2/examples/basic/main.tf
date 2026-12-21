provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "example" {
  name     = "rg-apim-v2-basic"
  location = "eastus2"
}

module "apim" {
  source = "../../"

  name                = "apim-ecel-basic-01"
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
  publisher_name      = "ECEL Platform"
  publisher_email     = "platform@example.invalid"

  tags = {
    environment = "example"
  }
}
