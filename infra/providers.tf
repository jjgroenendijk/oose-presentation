terraform {
  required_version = ">= 1.6"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }

  # Shared state, so your laptop and the pipeline see the same "memory".
  # Created once by infra/bootstrap/.
  backend "azurerm" {
    resource_group_name  = "rg-oose-tfstate"
    storage_account_name = "stoosetfstategreendyk"
    container_name       = "tfstate"
    key                  = "demo.tfstate"
  }
}

# Locally this uses your `az login` session, in the pipeline OIDC.
# ARM_SUBSCRIPTION_ID comes from demo.sh or from the pipeline.
provider "azurerm" {
  features {}
}
