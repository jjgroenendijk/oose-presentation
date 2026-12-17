---
marp: true
paginate: true
lang: en
title: Infrastructure as Code with Terraform
---

# Infrastructure as Code
## with Terraform

You build cloud infrastructure by writing code.

<!--
Time: 0:00 to 0:30.
Say: Hi. You already know Azure, AWS and Google Cloud. You know how to click a server
together in the portal. Today you learn how to write that server down as code.
-->

---

# Learning goals

After this session you can:

1. Explain what Infrastructure as Code (IaC) is, and why teams use it.
2. Explain the difference between imperative and declarative code.
3. Read a small Terraform file and say what it creates.
4. Name the steps `init`, `plan`, `apply` and `destroy`, and read a plan.
5. Explain what the state file is and where you store it.
6. Explain how a pipeline runs Terraform for a pull request and for `main`.

<!--
Time: 0:30 to 1:00.
Say: Keep these six goals in mind. At the end we check them together.
-->

---

# ClickOps

You need a web app, a database and a network. You open the Azure portal, the AWS
console or the Google Cloud console, and you click.

It works once. Then you need it again for test, for production, and for a teammate.

- Every copy ends up a little different.
- Nobody knows who changed what, or why.
- Nobody can rebuild it quickly after a mistake.

<!--
Time: 1:00 to 1:45.
Ask: Who has built something in a cloud portal and could not remember all the settings
a week later? Hands up.
Say: People call this "ClickOps". Servers built by hand drift apart over time. We call
them "snowflake servers", because no two are the same.
-->

---

# Infrastructure as Code

You write your infrastructure down in text files. You treat those files like normal
code.

- You keep them in Git, with history.
- A teammate reviews every change in a pull request.
- You run the same files again and get the same result.
- You build test and production from the same code.

> Infrastructure as Code is an approach to infrastructure automation based on
> practices from software development. (Kief Morris)

<!--
Time: 1:45 to 2:15.
Say: You already know Git, pull requests and code reviews. IaC uses them for
infrastructure too.
-->

---

# Imperative or declarative?

<style scoped>section { font-size: 28px; }</style>

Imperative code is a recipe. You write down every step.

```sh
az webapp create --name "app-oose-$RANDOM" \
  --resource-group rg-oose-terraform-demo --plan asp-oose-terraform-demo
# Run it twice? Now you have two web apps.
```

Declarative code is an order in a restaurant. You say what you want.

```hcl
resource "azurerm_linux_web_app" "site" {
  name = "app-oose-greendyk"
  # ...
}
# Run it twice? "No changes". You still have one.
```

<!--
Time: 2:15 to 3:00.
Say: The az, aws and gcloud CLIs are imperative. Run the script twice, and it does every
step twice. Terraform is declarative. It compares what you want with what exists, and
only does the difference.
When running something twice gives the same result, we call it idempotent.
-->

---

# Just like OOP

| OOP | Terraform |
|-----|-----------|
| Class | Resource type, such as `azurerm_linux_web_app` |
| Object | Resource block, such as `site` |
| Fields | Arguments, such as `name`, `location` and `https_only` |
| `new` three times | `count = 3` |
| Class with constructor and getters | Module with input variables and outputs |

A Terraform file is a list of objects that should exist.

<!--
Time: 3:00 to 3:30.
Say: The provider gives you the classes. You write the objects. Terraform creates them.
A module groups several resources into one reusable block, the way a class hides its
fields. Teams share modules in the Terraform Registry.
The comparison is not perfect. Terraform has no inheritance, for example.
-->

---

# Terraform and the other tools

<style scoped>section { font-size: 28px; }</style>

| Tool | Works with |
|------|------------|
| Bicep and ARM templates | Azure only |
| CloudFormation | AWS only |
| Google Infrastructure Manager | Google Cloud only, runs Terraform |
| Pulumi | Many clouds, in Python, TypeScript, Go or C# |
| Terraform and OpenTofu | Many clouds, in HCL |

A provider is a plugin that talks to one API. Terraform has providers for Azure, AWS,
Google Cloud, GitHub, Cloudflare and thousands more.

<!--
Time: 3:30 to 4:15.
Say: Each cloud has its own IaC tool. Those only work for that cloud. Terraform works
for all of them, with the same language and the same workflow. You still write
different resources per cloud: an Azure web app is not an AWS Lambda.
HashiCorp released Terraform in 2014. Since 2023 it uses the Business Source License,
so it is no longer open source. OpenTofu is the open source fork. The Linux Foundation
runs it, and it uses the same language and commands.
-->

---

# Reading a Terraform file

```hcl
resource "azurerm_resource_group" "demo" {
  name     = "rg-oose-terraform-demo"
  location = "northeurope"

  tags = {
    course     = "OOSE"
    managed_by = "terraform"
  }
}
```

- `azurerm` is the provider, `resource_group` the resource type.
- `demo` is the name of this object in your code.
- `name`, `location` and `tags` are the arguments.

<!--
Time: 4:15 to 4:45.
Say: This comes from our demo, from infra/main.tf. On AWS you would write
aws_s3_bucket or aws_instance. The shape stays the same.
Note the managed_by tag. We change it by hand later in the demo.
-->

---

# The workflow

1. `terraform init` downloads the providers.
2. `terraform plan` shows what will change. It changes nothing.
3. `terraform apply` makes the changes.
4. `terraform destroy` removes everything.

In a plan, `+` means create, `~` means update in place, `-` means delete, and `-/+`
means delete and create again.

<!--
Time: 4:45 to 5:15.
Say: A plan is like "git diff" for infrastructure. Always read it before you apply.
Watch out for -/+. Some changes, like a new name, force Terraform to delete the resource
and create a new one. For a database, that means you lose the data.
-->

---

# The state file

<style scoped>section { font-size: 28px; }</style>

Terraform remembers what it created. This memory is the state file.

On every plan, Terraform compares three things:

| What | Where |
|------|-------|
| What you want | Your `.tf` code |
| What Terraform made before | The state file `terraform.tfstate` |
| What really exists | The cloud, read through the provider |

Does the cloud differ from your code? That is called drift. The plan shows it.

- Keep the state out of Git. It can contain passwords.
- Store it remotely, in Azure Storage, S3 or Cloud Storage, and lock it. Then two people
  cannot apply at the same time.

<!--
Time: 5:15 to 6:00.
Say: Without the state, Terraform does not know which resources belong to it. We keep
ours in an Azure storage account. So my laptop and the pipeline use the same state.
-->

---

# Our tree app as code

<style scoped>section { font-size: 28px; }</style>

The demo app is a register of trees. Terraform builds:

- an App Service plan and a Linux web app for the Python controller and frontend
- an Azure Database for PostgreSQL server

The web app needs the address of the database:

```hcl
PGHOST = azurerm_postgresql_flexible_server.db.fqdn
```

Because of this reference, Terraform creates the database first. You do not write down
the order.

<!--
Time: 6:00 to 6:30.
Say: An object that points to another object: you know this from OOP. Terraform builds
a dependency graph from these references. It creates independent resources in parallel.
-->

---

# Day 0, day 1, day 2

<style scoped>section { font-size: 28px; }</style>

| Day | What happens | In our demo |
|-----|--------------|-------------|
| Day 0 | Accounts, logins and state storage | `infra/bootstrap/` |
| Day 1 | The first deploy | first `terraform apply` of `infra/` |
| Day 2 and later | Changes, resizing, patches, scaling | a pull request |
| Last day | Removing it | `terraform destroy` |

Most of the work happens on day 2.

<!--
Time: 6:30 to 7:15.
Say: Building something once is easy. The hard part is years of small changes.
Example: the database is too small. You change the SKU in the code, read the plan and
apply. No clicking.
-->

---

# Demo

The tree app is live on greendyk.com.

On the laptop:

1. We open the website and read the code.
2. We run `plan`. Someone changes Azure by hand. `plan` sees the drift, and `apply`
   fixes it.

In the pipeline:

3. We change the website in a pull request. The pipeline runs `plan`.
4. We merge. The pipeline runs `apply` and deploys.

<!--
Time: 7:15 to 11:45. Run present/demo.sh, see present/demo.md.
Switch to the terminal with a large font. Keep the Azure portal open in a second tab.
While the pipeline runs (steps 9 and 11), show the next slide and explain it.
If the demo fails, play the backup video.
-->

---

# Terraform in a pipeline

| When | What GitHub Actions does |
|------|--------------------------|
| Pull request | Runs `terraform plan` and posts the result as a comment. |
| Merge to `main` | Runs `terraform apply` and uploads the website. |

- Nobody applies from a laptop. A teammate reviews every plan.
- The pipeline logs in with OIDC. GitHub gives it a short-lived token, so the repository
  holds no cloud password.
- A next step is policy as code. A tool checks the plan before apply, for example "no
  database open to the whole internet".

<!--
Show this slide while the pipeline runs.
Say: This is the same plan and apply as on the laptop. Now GitHub runs it, and only
after a review.
OIDC works the same on AWS and Google Cloud: a role that trusts tokens from GitHub.
Tools for policy as code are Open Policy Agent and HashiCorp Sentinel. Our demo leaves
this out to stay small.
-->

---

# The pipeline is a target too

<style scoped>section { font-size: 26px; }</style>

In December 2026 this happened at HashiCorp itself:

- Attackers took over two HashiCorp bot accounts on GitHub.
- They stole pipeline secrets from about 12 repositories, including the Azure provider.
- HCP Terraform, the hosted version, was down from 9 to 15 December.
- No release was changed. Terraform on your own laptop was not affected.

What do you learn from this?

- A pipeline can read every secret you give it. Give it as few as possible.
- Commit the lock file `.terraform.lock.hcl`. It pins provider versions and checksums.
- Review provider upgrades like any other code change.
- Use OIDC instead of stored passwords.

<!--
Time: 11:45 to 12:30.
Say: The pipeline makes us safer, because a teammate checks every change. But the
pipeline also has a lot of power. That is why attackers want it. This happened two weeks
ago, at the company that makes Terraform.
Be honest about our demo: it has a lock file and uses OIDC. But the pipeline has
Contributor on the whole Azure subscription. In a real project you give it one resource
group.
If someone asks: HashiCorp says the signing keys were not stolen.
-->

---

# Questions?

Slides: [jjgroenendijk.github.io/oose-presentation](https://jjgroenendijk.github.io/oose-presentation)
Code: [github.com/jjgroenendijk/oose-presentation](https://github.com/jjgroenendijk/oose-presentation)
Sources: [docs/sources.md](https://github.com/jjgroenendijk/oose-presentation/blob/main/docs/sources.md)

<!--
Time: 12:30 to 15:00.
Ask first: Why would a team use IaC? Answer in one sentence.
Good answer: the same result every time, history in Git, review, fast to rebuild.
Then go back to the learning goals. Ask for a thumbs up or down on each one.
Then take questions.
-->
