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

How to set up servers by writing code.

<!--
Time: 0:00 to 0:30.
Say: Hi. You already write code for programs. Today we write code for the computers
those programs run on.
-->

---

# Learning goals

After this session you can:

1. Explain what Infrastructure as Code (IaC) is, and why teams use it.
2. Explain the difference between declarative and imperative code.
3. Read a small Terraform file and say what it creates.
4. Name the Terraform steps `init`, `plan`, `apply` and `destroy`.
5. Explain what the state file is.
6. Explain how a pipeline runs Terraform for a pull request and for `main`.

There is a short quiz at the end, and then we check these goals together.

<!--
Time: 0:30 to 1:00.
Say: Keep these six goals in mind. The quiz at the end has a question for each of them.
-->

---

# Words we use today

| Word | Meaning |
|------|---------|
| Infrastructure | What your software runs on, such as servers, networks and databases. |
| Provision | To create and set up infrastructure. |
| Declarative | You say what you want, and the tool works out how. |
| Imperative | You write down every step yourself. |
| State | Terraform's memory of what it created. |
| Drift | The real world no longer matches your code. |

<!--
Time: 1:00 to 1:30.
Say: Do not worry if these words are new. Each one comes back later with an example.
-->

---

# Building it by hand

You need a web server, a database and a network. So you click 40 times in a cloud
website, or you follow a README with 25 steps and forget step 17.

Then you do it again for test, for production, and for the new teammate.

It takes hours, and every copy ends up a little different. A month later, nobody
remembers who changed what, or why.

<!--
Time: 1:30 to 2:15.
Ask: Who has followed a long install guide that did not work? Hands up.
Say: People call this "ClickOps". Servers built by hand drift apart over time.
They are called "snowflake servers", because no two are the same. For a snowflake that
is nice. For a server it is a problem.
-->

---

# Infrastructure as Code

Write your infrastructure down in text files, and treat those files like source code.

- Keep them in Git, so you can see the history.
- Review changes in a pull request.
- Run the same files again and get the same result.
- Build test and production from the same code.

> Infrastructure as Code is an approach to infrastructure automation based on
> practices from software development. (Kief Morris)

<!--
Time: 2:15 to 3:00.
Say: You already use Git, pull requests and code review. IaC uses them for servers too.
-->

---

# Imperative or declarative?

<style scoped>section { font-size: 28px; }</style>

Imperative code is like a recipe. You write every step.

```sh
az webapp create --name "app-oose-$RANDOM" \
  --resource-group rg-oose-terraform-demo --plan asp-oose-terraform-demo
# Run it twice: now you have two web apps.
```

Declarative code is like ordering in a restaurant. You say what you want.

```hcl
resource "azurerm_linux_web_app" "site" {
  name = "app-oose-greendyk"
  # ...
}
# Run it twice: "No changes". You still have one.
```

<!--
Time: 3:00 to 3:45.
Say: Run the recipe twice and it does every step twice. Place the same order twice and
the waiter tells you it is already coming.
When running something twice gives the same result, we call it idempotent.
Terraform is declarative.
-->

---

# Compared with OOP

| OOP | Terraform |
|-----|-----------|
| Class | Resource type, for example `azurerm_linux_web_app` |
| Object | A resource block, for example `site` |
| Fields | Arguments such as `name`, `location` and `https_only` |
| `new` three times | `count = 3` |
| Class with constructor and getters | Module with input variables and outputs |

You can read a Terraform file as a list of objects that should exist.

<!--
Time: 3:45 to 4:30.
Say: The provider gives you the classes. You write the objects, and Terraform creates them.
A module groups several resources into one reusable block, the way a class hides its
fields. You pass in inputs and get outputs back. Teams share modules in a registry.
The comparison is not perfect. Terraform has no inheritance, for example.
-->

---

# What is Terraform?

- HashiCorp released it in 2014.
- You write it in HCL, the HashiCorp Configuration Language.
- Providers are plugins that connect Terraform to Azure, AWS, Google Cloud, Docker,
  GitHub and thousands of other systems.
- Since 2023 it uses the Business Source License (BSL). The community forked it as
  OpenTofu, which has the same language and commands and is open source.
- It is different from ArgoCD. Terraform builds the infrastructure, and ArgoCD deploys
  apps onto it.

<!--
Time: 4:30 to 5:00.
Say: A provider turns your code into calls to an API.
If someone asks: Terraform stopped being open source with version 1.6.
OpenTofu is the open source fork, and the Linux Foundation runs it.
-->

---

# Day 0, day 1, day 2

You do not build infrastructure once and walk away. It needs care for as long as the
app runs.

| Day | What happens | In our demo |
|-----|--------------|-------------|
| Day 0 | Accounts, logins and state storage | `infra/bootstrap/` |
| Day 1 | The first deploy | first `terraform apply` of `infra/` |
| Day 2 and later | Changes, resizing, patches, scaling | a pull request |
| Last day | Removing it | `terraform destroy` |

<!--
Time: 5:00 to 5:45.
Say: Building something once is easy. Most of the work comes after, on day 2, with years
of small changes. Code, review and plan help most there.
Example: the database is too small. You change "small" to "medium" in the code, read the
plan and apply. No clicking.
-->

---

# The workflow

1. Describe what you want in `.tf` files.
2. `terraform init` downloads the providers.
3. `terraform plan` shows what will change, without changing anything.
4. `terraform apply` makes the changes.
5. `terraform destroy` removes everything.

The plan compares your code with the state. It lists what will be created, changed or
deleted, in the right order. Read it before every apply.

<!--
Time: 5:45 to 6:15.
Say: A plan works like "git diff" for servers. You see the difference before anything
happens.
-->

---

# Our tree app as code

<style scoped>section { font-size: 28px; }</style>

| Layer | App code | Terraform resource |
|-------|----------|--------------------|
| Frontend | `app/frontend/` | `azurerm_linux_web_app` |
| Controller | `app/controller/` | `azurerm_linux_web_app` |
| Database | `app/database/` | `azurerm_postgresql_flexible_server` |

The web app needs the address of the database:

```hcl
PGHOST = azurerm_postgresql_flexible_server.db.fqdn
```

Because of this reference, Terraform creates the database first. You never write down
the order yourself.

<!--
Time: 6:15 to 7:00.
Say: Objects that point to other objects are familiar from OOP. Terraform builds a graph
from these references and works through it in the right order.
-->

---

# Demo

A tree register on greendyk.com, with a frontend in HTML, a controller in Python and a
PostgreSQL database.

On the laptop:

1. Open the website and read the code.
2. Run `plan`, change something by hand, run `plan` again and fix it.

In the pipeline:

3. Change the website in a pull request, and the pipeline plans.
4. Merge it, and the pipeline applies and deploys.

<!--
Time: 7:00 to 11:45. Run present/demo.sh, see present/demo.md.
Switch to the terminal with a large font. Keep the Azure portal open in a second tab to
show the result.
While the pipeline runs (steps 9 and 11), switch to the next slide and explain it.
If the demo fails, play the backup video.
-->

---

# Terraform in a pipeline

| Event | What the pipeline does |
|-------|------------------------|
| Pull request | Runs `terraform plan` and posts it as a comment. Changes nothing. |
| Merge to `main` | Runs `terraform apply`, then uploads the website. |

- Nobody applies from a laptop, and every change gets a review first.
- The pipeline logs in to Azure with OIDC. GitHub gives it a short-lived token, so no
  password is stored anywhere.
- The state is kept in Azure storage, so the laptop and the pipeline see the same state.
- A possible next step is policy as code, where a tool checks the plan before apply.
  A rule could be "no database open to the whole internet".

<!--
Show this slide while the pipeline runs.
Say: This is the same plan and apply we ran on the laptop. Now a robot runs it, and only
after a review. The reviewer reads the plan, much like a code review.
Tools such as Open Policy Agent or HashiCorp Sentinel read the plan and stop it when it
breaks a rule. The demo leaves this out to stay small.
-->

---

# The pipeline is a target too

<style scoped>section { font-size: 26px; }</style>

In December 2026 this happened at HashiCorp itself:

- Attackers took over two of HashiCorp's GitHub bot accounts.
- Through those bots they stole pipeline secrets from about 12 repositories, including
  the Azure provider.
- HCP Terraform, the hosted version, was offline from 9 to 15 December.
- No release was changed, and Terraform on your own laptop was not affected.

Lessons for your own pipeline:

- A pipeline can read every secret you give it, so give it as few as possible.
- Commit the lock file `.terraform.lock.hcl`. It pins exact provider versions and checksums.
- Do not upgrade providers automatically. Review an upgrade like any other code change.
- Log in with OIDC, so there is no stored password to steal.

<!--
Time: 11:45 to 12:30.
Say: Because every change is reviewed, the pipeline makes us safer. But the pipeline
itself has a lot of power, and that makes it interesting for attackers. This happened two
weeks ago, at the company that makes Terraform.
Be honest about our demo: it has a lock file and uses OIDC with short-lived tokens
that GitHub only issues for main, but the pipeline may change
the whole Azure subscription. In a real project you would limit it to one resource group.
If asked: HashiCorp says the signing keys were not stolen and no release was changed.
-->

---

# The state file

<style scoped>section { font-size: 26px; }</style>

Terraform compares three things:

| What | Where |
|------|-------|
| What you want | Your `.tf` code |
| What Terraform made before | The state file `terraform.tfstate` |
| What really exists | The real world, read through the provider |

The plan shows where they differ.

- Never edit the state file by hand.
- Keep it out of Git, because it can contain passwords.
- Store it remotely and lock it, so two people cannot apply at the same time. Ours is in
  Azure storage.

<!--
Time: 12:30 to 13:15.
Say: In the demo, Terraform noticed the tag we changed by hand. It compared the code, the
state and what Azure really had. This is called drift detection.
-->

---

# Quiz

1. You write "I want 3 servers". Is that declarative or imperative?
2. Put these in order: `apply`, `init`, `plan`.
3. Which command shows changes but changes nothing?
4. In OOP terms, is `azurerm_linux_web_app` a class or an object?
5. You delete the state file and run `apply`. What happens?
6. In our pipeline, when does `terraform apply` run?

<!--
Time: 13:15 to 14:30. Hands up, or a Kahoot with the same questions.
Each question checks one learning goal: 1 goal 2, 2 and 3 goal 4, 4 goal 3, 5 goal 5,
6 goal 6.
The closing question on the next slide checks goal 1.
-->

---

# Answers

1. Declarative. You say what you want, not how to get it.
2. `init`, `plan`, `apply`.
3. `terraform plan`.
4. A class. The resource block `site` is the object.
5. Terraform has forgotten what it made. It tries to create everything again and fails,
   because the resources already exist in Azure.
6. Only after a merge to `main`. A pull request only gets a plan.

One more: why would a team use IaC? Answer in one sentence.

<!--
Time: 14:30 to 15:00.
Expected answer: the same result every time, history in Git, review, fast to rebuild.
Ask: Did we reach the goals? Thumbs up or down.
-->

---

# Questions?

Slides: [jjgroenendijk.github.io/oose-presentation](https://jjgroenendijk.github.io/oose-presentation)
Source code: [github.com/jjgroenendijk/oose-presentation](https://github.com/jjgroenendijk/oose-presentation)
Sources: [docs/sources.md](https://github.com/jjgroenendijk/oose-presentation/blob/main/docs/sources.md)
