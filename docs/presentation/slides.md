---
marp: true
theme: default
paginate: true
lang: nl
title: Infrastructure as Code met Terraform
description: Kennisdeling voor OOSE-studenten. Bouw servers met code in plaats van met de hand.
date: 2026-12-17
duration: 15 min
format: presentatie met live demo
demo: demo.md
repository: https://github.com/jjgroenendijk/oose-presentation
site: https://greendyk.com
---

# Infrastructure as Code
## met Terraform

Je bouwt servers door code te schrijven.

<!--
Tijd: 0:00 tot 0:30.
Zeg: Hoi. Jullie schrijven al code voor programma's. Vandaag schrijven we code voor de
computers waar die programma's op draaien.
-->

---

# Leerdoelen

Na deze sessie kun je:

1. Uitleggen wat Infrastructure as Code (IaC) is, en waarom teams het gebruiken.
2. Het verschil uitleggen tussen imperative en declarative code.
3. Een klein Terraform-bestand lezen en zeggen wat het maakt.
4. De stappen `init`, `plan`, `apply` en `destroy` noemen.
5. Uitleggen wat de state file is.
6. Uitleggen wat een pipeline met Terraform doet.

Aan het eind doen we een korte quiz.

<!--
Tijd: 0:30 tot 1:00.
Zeg: Onthoud deze zes doelen. De quiz aan het eind heeft voor elk doel een vraag.
-->

---

# Wat is infrastructure?

Je app draait niet zomaar. Hij heeft dingen nodig:

- een server die de code uitvoert
- een database die de gegevens bewaart
- een netwerk dat alles verbindt

Dat samen heet infrastructure.

Vroeger kocht je die servers zelf. Nu huur je ze in de cloud, bijvoorbeeld bij
Microsoft Azure. Je betaalt per uur.

<!--
Tijd: 1:00 tot 1:45.
Zeg: Jullie project draait nu op je eigen laptop. Maar een gebruiker kan niet op jouw
laptop. Daarom zet je je app op een server in de cloud. De cloud is gewoon de computer
van iemand anders, die je huurt.
-->

---

# Met de hand bouwen

Je hebt een server, een database en een netwerk nodig. Je klikt 40 keer in de website
van Azure. Of je volgt een handleiding van 25 stappen en vergeet stap 17.

Daarna doe je alles opnieuw. Voor de testomgeving, voor productie en voor je nieuwe
teamgenoot.

Dat kost uren. Elke kopie wordt een beetje anders. En na een maand weet niemand meer
wie wat heeft veranderd.

<!--
Tijd: 1:45 tot 2:30.
Vraag: Wie heeft weleens een lange installatiehandleiding gevolgd die niet werkte?
Handen omhoog.
Zeg: Mensen noemen dit "ClickOps". Servers die je met de hand bouwt, groeien uit elkaar.
We noemen ze "snowflake servers", want elke sneeuwvlok is anders. Bij een sneeuwvlok is
dat mooi. Bij een server is het een probleem.
-->

---

# Infrastructure as Code

Je schrijft je infrastructure op in tekstbestanden. Die bestanden behandel je als
gewone code.

- Je zet ze in Git. Zo zie je de geschiedenis.
- Een teamgenoot controleert elke wijziging in een pull request.
- Je voert dezelfde bestanden opnieuw uit en krijgt hetzelfde resultaat.
- Je bouwt test en productie met dezelfde code.

<!--
Tijd: 2:30 tot 3:00.
Zeg: Git, pull requests en code reviews kennen jullie al. Bij IaC gebruik je die ook
voor servers.
-->

---

# Imperative of declarative?

<style scoped>section { font-size: 28px; }</style>

Imperative code is een recept. Jij schrijft elke stap op.

```sh
az webapp create --name "app-oose-$RANDOM" \
  --resource-group rg-oose-terraform-demo --plan asp-oose-terraform-demo
# Twee keer uitvoeren? Dan heb je twee web apps.
```

Declarative code is een bestelling in een restaurant. Jij zegt wat je wilt.

```hcl
resource "azurerm_linux_web_app" "site" {
  name = "app-oose-greendyk"
}
# Twee keer uitvoeren? "No changes". Je hebt er nog steeds een.
```

<!--
Tijd: 3:00 tot 3:45.
Zeg: Voer je het recept twee keer uit, dan doet het elke stap twee keer. Bestel je
twee keer hetzelfde, dan zegt de ober: komt eraan.
Geeft iets bij twee keer uitvoeren hetzelfde resultaat? Dan heet dat idempotent.
Terraform is declarative.
-->

---

# Net als OOP

| OOP | Terraform |
|-----|-----------|
| Class | Resource type, zoals `azurerm_linux_web_app` |
| Object | Resource block, zoals `site` |
| Fields | Arguments, zoals `name` en `location` |
| Drie keer `new` | `count = 3` |

Een Terraform-bestand is een lijst met objects die moeten bestaan.

<!--
Tijd: 3:45 tot 4:15.
Zeg: De provider geeft je de classes. Jij schrijft de objects. Terraform maakt ze
echt aan in Azure.
De vergelijking klopt niet helemaal. Terraform kent bijvoorbeeld geen inheritance.
-->

---

# Wat is Terraform?

- Een tool van het bedrijf HashiCorp, uit 2014.
- Je schrijft het in HCL, de HashiCorp Configuration Language.
- Een provider is een plugin. Die vertaalt jouw code naar opdrachten voor Azure,
  AWS, GitHub of een van duizenden andere systemen.

<!--
Tijd: 4:15 tot 4:45.
Als iemand het vraagt: sinds 2023 is Terraform geen open source meer. De community
maakte een open source kopie: OpenTofu. Die werkt hetzelfde.
-->

---

# Een Terraform-bestand lezen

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

- `azurerm_resource_group` is het resource type. Een resource group is een map in
  Azure.
- `demo` is de naam van dit object in je code.
- De rest zijn de fields: de naam in Azure, het datacenter en twee labels.

<!--
Tijd: 4:45 tot 5:30.
Zeg: Dit komt uit onze demo, uit infra/main.tf. Lees het samen hardop.
Let op de tag managed_by. Die veranderen we straks in de demo met de hand.
-->

---

# De workflow

1. Je beschrijft wat je wilt in `.tf`-bestanden.
2. `terraform init` downloadt de providers.
3. `terraform plan` laat zien wat er gaat veranderen. Het verandert zelf niets.
4. `terraform apply` voert de wijzigingen uit.
5. `terraform destroy` ruimt alles op.

Lees het plan altijd voordat je apply doet.

<!--
Tijd: 5:30 tot 6:00.
Zeg: Een plan is als "git diff" voor servers. Je ziet het verschil voordat er iets
gebeurt.
-->

---

# De state file

<style scoped>section { font-size: 28px; }</style>

Terraform onthoudt wat het heeft gemaakt. Dat geheugen heet de state file.

Bij elk plan vergelijkt Terraform drie dingen:

| Wat | Waar |
|-----|------|
| Wat jij wilt | Je `.tf`-code |
| Wat Terraform eerder maakte | De state file `terraform.tfstate` |
| Wat echt bestaat | Azure zelf |

Wijkt Azure af van je code? Dat heet drift. Het plan laat het zien.

- Pas de state file nooit met de hand aan.
- Zet hem niet in Git. Er kunnen wachtwoorden in staan.

<!--
Tijd: 6:00 tot 6:45.
Zeg: Zonder state weet Terraform niet welke servers van hem zijn. Wij bewaren de state
in Azure storage. Zo gebruiken mijn laptop en de pipeline dezelfde state.
-->

---

# Onze boomapp als code

<style scoped>section { font-size: 28px; }</style>

De demo-app is een register van bomen. Hij heeft twee resources nodig:

- een web app voor de frontend en de controller (Python)
- een PostgreSQL database

De web app moet het adres van de database weten:

```hcl
PGHOST = azurerm_postgresql_flexible_server.db.fqdn
```

Door deze verwijzing maakt Terraform eerst de database. De volgorde hoef jij niet op
te schrijven.

<!--
Tijd: 6:45 tot 7:15.
Zeg: Een object dat naar een ander object wijst, kennen jullie uit OOP. Terraform volgt
die verwijzingen en kiest zelf de goede volgorde.
-->

---

# Demo

De boomapp staat live op greendyk.com.

Op de laptop:

1. We openen de website en lezen de code.
2. We draaien `plan`. Iemand verandert Azure met de hand. `plan` ziet de drift en
   `apply` herstelt hem.

In de pipeline:

3. We veranderen de website in een pull request. De pipeline draait `plan`.
4. We doen een merge. De pipeline draait `apply`.

<!--
Tijd: 7:15 tot 11:45. Start present/demo.sh, zie present/demo.md.
Wissel naar de terminal met een groot lettertype. Houd de Azure portal open in een
tweede tab.
Terwijl de pipeline draait (stap 9 en 11), toon je de volgende dia en leg je hem uit.
Als de demo faalt, speel je de backup-video af.
-->

---

# Terraform in een pipeline

Een pipeline is een script dat GitHub voor je uitvoert, na elke push.

| Wanneer | Wat de pipeline doet |
|---------|----------------------|
| Pull request | Draait `terraform plan` en zet het resultaat als comment op de pull request. |
| Merge naar `main` | Draait `terraform apply` en zet de website online. |

- Niemand draait `apply` vanaf een laptop.
- Een teamgenoot leest het plan voordat er iets verandert.

<!--
Toon deze dia terwijl de pipeline draait.
Zeg: Dit is hetzelfde plan en dezelfde apply als op de laptop. Nu voert GitHub het uit, en pas
na een review. De reviewer leest het plan, net als bij een code review.
De pipeline logt in bij Azure zonder opgeslagen wachtwoord. GitHub geeft hem een token
dat maar kort geldig is. Dat heet OIDC.
-->

---

# De pipeline is ook een doelwit

In december 2026 gebeurde dit bij HashiCorp zelf:

- Aanvallers namen twee bot-accounts van HashiCorp op GitHub over.
- Ze stalen secrets uit de pipelines van ongeveer 12 repositories.
- De online versie van Terraform lag zes dagen plat.

Wat leer je hiervan?

- Een pipeline kan elk secret lezen dat je hem geeft. Geef hem zo weinig mogelijk.
- Commit de lock file `.terraform.lock.hcl`. Die legt de versies van je providers vast.

<!--
Tijd: 11:45 tot 12:30.
Zeg: De pipeline maakt ons veiliger, want een teamgenoot controleert elke wijziging.
Maar de pipeline heeft ook veel macht. Daarom willen aanvallers hem hebben. Dit gebeurde
twee weken geleden, bij het bedrijf dat Terraform maakt.
Wees eerlijk over onze demo: hij heeft een lock file en gebruikt OIDC. Maar de pipeline
mag het hele Azure-abonnement aanpassen. In een echt project geef je hem minder rechten.
Als iemand het vraagt: HashiCorp zegt dat er geen release is aangepast. Terraform op je
eigen laptop was veilig. HCP Terraform lag plat van 9 tot 15 december.
-->

---

# Quiz

1. Je schrijft "ik wil 3 servers". Is dat imperative of declarative?
2. Zet in de goede volgorde: `apply`, `init`, `plan`.
3. Welk command laat wijzigingen zien, maar verandert niets?
4. Is `azurerm_linux_web_app` een class of een object?
5. Wat bewaart de state file?
6. Wanneer draait onze pipeline `terraform apply`?

<!--
Tijd: 12:30 tot 14:00. Handen omhoog, of een Kahoot met dezelfde vragen.
Elke vraag toetst een leerdoel: 1 doel 2, 2 en 3 doel 4, 4 doel 3, 5 doel 5, 6 doel 6.
De laatste vraag op de volgende dia toetst doel 1.
-->

---

# Antwoorden

1. Declarative. Je zegt wat je wilt, niet hoe.
2. `init`, `plan`, `apply`.
3. `terraform plan`.
4. Een class. Het resource block `site` is het object.
5. Wat Terraform eerder heeft gemaakt. Het is het geheugen van Terraform.
6. Alleen na een merge naar `main`. Een pull request krijgt alleen een plan.

Nog een vraag: waarom gebruikt een team IaC? Antwoord in één zin.

<!--
Tijd: 14:00 tot 14:45.
Goed antwoord: elke keer hetzelfde resultaat, geschiedenis in Git, review, snel opnieuw
bouwen.
Vraag: Hebben we de doelen gehaald? Duim omhoog of omlaag.
-->

---

# Vragen?

Dia's: [jjgroenendijk.github.io/oose-presentation](https://jjgroenendijk.github.io/oose-presentation)
Code: [github.com/jjgroenendijk/oose-presentation](https://github.com/jjgroenendijk/oose-presentation)
Bronnen: [docs/sources.md](https://github.com/jjgroenendijk/oose-presentation/blob/main/docs/sources.md)
