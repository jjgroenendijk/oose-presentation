---
marp: true
theme: default
paginate: true
lang: en
title: Infrastructure as Code with Terraform
description: Kennisdeling session for OOSE students. Build servers from code instead of by hand.
date: 2026-12-17
duration: 15 min
format: presentation with live demo
demo: demo.md
repository: https://github.com/jjgroenendijk/oose-presentation
site: https://greendyk.com
---

# Infrastructure as Code
## with Terraform

Build servers with code, not with clicks.

<!--
Time: 0:00 to 0:30.
Say: Hi. Today you learn how to build servers with code. You already write code for
programs. Today you write code for the computers that run your programs.
-->

---

# Learning goals

After this session you can:

1. Explain what Infrastructure as Code (IaC) is, and why teams use it.
2. Explain the difference between declarative and imperative code.
3. Read a small Terraform file and say what it creates.
4. Name the Terraform steps: `init`, `plan`, `apply`, `destroy`.
5. Explain what the state file is.
6. Explain how a pipeline runs Terraform for a pull request and for `main`.

At the end there is a short quiz. Then we check these goals together.

<!--
Time: 0:30 to 1:00.
Say: Remember these five goals. The quiz at the end asks one question for each goal.
-->

---

# Words we use today

| Word | Meaning |
|------|---------|
| Infrastructure | The things your software runs on: servers, networks, databases. |
| Provision | To create and set up infrastructure. |
| Declarative | You say what you want. The tool finds out how. |
| Imperative | You say every step. |
| State | Terraform's memory of what it created. |
| Drift | The real world is different from your code. |

<!--
Time: 1:00 to 1:30.
Say: Do not worry if these words are new. We will see each one again with an example.
-->

---

# The problem: building by hand

You need a web server, a database, and a network. So you:

- Click 40 times in a cloud website.
- Follow a long README with 25 steps.
- Forget step 17.

Now do it again for test, for production, and for your new teammate.

- Slow
- Mistakes, every time a little different
- Nobody knows who changed what, or why

<!--
Time: 1:30 to 2:15.
Ask: Who has ever followed a long install guide and it did not work? Hands up.
Say: People call this "ClickOps". Servers built by hand all become a little different.
We call them "snowflake servers": every snowflake is unique, and that is bad here.
-->

---

# The idea: Infrastructure as Code

Describe your infrastructure in text files. Then treat those files like source code.

- Store them in Git: you see history, who changed what, and why.
- Review them in a pull request.
- Run them again: same input, same result.
- Build test and production from the same code.

> Infrastructure as Code is an approach to infrastructure automation based on
> practices from software development. (Kief Morris)

<!--
Time: 2:15 to 3:00.
Say: You already know these tools: Git, pull requests, code review.
IaC uses the same tools for servers.
-->

---

# Imperative or declarative?

<style scoped>section { font-size: 28px; }</style>

Imperative: a recipe. You write every step.

```sh
az webapp create --name "app-oose-$RANDOM" \
  --resource-group rg-oose-terraform-demo --plan asp-oose-terraform-demo
# Run it twice: now you have two web apps.
```

Declarative: an order in a restaurant. You say what you want.

```hcl
resource "azurerm_linux_web_app" "site" {
  name = "app-oose-greendyk"
  # ...
}
# Run it twice: "No changes". You still have one.
```

<!--
Time: 3:00 to 3:45.
Say: The recipe does the steps again when you run it twice. The order does not.
Running something twice with the same result is called idempotent.
Terraform is declarative.
-->

---

# You already know this: OOP

| OOP | Terraform |
|-----|-----------|
| Class | Resource type, for example `azurerm_linux_web_app` |
| Object | A resource block, for example `site` |
| Fields | Arguments: `name`, `location`, `https_only` |
| `new` three times | `count = 3` |
| Class with constructor and getters | Module with input variables and outputs |

A Terraform file is a list of objects you want to exist.

<!--
Time: 3:45 to 4:30.
Say: The provider gives you the classes. You write the objects. Terraform creates them.
A module packs several resources into one reusable block, like a class hides its fields.
You give it inputs, it gives back outputs. Teams share modules in a registry.
This is an analogy, not an exact match. Terraform has no inheritance, for example.
-->

---

# What is Terraform?

- A tool by HashiCorp, first released in 2014.
- You write HCL: HashiCorp Configuration Language.
- Providers connect Terraform to other systems: Azure, AWS, Google Cloud, Docker, GitHub, and thousands more.
- Since 2023 it uses the Business Source License (BSL). The community made a free, open source copy: OpenTofu. Same language, same commands.
- Not the same as ArgoCD: Terraform builds the infrastructure, ArgoCD deploys apps onto it.

<!--
Time: 4:30 to 5:00.
Say: A provider is a plugin. It translates your code into calls to an API.
If someone asks: Terraform is not open source anymore since version 1.6.
OpenTofu is the open source fork, run by the Linux Foundation.
-->

---

# Day 0, day 1, day 2

Infrastructure is almost never "one and done". It lives as long as the app.

| Day | What happens | In our demo |
|-----|--------------|-------------|
| Day 0 | The foundation: accounts, logins, state storage | `infra/bootstrap/` |
| Day 1 | The first deploy | first `terraform apply` of `infra/` |
| Day 2 and later | Change, resize, patch, scale. Most of the work. | a pull request |
| Last day | Remove it | `terraform destroy` |

<!--
Time: 5:00 to 5:45.
Say: Building something once is easy. The hard part is day 2: years of small changes.
That is where code, review and plan help most. Example: the database is too small.
Change "small" to "medium" in the code, read the plan, apply. No clicking.
Source: HashiCorp, Introduction to Terraform (2025).
-->

---

# The workflow

1. Write: describe what you want in `.tf` files.
2. `terraform init`: download the providers.
3. `terraform plan`: show what will change. Changes nothing.
4. `terraform apply`: make the changes.
5. `terraform destroy`: remove everything.

Plan = your code + the state. It lists what to create, change and delete, in the right order.
Plan is the safety check. Always read it before you apply.

<!--
Time: 5:45 to 6:15.
Say: Plan is like "git diff" for servers. It shows the difference before you do anything.
-->

---

# Our tree app as code

<style scoped>section { font-size: 28px; }</style>

| Layer | App code | Terraform resource |
|-------|----------|--------------------|
| Frontend | `app/frontend/` | `azurerm_linux_web_app` |
| Controller | `app/controller/` | `azurerm_linux_web_app` |
| Database | `app/database/` | `azurerm_postgresql_flexible_server` |

The web app needs the database address:

```hcl
PGHOST = azurerm_postgresql_flexible_server.db.fqdn
```

Terraform sees this reference, so it creates the database first. You never write the order.

<!--
Time: 6:15 to 7:00.
Say: Objects that point to other objects: you know this from OOP. Terraform draws a graph
of these references, and walks it in the right order.
-->

---

# Demo

A tree register on greendyk.com: frontend (HTML), controller (Python), database (PostgreSQL).

On the laptop:

1. Open the website, read the code.
2. `plan`. Change something by hand. `plan` again, and fix it.

In the pipeline:

3. Change the website in a pull request: the pipeline plans.
4. Merge: the pipeline applies and deploys.

<!--
Time: 7:00 to 11:45. Run present/demo.sh, see present/demo.md.
Switch to the terminal. Large font. Open the Azure portal in a second tab to show the result.
While the pipeline runs (steps 9 and 11), switch to the next slide and explain it.
If the demo fails, play the backup video.
-->

---

# Terraform in a pipeline

| Event | What the pipeline does |
|-------|------------------------|
| Pull request | `terraform plan`, posted as a comment. Changes nothing. |
| Merge to `main` | `terraform apply`, then upload the website. |

- Nobody applies from a laptop. Every change is reviewed first.
- The pipeline logs in to Azure with OIDC: a short token from GitHub, no stored passwords.
- The state lives in Azure storage. The laptop and the pipeline share the same memory.
- Next step, policy as code: a robot checks the plan before apply. Example rule: "no database open to the whole internet".

<!--
Show this slide while the pipeline runs.
Say: This is the same plan and apply as on the laptop. The difference: a robot runs it,
and only after a review. The reviewer reads the plan, like a code review for servers.
Policy as code: tools like Open Policy Agent or HashiCorp Sentinel read the plan and stop it
when it breaks a rule. Our demo does not use this, to keep it small.
-->

---

# Warning: the pipeline is a target

<style scoped>section { font-size: 26px; }</style>

December 2026, at HashiCorp, the company that makes Terraform:

- Attackers took over two of HashiCorp's own GitHub bot accounts.
- The bots stole pipeline secrets from about 12 repositories, including the Azure provider.
- HCP Terraform, the hosted version, was offline from 9 to 15 December.
- No release was changed. Terraform on your own laptop was not affected.

What we learn:

- A pipeline can read every secret you give it. Give it as little as possible.
- Commit the lock file `.terraform.lock.hcl`: exact provider versions and checksums.
- Do not upgrade providers automatically. Review upgrades like any code change.
- Use OIDC instead of stored passwords: short tokens, only for `main`.

<!--
Time: 11:45 to 12:30.
Say: The pipeline makes us safer, because every change is reviewed. But the pipeline itself
also has power, so attackers want it. This happened two weeks ago, at the company that makes
Terraform.
Be honest about our demo: it has a lock file and OIDC, but the pipeline may change the whole
Azure subscription. In a real project you give it only one resource group.
If asked: HashiCorp says the signing keys were not stolen and no release was changed.
Sources: HashiCorp bulletin HCSEC-2026-64, Aikido, SafeDep, Fireship.
-->

---

# State: Terraform's memory

<style scoped>section { font-size: 26px; }</style>

Terraform compares three things:

| What | Where |
|------|-------|
| What you want | Your `.tf` code |
| What Terraform made before | The state file `terraform.tfstate` |
| What really exists | The real world, found with the provider |

The plan is the difference.

- Do not edit the state file by hand.
- Do not put it in Git. It can contain passwords.
- Store it remotely and lock it, so two people cannot apply at once. Ours is in Azure storage.

<!--
Time: 12:30 to 13:15.
Say: In the demo, Terraform saw the changed tag. It compared the code, the state, and
what Azure really had. That is drift detection.
-->

---

# Quiz

1. You write "I want 3 servers". Is that declarative or imperative?
2. Put in order: `apply`, `init`, `plan`.
3. Which command shows changes, but changes nothing?
4. In OOP terms, what is `azurerm_linux_web_app`: a class or an object?
5. You delete the state file and run `apply`. What happens?
6. In our pipeline, when does `terraform apply` run?

<!--
Time: 13:15 to 14:30. Hands up, or a Kahoot with the same questions.
Each question checks one learning goal: 1 goal 2, 2 and 3 goal 4, 4 goal 3, 5 goal 5,
6 goal 6.
Goal 1 is checked in the closing question on the next slide.
-->

---

# Answers

1. Declarative. You say what, not how.
2. `init`, `plan`, `apply`.
3. `terraform plan`.
4. A class. The resource block `site` is the object.
5. Terraform forgot what it made. It tries to create everything again, and fails because the resources already exist in Azure.
6. Only after a merge to `main`. A pull request only gets a plan.

Last question: in one sentence, why would a team use IaC?

<!--
Time: 14:30 to 15:00.
Expected answer: same result every time, history in Git, review, fast to rebuild.
Ask: Did we reach the goals? Quick thumbs up or down.
-->

---

# Sources: Terraform and IaC

<style scoped>section { font-size: 24px; }</style>

- HashiCorp. [Terraform documentation](https://developer.hashicorp.com/terraform/docs).
- HashiCorp. [Get started with Terraform on Azure](https://developer.hashicorp.com/terraform/tutorials/azure-get-started).
- HashiCorp. [Automate Terraform with GitHub Actions](https://developer.hashicorp.com/terraform/tutorials/automation/github-actions).
- HashiCorp. [Dependency lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock).
- HashiCorp. [AzureRM provider](https://registry.terraform.io/providers/hashicorp/azurerm).
- HashiCorp (2023-08-10). [HashiCorp adopts Business Source License](https://www.hashicorp.com/blog/hashicorp-adopts-business-source-license).
- [OpenTofu](https://opentofu.org).
- Morris, K. (2020). Infrastructure as Code (2nd ed.). O'Reilly.
- Brikman, Y. (2022). Terraform: Up and Running (3rd ed.). O'Reilly.
- Fowler, M. (2016). [InfrastructureAsCode](https://martinfowler.com/bliki/InfrastructureAsCode.html).
- HashiCorp (2025-08-26). [Introduction to Terraform](https://www.youtube.com/watch?v=ZFLWA1kQ3ls). Video.

---

# Sources: Azure, GitHub, security

<style scoped>section { font-size: 24px; }</style>

- Microsoft. [App Service overview](https://learn.microsoft.com/en-us/azure/app-service/overview).
- Microsoft. [Use GitHub Actions to connect to Azure with OpenID Connect](https://learn.microsoft.com/en-us/azure/developer/github/connect-from-azure-openid-connect).
- HashiCorp (2026-12-07, updated 2026-12-15). [HCSEC-2026-64: Security update regarding HashiCorp CI systems](https://discuss.hashicorp.com/t/hcsec-2026-64-security-update-regarding-hashicorp-ci-systems-updated-december-15-2026/78844).
- Aikido. [HashiCorp suspends HCP Terraform after finding unauthorized access](https://www.aikido.dev/blog/hcp-terraform-unauthorized-access).
- SafeDep. [Two HashiCorp bots pushed secret-stealing code to 12 repositories](https://safedep.io/blog/hashicorp-ci-bot-secret-theft).
- Fireship (2026-12-11). [The company that guards your secrets just lost its own...](https://www.youtube.com/watch?v=JQ9DVTD6fGw)

Slides and demo code: [github.com/jjgroenendijk/oose-presentation](https://github.com/jjgroenendijk/oose-presentation)

Questions?
