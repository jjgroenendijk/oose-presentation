# One-time setup that infra/ needs before it can run:
#   1. A storage account for the Terraform state of infra/.
#   2. A login for GitHub Actions in Azure: OIDC, no passwords.
#   3. GitHub variables, so the pipeline knows that login.
#
# This config keeps its own state on the laptop (terraform.tfstate, not in Git),
# because the state storage cannot hold the state of the code that creates it.
#
# Run once, from the repo root:
#   export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
#   export GITHUB_TOKEN=$(gh auth token)
#   terraform -chdir=infra/bootstrap init
#   terraform -chdir=infra/bootstrap apply

terraform {
  required_version = ">= 1.6"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.0"
    }
    github = {
      source  = "integrations/github"
      version = "~> 6.0"
    }
  }
}

provider "azurerm" {
  features {}
}

provider "azuread" {}

provider "github" {
  owner = "jjgroenendijk"
}

data "azurerm_subscription" "current" {}

data "github_user" "owner" {
  username = "jjgroenendijk"
}

data "github_repository" "repo" {
  name = "oose-presentation"
}


# 1. State storage

resource "azurerm_resource_group" "state" {
  name     = "rg-oose-tfstate"
  location = "swedencentral"

  tags = {
    course  = "OOSE"
    purpose = "terraform-state"
  }
}

resource "azurerm_storage_account" "state" {
  name                            = "stoosetfstategreendyk"
  resource_group_name             = azurerm_resource_group.state.name
  location                        = azurerm_resource_group.state.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false

  # Keeps old copies of the state, in case it breaks.
  blob_properties {
    versioning_enabled = true
  }
}

resource "azurerm_storage_container" "state" {
  name               = "tfstate"
  storage_account_id = azurerm_storage_account.state.id
}


# 2. Login for GitHub Actions

resource "azuread_application" "github" {
  display_name = "github-oose-presentation"
}

resource "azuread_service_principal" "github" {
  client_id = azuread_application.github.client_id
}

# GitHub puts immutable IDs in its token: repo:<owner>@<owner-id>/<repo>@<repo-id>:...
# Azure only trusts tokens from the main branch and from pull requests of this repo.
locals {
  github_subject = "repo:${data.github_user.owner.login}@${data.github_user.owner.id}/${data.github_repository.repo.name}@${data.github_repository.repo.repo_id}"
}

resource "azuread_application_federated_identity_credential" "main" {
  application_id = azuread_application.github.id
  display_name   = "github-main"
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "${local.github_subject}:ref:refs/heads/main"
  audiences      = ["api://AzureADTokenExchange"]
}

resource "azuread_application_federated_identity_credential" "pull_request" {
  application_id = azuread_application.github.id
  display_name   = "github-pull-request"
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "${local.github_subject}:pull_request"
  audiences      = ["api://AzureADTokenExchange"]
}

# Contributor on the whole subscription. Simple, but a lot of power: see the warning slide.
resource "azurerm_role_assignment" "github" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Contributor"
  principal_id         = azuread_service_principal.github.object_id
}


# 3. GitHub variables for the pipeline

resource "github_actions_variable" "client_id" {
  repository    = data.github_repository.repo.name
  variable_name = "AZURE_CLIENT_ID"
  value         = azuread_application.github.client_id
}

resource "github_actions_variable" "tenant_id" {
  repository    = data.github_repository.repo.name
  variable_name = "AZURE_TENANT_ID"
  value         = data.azurerm_subscription.current.tenant_id
}

resource "github_actions_variable" "subscription_id" {
  repository    = data.github_repository.repo.name
  variable_name = "AZURE_SUBSCRIPTION_ID"
  value         = data.azurerm_subscription.current.subscription_id
}
