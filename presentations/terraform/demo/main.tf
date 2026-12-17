terraform {
  required_version = ">= 1.6"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

# Talks to the local Docker engine. No cloud account needed.
provider "docker" {}

variable "server_count" {
  description = "How many web servers to run"
  type        = number
  default     = 1
}

# The image is the "class": one blueprint.
resource "docker_image" "nginx" {
  name         = "nginx:alpine"
  keep_locally = true # keep the image, so the demo works without internet
}

# Each container is an "object": an instance made from the blueprint.
resource "docker_container" "web" {
  count = var.server_count

  name  = "web-${count.index}"
  image = docker_image.nginx.image_id

  ports {
    internal = 80
    external = 8080 + count.index
  }
}

output "urls" {
  description = "Open these in a browser"
  value       = [for c in docker_container.web : "http://localhost:${c.ports[0].external}"]
}
