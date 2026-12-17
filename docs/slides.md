---
marp: true
paginate: true
lang: en
title: Infrastructure as Code with Terraform
---

<style>
section {
  background: #000;
  color: #fff;
  align-content: start;
}
section.lead {
  align-content: center;
}
section::after {
  color: #fff;
}
h1,
h2,
h3 {
  color: #fff;
}
a {
  color: #fff;
  text-decoration: underline;
}
code {
  background: #222;
  color: #fff;
}
pre {
  background: #111;
  color: #fff;
  border: 1px solid #555;
}
pre [class*="hljs-"] {
  color: inherit;
}
table {
  display: table;
  width: 100%;
}
table tr,
table tr:nth-child(2n) {
  background: #000;
}
table th,
table td {
  border-color: #555;
}
section.compare {
  display: grid;
  grid-template-columns: 1fr 1fr;
  column-gap: 1em;
  align-content: start;
  align-items: start;
}
section.compare > h1 {
  grid-column: 1 / -1;
}
section.compare > p:nth-of-type(1) {
  grid-column: 1;
  grid-row: 2;
}
section.compare > p:nth-of-type(2) {
  grid-column: 2;
  grid-row: 2;
}
section.compare > pre:nth-of-type(1) {
  grid-column: 1;
  grid-row: 3;
}
section.compare > pre:nth-of-type(2) {
  grid-column: 2;
  grid-row: 3;
}
section.compare > p:nth-of-type(3) {
  grid-column: 1 / -1;
  grid-row: 4;
}
</style>

<!-- _class: lead -->

# Infrastructure as Code
## with Terraform

Build cloud infrastructure by writing code.

Follow along:

Code: `https://github.com/jjgroenendijk/oose-presentation`
Demo app: `https://app-oose-greendyk.azurewebsites.net/`
Slides: `https://jjgroenendijk.github.io/oose-presentation`

<!--
Tijd: 0:00 tot 0:30.
Introductie.
Met cloud infrastructure bedoelen we bijvoorbeeld de configuratie van AWS, Azure, GCP.
-->

---

# Learning goals

After this session you can:

1. Explain what Infrastructure as Code (IaC) is, and why teams use it.
2. Explain the difference between imperative and declarative code.
3. Name the Terraform steps `init`, `plan`, `apply` and `destroy`.
4. Explain what the state file is, and why you store it remotely.

<!--
Tijd: 0:30 tot 1:00.

De leerdoelen voor jullie voor deze presentatie zijn:

1. Uitleggen wat IaC is, en waarom teams het gebruiken.
2. Uitleggen wat het verschil tussen imperatief en declaratief is.
3. De gebruikelijke Terraform-stappen benoemen: init, plan, apply, destroy.
4. Uitleggen wat een state file is, en waarom je hem remote opslaat.

Aan het eind toetst de quiz elk doel met één vraag.
-->

---

# ClickOps

You need a web app, a database or a network change.
You open the cloud portal, and you click.
It works once.
Then you need it again for test, for production, and for a teammate.

- Every copy is hopefully the same?
- Nobody knows who changed what, or why.
- Nobody can rebuild it quickly after a mistake.

<!--
Tijd: 1:00 tot 1:45.

Mensen maken fouten.
Houden niet van repetitief werk.
Om audit logs door te spitten om wijzigingen te checken is vermoeiend.
-->

---

# Infrastructure as Code

Write infrastructure in code

- Keep it in Git, with history.
- A teammate reviews every change in a pull request.
- You run the same files again and get the same result.
- You build test and production from the same code.

<!--
Tijd: 1:45 tot 2:15.

IaC lost de problemen van ClickOps op

- Geschiedenis:
  Git laat zien wie wat veranderde, wanneer en waarom.
  Je hoeft geen audit logs meer door te spitten.
- Review:
  Teamgenoot ziet elke wijziging voordat hij live gaat.
  Fouten vang je vroeg.
- Herhaalbaar. 
  Dezelfde code geeft elke keer hetzelfde resultaat.
  Geen repetitief klikwerk meer.
- Gelijke omgevingen:
  Test en productie komen uit dezelfde code.
  Wat in test werkt, werkt ook in productie.
- Snel herstellen:
  Gaat iets mis, dan bouw je alles opnieuw op uit de code.
  Of zet een oude commit terug.
- Documentatie:
  Code beschrijft precies wat er draait.

-->

---

<!-- _class: compare -->

# Imperative or declarative?

<style scoped>section { font-size: 28px; }</style>

Imperative code is a recipe. You write down every step.

```sh
az webapp create \
  --name "app-oose-$RANDOM" \
  --resource-group rg-oose-terraform-demo \
  --plan asp-oose-terraform-demo
```

Declarative code is an order in a restaurant. You say what you want.

```hcl
resource "azurerm_linux_web_app" "site" {
  name = "app-oose-greendyk"
  # ...
}
```

<!--
Tijd: 2:15 tot 2:45.

Een script met CLI stappen is imperatief. Draai je het 2x, dan wordt alles 2 keer uitgevoerd.
Zeg: De CLI's az, aws en gcloud zijn imperative. Draai je het script twee keer, dan doet
het elke stap twee keer.

Terraform is declaratief.
Het vergelijkt wat je wilt met wat er bestaat, en voert alleen het verschil uit.

Geeft iets bij twee keer draaien hetzelfde resultaat? Dan heet dat idempotent.
-->

---

<!-- _class: compare -->

# OOP: a class is a resource type

<style scoped>section { font-size: 28px; }</style>

In Python, you import a class that someone else wrote:

```python
from azure_classes import LinuxWebApp
```

In Terraform, the provider brings the classes:

```hcl
terraform {
  required_providers {
    azurerm = { source = "hashicorp/azurerm" }
  }
}
# Brings azurerm_linux_web_app,
# azurerm_resource_group, ...
```

<!--
Tijd: 2:45 tot 3:15.

Een class schrijf je meestal niet zelf.
Je haalt hem uit een library.
In Terraform heet die library een provider.

- azurerm:
  Brengt honderden resource types mee.
  Eén voor elk soort ding in Azure.
- Bron:
  infra/providers.tf.
  `terraform init` downloadt de provider.
-->

---

<!-- _class: compare -->

# OOP: an object is a resource block

<style scoped>section { font-size: 28px; }</style>

Python makes an object from a class:

```python
site = LinuxWebApp(
    name="app-oose-greendyk",
    location="northeurope",
)
```

Terraform describes an object that should exist:

```hcl
resource "azurerm_linux_web_app" "site" {
  name     = "app-oose-greendyk"
  location = "northeurope"
}
```

The type is the class.
`site` is the variable name.

<!--
Tijd: 3:15 tot 3:45.

Python maakt het object in het geheugen.
Stopt het programma, dan is het object weg.

Terraform maakt het object echt aan in Azure.
Het blijft bestaan.

`site` is alleen de naam in je code.
In Azure heet de web app app-oose-greendyk.
-->

---

<!-- _class: compare -->

# OOP: fields are arguments and attributes

<style scoped>section { font-size: 26px; }</style>

In Python, an object reads fields of other objects:

```python
site = LinuxWebApp(
    plan_id=plan.id,
)

print(site.default_hostname)
```

Terraform works the same way:

```hcl
resource "azurerm_linux_web_app" "site" {
  service_plan_id = azurerm_service_plan.web.id
}

output "url" {
  value = azurerm_linux_web_app.site.default_hostname
}
```

<!--
Tijd: 3:45 tot 4:15.

- Arguments:
  Geef je zelf mee, zoals de naam.
- Attributes:
  Krijg je terug van Azure, zoals het id of de hostname.
  Die ken je pas nadat Azure het object heeft gemaakt.
- Volgorde:
  Elke verwijzing vertelt Terraform wat eerst moet.
  Eerst het service plan, dan de web app.

Bron: infra/web.tf en infra/outputs.tf.
-->

---

<!-- _class: compare -->

# OOP: `new` in a loop is `count`

<style scoped>section { font-size: 28px; }</style>

Python makes three objects in a loop:

```python
sites = [
    LinuxWebApp(name=f"app-oose-{i}")
    for i in range(3)
]
```

Terraform uses `count`:

```hcl
resource "azurerm_linux_web_app" "site" {
  count = 3
  name  = "app-oose-${count.index}"
}
```

<!--
Tijd: 4:15 tot 4:45.

count = 3 geeft drie web apps: app-oose-0, app-oose-1 en app-oose-2.
Zet je count op 2, dan verwijdert Terraform er één.
Je zegt hoeveel je wilt, niet hoe.
Dat is weer declaratief.

Voor een lijst met namen gebruik je for_each.
-->

---

<!-- _class: compare -->

# OOP: a module is a class

<style scoped>section { font-size: 26px; }</style>

A Python class hides its parts:

```python
class Website:
    def __init__(self, name):
        self._app = LinuxWebApp(name=name)
        self._db = PostgresServer(name=name)

    @property
    def url(self):
        return self._app.default_hostname
```

A Terraform module takes variables and gives outputs:

```hcl
module "shop" {
  source = "./modules/website"
  name   = "shop"
}
# Read the result with module.shop.url
```

<!--
Tijd: 4:45 tot 5:15.

Een module is een map met .tf-bestanden.
In ./modules/website staan de web app, de database, variable "name" en output "url".

- Variables:
  De parameters van de constructor.
  Daar geef je waarden mee.
- Outputs:
  De getters.
- Inhoud:
  Hoeft de gebruiker niet te kennen.

Teams delen modules in de Terraform Registry.
Onze demo gebruikt geen modules, zo zie je alles in één oogopslag.

De vergelijking klopt niet helemaal.
Terraform kent geen inheritance en geen methods.
-->

---

<!-- _class: compare -->

# OOP: an adapter with modules

<style scoped>section { font-size: 26px; }</style>

`modules/postgres-azure`:

`modules/postgres-aws`:

```hcl
variable "size" {}

resource "azurerm_postgresql_flexible_server" "db" {
  sku_name = { small = "B_Standard_B1ms" }[var.size]
}

output "host" {
  value = azurerm_postgresql_flexible_server.db.fqdn
}
```

```hcl
variable "size" {}

resource "aws_db_instance" "db" {
  engine         = "postgres"
  instance_class = { small = "db.t4g.micro" }[var.size]
}

output "host" {
  value = aws_db_instance.db.address
}
```

Same input `size`, same output `host`.
Switch cloud by changing one line: `source = "./modules/postgres-aws"`.

<!--
Tijd: 5:15 tot 5:45.

Dit is het adapter pattern.
Eén interface: variable "size" erin, output "host" eruit.
Per cloud een module die dat vertaalt.

De rest van de code kent alleen de interface:
module "db" { source = "./modules/postgres-azure", size = "small" }
PGHOST = module.db.host

Beperkingen:

- Geen echte interface:
  Terraform controleert niet of beide modules dezelfde variables en outputs hebben.
  Het is een afspraak, geen contract.
- source kan geen variable zijn:
  Kiezen met var.cloud kan alleen met twee module blocks en count.
  Dat wordt rommelig.
  Meestal kies je per omgeving een andere root-map.
- Kleinste gemene deler:
  De interface bevat alleen wat elke cloud heeft.
  Specifieke features, zoals firewall rules of security groups, regel je per module.
- "small" is niet overal gelijk:
  B1ms op Azure en t4g.micro op AWS verschillen in geheugen, prijs en snelheid.
- In de praktijk:
  Bijna niemand wisselt echt van cloud.
  Teams gebruiken dit patroon vooral om één module in veel projecten te hergebruiken.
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

A provider is a plugin for one API.
Terraform has providers for Azure, AWS, Google Cloud, GitHub, Cloudflare and thousands more.

<!--
Tijd: 5:45 tot 6:15.

Elke cloud heeft een eigen IaC-tool.
Die werkt alleen voor die cloud.
Terraform werkt voor allemaal, met dezelfde taal en workflow.
Je schrijft wel per cloud andere resources.
Een Azure web app is geen AWS Lambda.

- Geschiedenis:
  HashiCorp bracht Terraform uit in 2014.
- Licentie:
  Sinds 2023 Business Source License, dus geen open source meer.
- OpenTofu:
  Open source fork, beheerd door de Linux Foundation.
  Zelfde taal, zelfde commands.

Pulumi ondersteunt meer talen, niet meer clouds.
Veel Pulumi providers zijn afgeleid van de Terraform providers.

Nadelen van Pulumi:

- Complexe code:
  Met loops, if's en libraries wordt infrastructure een programma.
  Een reviewer moet de code in zijn hoofd uitvoeren om te zien wat er gemaakt wordt.
  HCL is bewust beperkt, zo blijft een .tf-bestand een leesbare lijst.
- Meer onderdelen:
  Je hebt een runtime en package manager nodig, zoals Node.js met npm of Python met pip.
  Op elke laptop en in elke pipeline.
  Terraform is één binary.
- Providers lopen achter:
  Nieuwe features komen vaak eerst in Terraform.
  Uitzondering: azure-native, direct gegenereerd uit de Azure API.
- State:
  Standaard in Pulumi Cloud, betaald per resource voor teams.
  S3 of Azure Blob kan ook, maar vraagt extra werk.
- Kleinere community:
  Minder voorbeelden, modules en vacatures.
  Terraform is de standaard.

Voordeel van Pulumi: open source onder Apache 2.0.

Pulumi past bij teams van developers die infrastructure in hun eigen taal willen testen.
Terraform past bij gemengde teams waar iedereen de infrastructure moet kunnen lezen.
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
Tijd: 6:15 tot 6:45.

Komt uit onze demo: infra/main.tf.
Op AWS schrijf je aws_s3_bucket of aws_instance.
De vorm blijft hetzelfde.

Let op de tag managed_by.
Die passen we straks in de demo met de hand aan.
-->

---

# The workflow

1. `terraform init` downloads the providers.
2. `terraform plan` shows what will change. It changes nothing.
3. `terraform apply` makes the changes.
4. `terraform destroy` removes everything.

In a plan:
`+` create, `~` update in place, `-` delete, `-/+` delete and create again.

<!--
Tijd: 6:45 tot 7:15.

Een plan is als "git diff" voor infrastructure.
Lees hem altijd voordat je apply draait.

- Let op -/+:
  Sommige wijzigingen, zoals een nieuwe naam, dwingen delete en create af.
  Bij een database ben je dan je data kwijt.
-->

---

# State file

<style scoped>section { font-size: 24px; }</style>

Terraform remembers the state with a state file.

On every plan, Terraform compares three things:

| What | Where |
|------|-------|
| What you want | The `.tf` code |
| What Terraform made before | State file `terraform.tfstate` |
| What really exists | The cloud, read through the provider |

- Configuration drift is when cloud is different from code.
- Keep the state out of Git. It can contain passwords.
- Store it remotely and lock it. Then two people cannot apply at once.

<!--
Tijd: 7:15 tot 8:00.

Zonder state weet Terraform niet welke resources van hem zijn.

- Remote opslag:
  Azure Storage, S3 of Cloud Storage.
  Wij gebruiken een Azure storage account.
- Gedeeld:
  Mijn laptop en de pipeline gebruiken dezelfde state.

Waarom remote en niet op je laptop?

- Samenwerken:
  Staat de state alleen op jouw laptop, dan weet je teamgenoot niet wat er bestaat.
  Zijn plan wil dan alles opnieuw aanmaken.
- Pipeline:
  Een pipeline draait op een tijdelijke machine.
  Na de run is die machine weg, en een lokale state ook.
- Locking:
  Een remote backend zet een lock tijdens plan en apply.
  Twee applies tegelijk kunnen de state kapot maken of resources dubbel aanmaken.
  Azure Storage gebruikt een blob lease, S3 een lock file, Cloud Storage een lock object.
- Niet kwijtraken:
  Laptop stuk of gestolen? Dan is de state weg en vergeet Terraform alles wat het maakte.
  Remote opslag heeft versies en soft delete, dus je zet een oude versie terug.
- Beveiliging:
  De state bevat secrets als platte tekst, zoals ons database-wachtwoord.
  Remote is hij versleuteld en bepaal je met rechten wie hem mag lezen.

-->

---

# Terraform in a pipeline

| When | What GitHub Actions does |
|------|--------------------------|
| Pull request | Runs `terraform plan` and posts the result as a comment. |
| Merge to `main` | Runs `terraform apply` and uploads the website. |

- Nobody applies from a laptop. A teammate reviews every plan.
- The pipeline logs in with OIDC. No cloud password in the repository.
- Next step: policy as code. A tool checks the plan before apply.

<!--
Tijd: 8:00 tot 8:30.

Dit laat ik straks in de demo zien.

Zelfde plan en apply als op de laptop.
Nu draait GitHub het, en pas na een review.

- OIDC:
  GitHub geeft de pipeline een token dat kort geldig is.
  Werkt op AWS en Google Cloud hetzelfde: een role die tokens van GitHub vertrouwt.
- Policy as code:
  Voorbeeldregel: "geen database open voor het hele internet".
  Tools: Open Policy Agent en HashiCorp Sentinel.
  Onze demo laat dit weg om klein te blijven.
-->

---

# Demo: a tree app as code

<style scoped>section { font-size: 28px; }</style>


Terraform builds:
- Azure App Service plan
- Linux web app
- PostgreSQL server.

Terraform decides the order of deployment.

See the code at:
`https://github.com/jjgroenendijk/oose-presentation/`

The tree registry app runs on:
`https://app-oose-greendyk.azurewebsites.net`.

<!--
Tijd: 8:30 tot 12:30.

Ik draai present/demo.sh zelf, zie present/demo.md.
Het publiek kijkt alleen mee.

- Volgorde:
  Terraform ziet dat de web app het adres van de database nodig heeft.
  Daarom maakt hij eerst de database.
- Scherm:
  Terminal met groot lettertype.
  Azure portal open in een tweede tab.
- Pipeline draait (stap 9 en 11):
  Vertel wat de pipeline nu doet: plan bij de pull request, apply na de merge.
-->

---

# Security notice

<style scoped>section { font-size: 26px; }</style>

December 2026, at HashiCorp itself:

- Attackers took over two HashiCorp bot accounts on GitHub.
- They stole pipeline secrets from about 12 repositories, including the Azure provider.
- HCP Terraform, the hosted version, was down from 9 to 15 December.
- No release was changed. Terraform on your laptop was not affected.

Lessons:

- A pipeline can read every secret you give it. Give it as few as possible.
- Review provider upgrades like any other code change.
- Use OIDC instead of stored passwords.

<!--
Tijd: 12:30 tot 13:00.

De pipeline maakt ons veiliger: een teamgenoot controleert elke wijziging.
Maar de pipeline heeft ook veel macht.
Daarom willen aanvallers hem hebben.
Twee weken geleden gebeurde dit bij het bedrijf dat Terraform maakt.

- Onze demo:
  Heeft een lock file en gebruikt OIDC.
  Maar de pipeline heeft Contributor op de hele Azure subscription.
  In een echt project geef je hem één resource group.
- Als iemand het vraagt:
  Volgens HashiCorp zijn de signing keys niet gestolen.
-->

---

# Quiz

<style scoped>section { font-size: 28px; }</style>

1. Name one reason to use IaC instead of clicking in the portal.
2. Is Terraform imperative or declarative?
3. Put these steps in order: `apply`, `destroy`, `init`, `plan`.
4. What does the state file remember?
   Where do you keep it: on your laptop, in Git, or in cloud storage?

<!--
Tijd: 13:00 tot 14:00.

Antwoorden:

1. Eén is genoeg: elke keer hetzelfde resultaat, geschiedenis in Git, review, snel opnieuw bouwen.
2. Declaratief.
   Je zegt wat je wilt, Terraform bedenkt hoe.
3. init, plan, apply, destroy.
4. Wat Terraform eerder heeft gemaakt.
   In cloud storage: samenwerken, locking, niet kwijtraken.
   Niet in Git, want de state bevat secrets.
-->

---

<!-- _class: lead -->

# Questions?

Slides: [jjgroenendijk.github.io/oose-presentation](https://jjgroenendijk.github.io/oose-presentation)
Code: [github.com/jjgroenendijk/oose-presentation](https://github.com/jjgroenendijk/oose-presentation)
Sources: [docs/sources.md](https://github.com/jjgroenendijk/oose-presentation/blob/main/docs/sources.md)

<!--
Tijd: 14:00 tot 15:00.

Vragen uit de zaal.
-->
