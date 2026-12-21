provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "example" {
  name     = "rg-apim-v2-enterprise"
  location = "eastus2"
}

resource "azurerm_virtual_network" "example" {
  name                = "vnet-apim-enterprise"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  address_space       = ["10.40.0.0/16"]
}

resource "azurerm_subnet" "apim" {
  name                 = "snet-apim-outbound"
  resource_group_name  = azurerm_resource_group.example.name
  virtual_network_name = azurerm_virtual_network.example.name
  address_prefixes     = ["10.40.1.0/24"]

  delegation {
    name = "apim-delegation"
    service_delegation {
      name    = "Microsoft.Web/serverFarms"
      actions = ["Microsoft.Network/virtualNetworks/subnets/action"]
    }
  }
}

resource "azurerm_network_security_group" "apim" {
  name                = "nsg-apim-enterprise"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
}

resource "azurerm_subnet_network_security_group_association" "apim" {
  subnet_id                 = azurerm_subnet.apim.id
  network_security_group_id = azurerm_network_security_group.apim.id
}

resource "azurerm_log_analytics_workspace" "example" {
  name                = "law-apim-enterprise"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

module "apim" {
  source = "../../"

  name                = "apim-ecel-ent-01"
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
  publisher_name      = "ECEL Enterprise"
  publisher_email     = "enterprise@example.invalid"
  sku_name            = "StandardV2_1"
  subnet_id           = azurerm_subnet.apim.id

  depends_on = [azurerm_subnet_network_security_group_association.apim]

  diagnostic_settings = {
    enabled                    = true
    log_analytics_workspace_id = azurerm_log_analytics_workspace.example.id
  }

  tags = {
    environment = "enterprise"
  }
}
