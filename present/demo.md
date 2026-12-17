# Demo runbook

`present/demo.sh` shows Terraform on the laptop first, then the same idea through a GitHub
Actions pipeline. Each step shows its command and waits for Enter. Enter is the only key you
need. Takes about 5 minutes, most of it waiting for the pipeline, so talk through the
pipeline slide while it runs.

## Layout

| Path | What |
|------|------|
| `infra/` | Terraform: resource group, App Service plan B1, Linux web app, custom domain |
| `infra/bootstrap.sh` | One-time setup: state storage, Entra app with OIDC for GitHub, repo variables |
| `app/` | The website: one static `index.html` |
| `.github/workflows/ci.yml` | Format, validate, shellcheck. No Azure access |
| `.github/workflows/deploy.yml` | Pull request: plan as comment. Main: apply, then upload `app/` |

## Requirements

- Terraform, latest: `brew install hashicorp/tap/terraform`.
- Azure CLI, latest: `brew install --cask azure-cli`, then `az login`.
- GitHub CLI, logged in: `gh auth status`.
- Everything lives in `swedencentral`. `westeurope` refuses this subscription.

## Cost

App Service plan B1 costs about EUR 12 a month while it exists. After the presentation, run
`terraform -chdir=infra destroy`. The state storage in `rg-oose-tfstate` costs cents.

## One-time setup

1. `infra/bootstrap.sh`, then `terraform -chdir=infra init` and `terraform -chdir=infra apply`.
2. Point the domain to Azure, by hand at mijn.host:
   - `terraform -chdir=infra output -json dns_records` shows the `asuid` TXT record.
   - Replace the four GitHub Pages `A` records and the four `AAAA` records for `greendyk.com`
     with one `A` record to the web app IP: `dig +short app-oose-greendyk.azurewebsites.net`.
   - Keep the `MS=` TXT record.
3. Set `custom_domain_enabled = true` in `infra/main.tf` and apply. This binds greendyk.com
   and creates the free HTTPS certificate.

## Before the session

- Run `DEMO_AUTO=1 present/demo.sh` once. It creates a real pull request and merges it.
- Check https://greendyk.com loads.
- Record a backup screen video of a live run.

## Steps in demo.sh

| Step | What | Say |
|------|------|-----|
| 1 | Show the web app block | The resource type is the class, this block is the object. |
| 2 | Open greendyk.com | Built by Terraform, nobody clicked in the portal. |
| 3 | `terraform plan` | "No changes": Azure matches the code. |
| 4 | `az group update ... managed_by=clickops` | A colleague changes a tag by hand. |
| 5 | `terraform plan` | Terraform sees the drift. |
| 6 | `terraform apply -auto-approve` | Fixed. The code is the truth. |
| 7 | New branch, change the headline | A normal code change. |
| 8 | Commit, push, `gh pr create` | Same workflow as your own projects. |
| 9 | `gh pr checks --watch` | The pipeline runs plan. Nobody needs Azure passwords. |
| 10 | `gh pr view --comments` | The plan is in the review. Reviewers see what will change. |
| 11 | `gh pr merge`, watch the deploy run | Merge means apply and deploy. |
| 12 | Open greendyk.com | The new headline is live. |

## Traps

- If the script stops halfway, check `git status`, switch back to `main`, and close any open
  demo pull request with `gh pr close`.
- A stopped Terraform run can leave a state lock. Find the ID with `terraform plan`, then
  `terraform force-unlock <id>`, only when no other run is active.
- Pull requests from forks get no Azure login, so their plan job fails. That is intended.
