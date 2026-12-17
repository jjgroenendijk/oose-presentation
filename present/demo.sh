#!/usr/bin/env bash
# Scripted Terraform demo on Azure.
# Each step shows its command and waits for Enter, so the presenter controls the pace.
#
# Usage, from anywhere in the repo:
#   present/demo.sh               live mode: press Enter before each step
#   DEMO_AUTO=1 present/demo.sh   rehearsal mode: no pauses, no browser
#
# Part 1 runs Terraform on this laptop. Part 2 changes the app through a pull request,
# so the GitHub Actions pipeline plans, applies, and deploys.
set -euo pipefail

cd "$(dirname "$0")/../infra"

AUTO="${DEMO_AUTO:-0}"
RG="rg-oose-terraform-demo"
SITE="https://app-oose-greendyk.azurewebsites.net"
BOLD=$'\e[1m'; DIM=$'\e[2m'; GREEN=$'\e[32m'; RESET=$'\e[0m'

# Print a step title and its command, wait for Enter, then run the command.
step() {
  local title="$1" cmd="$2"
  printf '\n%s%s%s\n' "$BOLD" "$title" "$RESET"
  printf '%s$ %s%s' "$GREEN" "$cmd" "$RESET"
  if [[ "$AUTO" == "1" ]]; then echo; else read -r; fi
  eval "$cmd"
}

open_site() {
  echo "$SITE"
  [[ "$AUTO" == "1" ]] || open "$SITE"
}

# Wait until GitHub lists the pull request checks, then follow them to the end.
watch_checks() {
  local _
  for _ in $(seq 1 60); do
    [[ -n "$(gh pr checks 2>/dev/null)" ]] && break
    sleep 3
  done
  gh pr checks --watch
}

# Wait for the newest deploy run on main, which the merge started.
watch_deploy() {
  local run_id="" _
  for _ in $(seq 1 60); do
    [[ -n "$run_id" ]] && break
    sleep 3
    run_id="$(gh run list --workflow deploy.yml --branch main --event push --limit 1 \
      --json databaseId,headSha -q ".[] | select(.headSha == \"$(git rev-parse origin/main)\") | .databaseId")"
  done
  [[ -n "$run_id" ]] || { echo "No deploy run found" >&2; return 1; }
  gh run watch "$run_id" --exit-status
}

# Preflight, not part of the story.
if ! az account show -o none 2>/dev/null; then
  echo "Not logged in to Azure. Run: az login" >&2
  exit 1
fi
ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
export ARM_SUBSCRIPTION_ID
git switch -q main && git pull -q --ff-only
[[ -d .terraform ]] || terraform init -input=false >/dev/null
BRANCH="demo-$(date -u +%Y-%m-%dT%H-%M-%SZ)"
HEADLINE="Hello from the pipeline, $(date +%H:%M)!"
printf '%sSubscription: %s%s\n' "$DIM" "$(az account show --query name -o tsv)" "$RESET"

# Part 1: Terraform on the laptop.

step "1. The code: a web app is an object of a resource type" \
  "grep -A6 'resource \"azurerm_linux_web_app\"' web.tf"

step "2. The website is live, built by Terraform." \
  "open_site"

step "3. Plan: does Azure match the code?" \
  "terraform plan"

step "4. A colleague changes Azure by hand (ClickOps)." \
  "az group update --name $RG --tags course=OOSE managed_by=clickops -o none && echo 'Tag changed by hand.'"

step "5. Terraform sees the drift." \
  "terraform plan"

step "6. Apply: the code is the truth." \
  "terraform apply -auto-approve"

# Part 2: the same change through a pipeline.

step "7. Change the frontend on a new branch." \
  "git switch -c $BRANCH && sed -i '' 's|<h1 id=\"headline\">.*</h1>|<h1 id=\"headline\">$HEADLINE</h1>|' ../app/frontend/index.html && git diff -- ../app"

step "8. Commit, push, open a pull request." \
  "git commit -qm 'feat(app): change headline' -- ../app/frontend/index.html && git push -q -u origin $BRANCH && gh pr create --fill"

step "9. The pipeline checks the pull request and runs terraform plan." \
  "watch_checks"

step "10. The plan is posted on the pull request, for review." \
  "gh pr view --comments | tail -n 25"

step "11. Merge. The pipeline applies and deploys." \
  "gh pr merge --squash --delete-branch && git switch -q main && git pull -q --ff-only && watch_deploy"

step "12. The new version is live." \
  "open_site"

printf '\n%sDemo finished.%s\n' "$BOLD" "$RESET"
