# Configuração do provedor Azure
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# Grupo de recursos
resource "azurerm_resource_group" "rg" {
  name     = "meu-primeiro-rg"
  location = "eastus"
}

# Plano do App Service (necessário para a Function)
resource "azurerm_service_plan" "example" {
  name                = "senac-lab-plan"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  os_type             = "Linux"
  sku_name            = "F1"  # Plano gratuito (Free)
}

# Storage Account (necessário para a Function)
resource "azurerm_storage_account" "example" {
  name                     = "senaclabstorage"  # Este nome deve ser único globalmente
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

# Azure Function
resource "azurerm_linux_function_app" "example" {
  name                = "senac-lab-function"  # Escolha um nome único
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location

  storage_account_name       = azurerm_storage_account.example.name
  storage_account_access_key = azurerm_storage_account.example.primary_access_key
  service_plan_id            = azurerm_service_plan.example.id

  site_config {
    application_stack {
      python_version = "3.9"  # Vamos atualizar para 3.10 depois com o Ansible
    }
  }
}