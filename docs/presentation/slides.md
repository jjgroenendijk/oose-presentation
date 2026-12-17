---
marp: true
paginate: true
lang: en
title: Infrastructure as Code with Terraform
---

# Infrastructure as Code
## with Terraform

You build servers by writing code.

<!--
Time: 0:00 to 0:30.
Say: Hi. You already write code for programs. Today we write code for the computers
those programs run on.
-->

---

# Learning goals

After this session you can:

1. Explain what Infrastructure as Code (IaC) is, and why teams use it.
2. Explain the difference between imperative and declarative code.
3. Read a small Terraform file and say what it creates.
4. Name the steps `init`, `plan`, `apply` and `destroy`.
5. Explain what the state file is.
6. Explain what a pipeline does with Terraform.

<!--
Time: 0:30 to 1:00.
Say: Keep these six goals in mind. At the end we check them together.
-->

---

# What is infrastructure?

Your app does not run on its own. It needs:

- a server that runs the code
- a database that stores the data
- a network that connects everything

Together, this is called infrastructure.

In the past, companies bought these servers. Now you rent them in the cloud, for
example from Microsoft Azure. You pay by the hour.

<!--
Time: 1:00 to 1:45.
Say: Your project runs on your own laptop now. But users cannot reach your laptop. So
you put your app on a server in the cloud. The cloud is just someone else's computer
that you rent.
-->

---

# Building it by hand

You need a server, a database and a network. You click 40 times in the Azure website.
Or you follow a guide with 25 steps and forget step 17.

Then you do it all again. For the test environment, for production, and for your new
teammate.

This takes hours. Every copy ends up a little different. And after a month, nobody
remembers who changed what.

<!--
Time: 1:45 to 2:30.
Ask: Who has followed a long install guide that did not work? Hands up.
Say: People call this "ClickOps". Servers you build by hand drift apart over time.
We call them "snowflake servers", because every snowflake is different. For a snowflake
that is nice. For a server it is a problem.
-->

---

# Infrastructure as Code

You write your infrastructure down in text files. You treat those files like normal
code.

- You keep them in Git. So you see the history.
- A teammate checks every change in a pull request.
- You run the same files again and get the same result.
- You build test and production from the same code.

<!--
Time: 2:30 to 3:00.
Say: You already know Git, pull requests and code reviews. With IaC you use them for
servers too.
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
}
# Run it twice? "No changes". You still have one.
```

<!--
Time: 3:00 to 3:45.
Say: Run the recipe twice, and it does every step twice. Order the same dish twice, and
the waiter says: it is already coming.
When running something twice gives the same result, we call it idempotent.
Terraform is declarative.
-->

---

# Just like OOP

| OOP | Terraform |
|-----|-----------|
| Class | Resource type, such as `azurerm_linux_web_app` |
| Object | Resource block, such as `site` |
| Fields | Arguments, such as `name` and `location` |
| `new` three times | `count = 3` |

A Terraform file is a list of objects that should exist.

<!--
Time: 3:45 to 4:15.
Say: The provider gives you the classes. You write the objects. Terraform creates them
for real in Azure.
The comparison is not perfect. Terraform has no inheritance, for example.
-->

---

# What is Terraform?

- A tool from the company HashiCorp, from 2014.
- You write it in HCL, the HashiCorp Configuration Language.
- A provider is a plugin. It turns your code into instructions for Azure, AWS, GitHub
  or one of thousands of other systems.

<!--
Time: 4:15 to 4:45.
If someone asks: since 2023 Terraform is no longer open source. The community made an
open source copy, OpenTofu. It works the same way.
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

- `azurerm_resource_group` is the resource type. A resource group is a folder in Azure.
- `demo` is the name of this object in your code.
- The rest are the fields: the name in Azure, the data center and two labels.

<!--
Time: 4:45 to 5:30.
Say: This comes from our demo, from infra/main.tf. Read it out loud together.
Note the managed_by tag. We change it by hand later in the demo.
-->

---

# The workflow

1. You describe what you want in `.tf` files.
2. `terraform init` downloads the providers.
3. `terraform plan` shows what will change. It changes nothing itself.
4. `terraform apply` makes the changes.
5. `terraform destroy` removes everything.

Always read the plan before you apply.

<!--
Time: 5:30 to 6:00.
Say: A plan is like "git diff" for servers. You see the difference before anything
happens.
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
| What really exists | Azure itself |

Does Azure differ from your code? That is called drift. The plan shows it.

- Never edit the state file by hand.
- Keep it out of Git. It can contain passwords.

<!--
Time: 6:00 to 6:45.
Say: Without the state, Terraform does not know which servers belong to it. We keep the
state in Azure storage. So my laptop and the pipeline use the same state.
-->

---

# Our tree app as code

<style scoped>section { font-size: 28px; }</style>

The demo app is a register of trees. It needs two resources:

- a web app for the frontend and the controller (Python)
- a PostgreSQL database

The web app needs the address of the database:

```hcl
PGHOST = azurerm_postgresql_flexible_server.db.fqdn
```

Because of this reference, Terraform creates the database first. You do not write down
the order.

<!--
Time: 6:45 to 7:15.
Say: An object that points to another object: you know this from OOP. Terraform follows
these references and picks the right order itself.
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
4. We merge. The pipeline runs `apply`.

<!--
Time: 7:15 to 11:45. Run present/demo.sh, see present/demo.md.
Switch to the terminal with a large font. Keep the Azure portal open in a second tab.
While the pipeline runs (steps 9 and 11), show the next slide and explain it.
If the demo fails, play the backup video.
-->

---

# Terraform in a pipeline

A pipeline is a script that GitHub runs for you after every push.

| When | What the pipeline does |
|------|------------------------|
| Pull request | Runs `terraform plan` and posts the result as a comment. |
| Merge to `main` | Runs `terraform apply` and puts the website online. |

- Nobody runs `apply` from a laptop.
- A teammate reads the plan before anything changes.

<!--
Show this slide while the pipeline runs.
Say: This is the same plan and apply as on the laptop. Now GitHub runs it, and only
after a review. The reviewer reads the plan, just like in a code review.
The pipeline logs in to Azure without a stored password. GitHub gives it a token that
is only valid for a short time. This is called OIDC.
-->

---

# The pipeline is a target too

In December 2026 this happened at HashiCorp itself:

- Attackers took over two HashiCorp bot accounts on GitHub.
- They stole secrets from the pipelines of about 12 repositories.
- The online version of Terraform was down for six days.

What do you learn from this?

- A pipeline can read every secret you give it. Give it as few as possible.
- Commit the lock file `.terraform.lock.hcl`. It fixes the versions of your providers.

<!--
Time: 11:45 to 12:30.
Say: The pipeline makes us safer, because a teammate checks every change. But the
pipeline also has a lot of power. That is why attackers want it. This happened two weeks
ago, at the company that makes Terraform.
Be honest about our demo: it has a lock file and uses OIDC. But the pipeline may change
the whole Azure subscription. In a real project you give it fewer rights.
If someone asks: HashiCorp says no release was changed. Terraform on your own laptop was
safe. HCP Terraform was down from 9 to 15 December.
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
