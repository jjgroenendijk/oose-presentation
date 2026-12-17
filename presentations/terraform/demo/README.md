# Terraform demo runbook

Runs nginx web servers as local Docker containers. No cloud account needed. Takes about 4 minutes.

## Requirements

- Terraform 1.6 or newer (`brew install terraform`), or OpenTofu (`brew install opentofu`, replace `terraform` with `tofu`).
- A running Docker engine: Docker Desktop, OrbStack, or Colima.
  Docker is not installed on the presenting Mac yet.
- Colima trap: the socket is not at `/var/run/docker.sock`. Run
  `export DOCKER_HOST="unix://$HOME/.colima/default/docker.sock"` before the demo.

## Before the session

Do this with internet access, so nothing is downloaded live:

```sh
terraform init
docker pull nginx:alpine
terraform apply -auto-approve && terraform destroy -auto-approve
```

Record a backup screen video of the steps below, in case the live demo fails.

## Live steps

| Step | Command | Say |
|------|---------|-----|
| 1 | `cat main.tf` | Image is the class, container is the object. |
| 2 | `terraform plan` | Nothing changes yet. Plan shows "2 to add". |
| 3 | `terraform apply` | Type `yes`. Open http://localhost:8080. |
| 4 | `terraform plan` | Run again: "No changes". Same code, same result. |
| 5 | `docker rm -f web-0` | A colleague deletes a server by hand. |
| 6 | `terraform plan` | Terraform sees the drift: "1 to add". |
| 7 | `terraform apply -auto-approve` | Fixed. The code is the truth. |
| 8 | `terraform apply -var server_count=3` | Three objects from one class. Ports 8080 to 8082. |
| 9 | `terraform destroy` | Everything is gone, cleanly. |

The image stays on disk (`keep_locally = true`), so a rerun does not need internet.
