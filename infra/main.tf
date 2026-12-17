terraform {
  required_version = ">= 1.6"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  # Shared state, so your laptop and the pipeline see the same "memory".
  # Created once by infra/bootstrap.sh.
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

variable "domain" {
  description = "Custom domain of the website"
  type        = string
  default     = "greendyk.com"
}

# A box that holds everything for this demo.
resource "azurerm_resource_group" "demo" {
  name     = "rg-oose-terraform-demo"
  location = "swedencentral"

  tags = {
    course     = "OOSE"
    managed_by = "terraform"
  }
}

# The plan is the "computer" the website runs on. Basic B1, Linux, about EUR 12 a month.
resource "azurerm_service_plan" "web" {
  name                = "asp-oose-terraform-demo"
  resource_group_name = azurerm_resource_group.demo.name
  location            = azurerm_resource_group.demo.location
  os_type             = "Linux"
  sku_name            = "B1"
}

# The resource type is the "class". This block is the "object".
resource "azurerm_linux_web_app" "site" {
  name                = "app-oose-greendyk"
  resource_group_name = azurerm_resource_group.demo.name
  location            = azurerm_resource_group.demo.location
  service_plan_id     = azurerm_service_plan.web.id
  https_only          = true

  # No passwords for uploads: the pipeline uses its Azure login.
  ftp_publish_basic_authentication_enabled       = false
  webdeploy_publish_basic_authentication_enabled = false

  site_config {
    always_on = false
    # The PHP image serves index.html from app/ as a plain static file.
    application_stack {
      php_version = "8.3"
    }
  }

  tags = {
    course = "OOSE"
  }
}

# Step 2, after the DNS records exist: bind greendyk.com and get a free HTTPS certificate.
variable "custom_domain_enabled" {
  description = "Set to true in demo.auto.tfvars after the DNS records point to Azure"
  type        = bool
  default     = false
}

resource "azurerm_app_service_custom_hostname_binding" "apex" {
  count = var.custom_domain_enabled ? 1 : 0

  hostname            = var.domain
  app_service_name    = azurerm_linux_web_app.site.name
  resource_group_name = azurerm_resource_group.demo.name

  # The certificate binding below sets these. Ignore them here, or the two fight.
  lifecycle {
    ignore_changes = [ssl_state, thumbprint]
  }
}

resource "azurerm_app_service_managed_certificate" "apex" {
  count = var.custom_domain_enabled ? 1 : 0

  custom_hostname_binding_id = azurerm_app_service_custom_hostname_binding.apex[0].id
}

resource "azurerm_app_service_certificate_binding" "apex" {
  count = var.custom_domain_enabled ? 1 : 0

  hostname_binding_id = azurerm_app_service_custom_hostname_binding.apex[0].id
  certificate_id      = azurerm_app_service_managed_certificate.apex[0].id
  ssl_state           = "SniEnabled"
}

output "web_app_name" {
  value = azurerm_linux_web_app.site.name
}

output "default_host_name" {
  description = "Azure's own address of the website"
  value       = azurerm_linux_web_app.site.default_hostname
}

output "url" {
  value = var.custom_domain_enabled ? "https://${var.domain}" : "https://${azurerm_linux_web_app.site.default_hostname}"
}

output "dns_records" {
  description = "Set these once at mijn.host, then set custom_domain_enabled = true"
  value = {
    txt = "asuid.${var.domain} TXT ${azurerm_linux_web_app.site.custom_domain_verification_id}"
    a   = "Look up the IP: dig +short ${azurerm_linux_web_app.site.default_hostname}"
  }
  sensitive = true
}
