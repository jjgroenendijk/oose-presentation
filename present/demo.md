# Demo runbook

`present/demo.sh` shows Terraform on the laptop first, then the same idea through a GitHub
Actions pipeline. Each step shows its command and waits for Enter. Enter is the only key you
need. Takes about 5 minutes, most of it waiting for the pipeline, so talk through the
pipeline slide while it runs.

## Layout

| Path | What |
|------|------|
| `infra/` | Terraform: resource group, App Service plan B1, Linux web app, PostgreSQL |
| `infra/bootstrap/` | One-time Terraform, local state: state storage, Entra app with OIDC for GitHub, repo variables |
| `app/frontend/` | Frontend layer: HTML, CSS, JavaScript |
| `app/controller/` | Controller layer: Python Flask API `/api/trees` |
| `app/database/` | Database layer: `schema.sql`, run by the controller at start |
| `.github/workflows/ci.yml` | Format, validate, shellcheck. No Azure access |
| `.github/workflows/deploy.yml` | Pull request: plan as comment. Main: apply, then upload `app/` |

## Requirements

- Terraform, latest: `brew install hashicorp/tap/terraform`.
- Azure CLI, latest: `brew install --cask azure-cli`, then `az login`.
- GitHub CLI, logged in: `gh auth status`.
- Everything lives in `polandcentral`. `westeurope` refuses this subscription, `swedencentral` has no PostgreSQL capacity, and `northeurope` has an App Service quota of 0.

## Cost

App Service plan B1 costs about EUR 12 a month and PostgreSQL B1ms about EUR 15, while they
exist. After the presentation, run `terraform -chdir=infra destroy`. The state storage in `rg-oose-tfstate` costs cents.

## One-time setup

Bootstrap: `export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)` and
`export GITHUB_TOKEN=$(gh auth token)`, then `terraform -chdir=infra/bootstrap init` and
`terraform -chdir=infra/bootstrap apply`. Then `terraform -chdir=infra init` and `apply`.

## Before the session

- Run `DEMO_AUTO=1 present/demo.sh` once. It creates a real pull request and merges it.
- Check https://app-oose-greendyk.azurewebsites.net loads.
- Record a backup screen video of a live run.

## Steps in demo.sh

| Step | What | Say |
|------|------|-----|
| 1 | Show the web app block | The resource type is the class, this block is the object. |
| 2 | Open the website | Built by Terraform, nobody clicked in the portal. |
| 3 | `terraform plan` | "No changes": Azure matches the code. |
| 4 | `az group update ... managed_by=clickops` | A colleague changes a tag by hand. |
| 5 | `terraform plan` | Terraform sees the drift. |
| 6 | `terraform apply -auto-approve` | Fixed. The code is the truth. |
| 7 | New branch, change the headline in `app/frontend/index.html` | A normal code change. |
| 8 | Commit, push, `gh pr create` | Same workflow as your own projects. |
| 9 | `gh pr checks --watch` | The pipeline runs plan. Nobody needs Azure passwords. |
| 10 | `gh pr view --comments` | The plan is in the review. Reviewers see what will change. |
| 11 | `gh pr merge`, watch the deploy run | Merge means apply and deploy. |
| 12 | Open the website | The new headline is live. |

## Traps

- If the script stops halfway, check `git status`, switch back to `main`, and close any open
  demo pull request with `gh pr close`.
- A stopped Terraform run can leave a state lock. Find the ID with `terraform plan`, then
  `terraform force-unlock <id>`, only when no other run is active.
- Pull requests from forks get no Azure login, so their plan job fails. That is intended.
