terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "=5.1.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "terraform-state-rg"
    storage_account_name = "terraformstateaccount123"
    container_name       = "tfstate"
    key                  = "myapp.tfstate"
  }
}

# Configure the Microsoft Azure Provider
provider "azurerm" {
  features {

  }
}


resource "azurerm_resource_group" "rg" {
  name     = "myapp-rg"
  location = "Central US"
}

resource "azurerm_container_registry" "acr" {
  name                = "myappfastapiacr"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = "Basic"
  admin_enabled       = false
}

resource "azurerm_service_plan" "main" {
  name                = "myapp-plan"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location

  os_type  = "Linux"
  sku_name = "B1"
}

resource "azurerm_linux_web_app" "main" {
  name                = "myapp-fastapi-123"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_service_plan.main.location
  service_plan_id     = azurerm_service_plan.main.id

  identity {
    type = "SystemAssigned"
  }


  site_config {
    application_stack {
      docker_image_name   = "myapp:initial"
      docker_registry_url = "https://${azurerm_container_registry.acr.login_server}"
    }
    container_registry_use_managed_identity = true
  }

}

resource "azurerm_role_assignment" "acr_pull" {
  principal_id         = azurerm_linux_web_app.main.identity[0].principal_id
  role_definition_name = "AcrPull"
  scope                = azurerm_container_registry.acr.id
}


