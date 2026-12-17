# Terraform demo runbook

`demo.sh` creates static websites on Azure, breaks one by hand, lets Terraform fix it, scales to
three websites, and destroys everything. Each step shows its command and waits for Enter.
Enter is the only key you need: apply and destroy run with `-auto-approve`.
Takes about 4 minutes.

## Requirements

- Terraform, latest: `brew install hashicorp/tap/terraform`.
- Azure CLI, latest: `brew install --cask azure-cli`.
- `az login` with a subscription where you may create resource groups and storage accounts.
  Terraform uses this login. The script sets `ARM_SUBSCRIPTION_ID` from `az account show`.

## What it creates

- Resource group `rg-oose-terraform-demo` in `westeurope`.
- One to three storage accounts (`stoose<random>`), each with a static website and an
  `index.html` from `index.html.tftpl`.

Cost is a few cents at most, as long as step 10 (destroy) runs.

## Before the session

```sh
az login
./demo.sh                 # full rehearsal, or:
DEMO_AUTO=1 ./demo.sh     # no pauses, no browser
```

Record a backup screen video of a live run. Check that `rg-oose-terraform-demo` does not
exist before you start: `az group exists --name rg-oose-terraform-demo`.

## Steps in demo.sh

| Step | Command | Say |
|------|---------|-----|
| 1 | `grep` the storage account block | The resource type is the class, each account is an object. |
| 2 | `terraform plan` | Nothing changes yet. Plan lists what will be added. |
| 3 | `terraform apply -auto-approve` | Plan already showed the changes. Takes about 30 seconds. |
| 4 | open the URL | Our website is live. Nobody clicked in the Azure portal. |
| 5 | `terraform plan` | "No changes". Same code, same result. |
| 6 | `az group update ... managed_by=clickops` | A colleague changes a tag by hand. |
| 7 | `terraform plan` | Terraform sees the drift and wants to change it back. |
| 8 | `terraform apply -auto-approve` | Fixed. The code is the truth. |
| 9 | `terraform apply -var site_count=3 -auto-approve` | Three objects from one class. Three URLs. |
| 10 | `terraform destroy -var site_count=3 -auto-approve` | Everything is gone, and stops costing money. |

## Traps

- If the script stops halfway, run `terraform destroy -var site_count=3` by hand.
- Some company tenants block storage account keys. Then the blob upload fails with
  "Key based authentication is not permitted". Use a personal or student subscription.
- A new static website can take a few seconds before the URL works. Refresh the browser.
