#!/usr/bin/env bash
# One-time setup, before the first `terraform init`:
#   1. A storage account for the Terraform state.
#   2. An Entra app that GitHub Actions may log in as, with OIDC (no passwords stored).
#   3. GitHub repository variables, so the pipeline knows which app to use.
# Safe to run again: every step checks first.
set -euo pipefail

REPO="jjgroenendijk/oose-presentation"
LOCATION="swedencentral"
STATE_RG="rg-oose-tfstate"
STATE_SA="stoosetfstategreendyk"
STATE_CONTAINER="tfstate"
APP_NAME="github-oose-presentation"

SUB_ID="$(az account show --query id -o tsv)"
TENANT_ID="$(az account show --query tenantId -o tsv)"
echo "Subscription: $(az account show --query name -o tsv) ($SUB_ID)"

echo "State storage"
az group create --name "$STATE_RG" --location "$LOCATION" \
  --tags course=OOSE purpose=terraform-state -o none
if ! az storage account show --name "$STATE_SA" --resource-group "$STATE_RG" -o none 2>/dev/null; then
  az storage account create --name "$STATE_SA" --resource-group "$STATE_RG" \
    --location "$LOCATION" --sku Standard_LRS --kind StorageV2 \
    --min-tls-version TLS1_2 --allow-blob-public-access false -o none
fi
# Versioning keeps old copies of the state, in case it breaks.
az storage account blob-service-properties update --account-name "$STATE_SA" \
  --resource-group "$STATE_RG" --enable-versioning true -o none
az storage container create --name "$STATE_CONTAINER" --account-name "$STATE_SA" \
  --auth-mode key -o none 2>/dev/null

echo "Entra app for GitHub Actions"
APP_ID="$(az ad app list --display-name "$APP_NAME" --query "[0].appId" -o tsv)"
if [[ -z "$APP_ID" ]]; then
  APP_ID="$(az ad app create --display-name "$APP_NAME" --query appId -o tsv)"
fi
az ad sp show --id "$APP_ID" -o none 2>/dev/null || az ad sp create --id "$APP_ID" -o none

# Trust GitHub tokens only from this repo: the main branch, and pull requests.
# GitHub puts immutable IDs in the token subject: repo:<owner>@<owner-id>/<repo>@<repo-id>:...
OWNER_ID="$(gh api "repos/$REPO" -q .owner.id)"
REPO_ID="$(gh api "repos/$REPO" -q .id)"
SUBJECT_PREFIX="repo:${REPO%%/*}@$OWNER_ID/${REPO#*/}@$REPO_ID"

set_federated_credential() {
  local name="$1" subject="$2" params current
  params="{
    \"name\": \"$name\",
    \"issuer\": \"https://token.actions.githubusercontent.com\",
    \"subject\": \"$subject\",
    \"audiences\": [\"api://AzureADTokenExchange\"]
  }"
  current="$(az ad app federated-credential list --id "$APP_ID" --query "[?name=='$name'].subject" -o tsv)"
  if [[ -z "$current" ]]; then
    az ad app federated-credential create --id "$APP_ID" --parameters "$params" -o none
  elif [[ "$current" != "$subject" ]]; then
    az ad app federated-credential update --id "$APP_ID" --federated-credential-id "$name" \
      --parameters "$params" -o none
  fi
}
set_federated_credential github-main "$SUBJECT_PREFIX:ref:refs/heads/main"
set_federated_credential github-pull-request "$SUBJECT_PREFIX:pull_request"

# A new service principal can take a moment before role assignment sees it.
for attempt in 1 2 3 4 5 6; do
  if az role assignment create --assignee "$APP_ID" --role Contributor \
      --scope "/subscriptions/$SUB_ID" -o none 2>/dev/null; then
    break
  fi
  [[ "$attempt" == 6 ]] && { echo "Role assignment failed" >&2; exit 1; }
  sleep 10
done

echo "GitHub repository variables"
gh variable set AZURE_CLIENT_ID --body "$APP_ID" --repo "$REPO"
gh variable set AZURE_TENANT_ID --body "$TENANT_ID" --repo "$REPO"
gh variable set AZURE_SUBSCRIPTION_ID --body "$SUB_ID" --repo "$REPO"

echo "Done. Client ID: $APP_ID"
