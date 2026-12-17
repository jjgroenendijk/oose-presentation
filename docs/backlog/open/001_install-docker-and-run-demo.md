# Install a Docker runtime and run the demo

Docker is not installed on the presenting Mac. Install Docker Desktop, OrbStack, or Colima
(`brew install colima docker && colima start`), then run every step in
`presentations/terraform/demo/README.md` once. With Colima, set `DOCKER_HOST` as the runbook
says.

Done when all nine demo steps work and `terraform destroy` leaves no containers.
