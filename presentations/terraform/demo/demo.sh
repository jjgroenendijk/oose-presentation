#!/usr/bin/env bash
# Scripted Terraform demo on Azure.
# Each step shows its command and waits for Enter, so the presenter controls the pace.
#
# Usage:
#   ./demo.sh               live mode: press Enter before each step
#   DEMO_AUTO=1 ./demo.sh   rehearsal mode: no pauses, no browser
# Apply and destroy use -auto-approve, so Enter is the only key the presenter needs.
set -euo pipefail

cd "$(dirname "$0")"

AUTO="${DEMO_AUTO:-0}"
APPROVE=" -auto-approve"

RG="rg-oose-terraform-demo"
BOLD=$'\e[1m'; DIM=$'\e[2m'; GREEN=$'\e[32m'; RESET=$'\e[0m'

# Print a step title and its command, wait for Enter, then run the command.
step() {
  local title="$1" cmd="$2"
  printf '\n%s%s%s\n' "$BOLD" "$title" "$RESET"
  printf '%s$ %s%s' "$GREEN" "$cmd" "$RESET"
  if [[ "$AUTO" == "1" ]]; then echo; else read -r; fi
  eval "$cmd"
}

# Open every website URL from the Terraform output in the browser.
open_sites() {
  local url
  for url in $(terraform output -json urls | tr -d '[]"' | tr ',' ' '); do
    echo "$url"
    [[ "$AUTO" == "1" ]] || open "$url"
  done
}

# Preflight, not part of the story.
if ! az account show -o none 2>/dev/null; then
  echo "Not logged in to Azure. Run: az login" >&2
  exit 1
fi
ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
export ARM_SUBSCRIPTION_ID
printf '%sSubscription: %s%s\n' "$DIM" "$(az account show --query name -o tsv)" "$RESET"
[[ -d .terraform ]] || terraform init -input=false >/dev/null

step "1. The code: one class, many objects" \
  "grep -A8 'resource \"azurerm_storage_account\"' main.tf"

step "2. Plan: what will change? Nothing happens yet." \
  "terraform plan"

step "3. Apply: build it in Azure." \
  "terraform apply${APPROVE}"

step "4. Our website is live." \
  "open_sites"

step "5. Run plan again. Same code, same result." \
  "terraform plan"

step "6. A colleague changes Azure by hand (ClickOps)." \
  "az group update --name $RG --tags course=OOSE managed_by=clickops -o none && echo 'Tag changed by hand.'"

step "7. Terraform sees the drift." \
  "terraform plan"

step "8. Apply: the code is the truth." \
  "terraform apply${APPROVE}"

step "9. Three objects from one class." \
  "terraform apply -var site_count=3${APPROVE} && open_sites"

step "10. Destroy: everything is gone, nothing costs money." \
  "terraform destroy -var site_count=3${APPROVE}"

printf '\n%sDemo finished.%s\n' "$BOLD" "$RESET"
