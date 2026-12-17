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
}

# Uses your `az login` session. demo.sh sets ARM_SUBSCRIPTION_ID.
provider "azurerm" {
  features {}
}

variable "site_count" {
  description = "How many websites to create"
  type        = number
  default     = 1
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "westeurope"
}

# A box that holds everything for this demo. Destroy it, and everything is gone.
resource "azurerm_resource_group" "demo" {
  name     = "rg-oose-terraform-demo"
  location = var.location

  tags = {
    course     = "OOSE"
    managed_by = "terraform"
  }
}

# Storage account names must be unique in all of Azure, so add a random part.
resource "random_string" "suffix" {
  count = var.site_count

  length  = 8
  upper   = false
  special = false
}

# The resource type is the "class". Each storage account is an "object".
resource "azurerm_storage_account" "site" {
  count = var.site_count

  name                     = "stoose${random_string.suffix[count.index].result}"
  resource_group_name      = azurerm_resource_group.demo.name
  location                 = azurerm_resource_group.demo.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_storage_account_static_website" "site" {
  count = var.site_count

  storage_account_id = azurerm_storage_account.site[count.index].id
  index_document     = "index.html"
}

resource "azurerm_storage_blob" "index" {
  count = var.site_count

  # Static websites are served from the special container "$web".
  name                 = "index.html"
  storage_container_id = "${azurerm_storage_account.site[count.index].id}/blobServices/default/containers/$web"
  type                 = "Block"
  content_type         = "text/html"
  source_content = templatefile("${path.module}/index.html.tftpl", {
    number = count.index + 1
    total  = var.site_count
  })

  depends_on = [azurerm_storage_account_static_website.site]
}

output "urls" {
  description = "Open these in a browser"
  value       = azurerm_storage_account.site[*].primary_web_endpoint
}
