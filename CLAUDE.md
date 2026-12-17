# Agent instructions

## Instructions / Persistence

Save every agent instruction the user gives to this file, `CLAUDE.md`. This includes this rule.
When the user states a new rule, preference, or convention, add it here in the matching section
before finishing the task, so it survives across sessions. Do not rely on memory or the
conversation alone.

## Project / Presentation

- Subject: Infrastructure as Code with Terraform. Reverse engineering and all other
  candidate subjects are dropped. Do not draft them.
- Audience: young OOSE students who study object-oriented programming. They already know
  Azure, AWS and Google Cloud, so do not explain the cloud. They are new to IaC: explain
  each IaC idea before you use it, and link ideas to OOP concepts where possible. Do not
  oversimplify. Keep the audience out of the slide frontmatter.
- Write the slide text in English and the speaker notes in Dutch. Use short sentences,
  common words and the active voice. In the Dutch notes, keep technical terms in English.
- Slide and note style: one sentence per line, no wrapping inside a sentence. Keep slide
  text terse, with imperative step lists. Start each note with `Tijd: X tot Y.` and a blank
  line, then short lines without a `Zeg:` prefix. Group points as `- Label:` with the
  sentences indented below it. Write imperatief and declaratief in Dutch in the notes.
- Show compared code side by side: put `<!-- _class: compare -->` on the slide (CSS grid in
  the global `<style>` at the top of `slides.md`; no raw HTML, so no `--html` flag). Layout:
  title, then intro text and code left and right, then an optional line below. Keep code
  lines short so Marp does not shrink the font.
- No quiz in the slides. Check the learning goals with questions on the last slide.
- Keep the slide frontmatter minimal: `marp`, `paginate`, `lang` and `title` only.
- Never use Java, or a Java tool, in the presentation or the demo.
- Repo layout: `docs/presentation/` holds the slides (`slides.md`) and their screenshots
  (`images/`); `pages.yml` publishes them as a GitHub Pages site. `present/` holds the demo
  script (`demo.sh`) and its runbook (`demo.md`). `infra/` holds all infrastructure code
  (Terraform), one file per part: `providers.tf`, `main.tf` (resource group), `web.tf`,
  `database.tf`, `outputs.tf`. No child modules. `infra/bootstrap/` is a separate Terraform
  config with local, gitignored state for what `infra/` needs first: state storage, the GitHub
  OIDC login, and the GitHub repo variables. `app/` holds the demo web app: a tree register
  with one directory per layer:
  `app/frontend/` (HTML, CSS, JS), `app/controller/` (Python Flask), `app/database/`
  (`schema.sql`, PostgreSQL). Keep its code easy, minimal and pleasant to read. Style it
  brutalist and minimal: no colors in CSS, stick to default HTML styling as much as possible,
  and write the CSS one property per line. CI lives in `.github/workflows/`.
- Write slides as Marp markdown with YAML frontmatter.
- The demo is scripted (`present/demo.sh`) and deploys to Azure with the `azurerm` provider.
  The presenter presses Enter before each step, and Enter is the only key the demo needs.
  Keep it cheap, simple, and visible in a browser.
- Use the latest Terraform (Homebrew `hashicorp/tap/terraform`) and the latest Azure CLI
  (Homebrew cask `azure-cli`). Locally, Terraform authenticates through `az login`.
- This repo is public on GitHub (`jjgroenendijk/oose-presentation`), including the course rubric
  docs. Never commit secrets, state files, or API keys.
- Stick to European Azure regions. `westeurope` refuses this subscription ("not accepting new
  customers") for storage and Static Web Apps.
- Keep every demo resource in one region: `polandcentral`. `swedencentral` has no PostgreSQL
  Burstable capacity ("CapacityNotAvailable"), and `northeurope`, `francecentral` and
  `germanywestcentral` give this subscription an App Service quota of 0. Move everything, never
  only the failing resource. The state storage from `infra/bootstrap/` stays in `swedencentral`.
- The site runs on Azure App Service (Linux, plan B1, Python, user's choice) with Azure Database
  for PostgreSQL (B1ms), on Azure's
  default address `app-oose-greendyk.azurewebsites.net`. No custom domain (user's choice).
- GitHub Actions: `ci.yml` checks format, validate and shellcheck on every push. `deploy.yml`
  plans on pull requests (posted as a PR comment), and applies and uploads `app/` on `main`.
  It logs in to Azure with OIDC, through an Entra app with Contributor on the whole
  subscription (user's choice). Do not add a GitHub `environment:` to the deploy job: it changes
  the OIDC subject. GitHub sends subjects with immutable IDs
  (`repo:<owner>@<owner-id>/<repo>@<repo-id>:...`); `infra/bootstrap/` builds them. State lives
  in the Azure storage account `stoosetfstategreendyk`.
- Do not list sources in the slides. Keep them in `docs/sources.md` and link it from the last
  slide.
- Avoid the signs of AI writing listed at
  https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing in the slides and speaker
  notes: no slogans, no "not X, but Y" lines, no "Header: text" bullet lists, no forced
  groups of three, no puffery, no exclamation marks.
- Target length is about 15 minutes. Put the timing and the speaker text in Marp presenter
  notes (HTML comments).

## Docs / Project Docs

Tasks are tracked as markdown files in `docs/backlog/` with the naming convention
`<index>_<task-slug>.md`:

- `docs/backlog/open/` - Open tasks awaiting work
- `docs/backlog/pending-review/` - Completed tasks awaiting review
- `docs/backlog/done/` - Completed and reviewed tasks

Move task files between directories as their status changes.

## Docs / Skills

Assume the agent is already capable. Add only project facts, team opinions, and traps.
For each paragraph, ask: does it justify its token cost?

- Give one default tool or approach, plus an escape hatch for the known exception.
  Do not list five equal options.
- Use one term per concept across the skill. Do not mix "field", "box", and "control".
- Do not write "before 2026-08, use X". Put the current method in the main text and
  move legacy methods into an "Old patterns" section.
- Use examples only where output format depends on them. Examples narrow exploration.
- Name MCP tools fully: `ServerName:tool_name`.
- List required packages. Do not assume they are installed.

## Git / Commits

Commit automatically after each logical change, without asking. Follow the rules below.

Each commit must contain one logical change only. Do not mix unrelated changes, refactors with
behavior changes, or formatting with functional changes. Each commit must be independently
checkable and in working state.

Use Conventional Commits format: `type(scope?): subject`

Allowed types: `feat, fix, docs, refactor, test, perf, build, ci, chore, style, revert`

Breaking changes: use `type(scope)!: subject` OR `BREAKING CHANGE: ...` footer with migration steps.

Subject: imperative mood ("add", "fix"), ~50 chars, no period.

Body: blank line after subject, explain what/why (not how), wrap ~72 chars. Body required for
non-trivial changes.

Required commit body sections for non-trivial commits:

- Context: What problem/need triggered this
- Change: High-level summary of what changed
- Rationale: Why this approach, trade-offs, alternatives rejected
- Impact/Risk: Behavior changes, migrations, compatibility, performance
- Tests: Exact command(s) run (e.g., `Tests: cd src && uv run pytest tests/`)

## Standards / Datetime

Write every date and time in ISO 8601. Order the fields from largest to smallest, pad each one
to its full width, and separate date from time with a literal T. A date alone is four-digit
year, two-digit month, two-digit day, hyphen separated.

Never write a locale-specific format. Day-first and month-first orderings are ambiguous across
readers and sort wrong as text. ISO 8601 sorts lexicographically into chronological order, which
is what log files, filenames, and generated indexes depend on.

Keep the ISO 8601 shape in filenames, but replace each colon with a hyphen. Windows forbids the
colon in a path segment, and it carries meaning to several shells and tools on other systems.
Change nothing else. Keep the field order, the zero padding, the T separator, and the offset
marker, so the name still sorts chronologically and still parses back to the original instant.

Record every log entry and stored timestamp in UTC. Mark the offset explicitly so no reader has
to guess: a trailing Z for UTC, or an explicit numeric offset when a local time is unavoidable.

Convert to local time at the point of display only, never in storage. Machines in different
regions, and one machine across a daylight saving transition, produce timestamps that cannot be
ordered or correlated once local time reaches the log.

## Standards / Identifiers

Identify every language with a BCP 47 tag. Write the language subtag in lowercase, the region
subtag in uppercase, and join them with a hyphen. Add a region subtag whenever the regional
variant matters, and leave it off when it does not.

Never substitute a language name, a locale identifier with an underscore, or a bare country
code. Browsers, operating systems, and content platforms all negotiate on BCP 47, so any other
form has to be translated before it is usable.

Abbreviate every country with its ISO 3166-1 alpha-2 code. Two letters, uppercase, exactly as
the standard lists it.

Do not mix in alpha-3 codes, numeric codes, top-level domain suffixes, or an abbreviation of the
country name. One list, one form, so codes compare and sort predictably wherever they appear.

Write every GUID in the RFC 4122 canonical textual form: thirty-two hexadecimal digits in five
hyphen-separated groups. Use lowercase hex throughout and no surrounding braces or parentheses.

Normalise on the way in. Tools that emit braced or uppercase forms produce values that fail a
naive string comparison against the same identifier written canonically, so strip the braces and
lowercase the digits before storing, logging, or comparing.

Abbreviate every place with its UN/LOCODE. The code is the ISO 3166-1 alpha-2 country code
followed by a three-character location code, so it stays unambiguous across countries that
share a city name.

Never invent a site or office abbreviation. Locally coined codes collide, drift between teams,
and cannot be resolved by anyone outside the team that coined them. Look the code up and use it
verbatim in device names, group names, paths, and documentation.

## Standards / Versioning

Version every packaged application and module with Semantic Versioning 2.0.0. Three numeric
parts, dot separated. Raise the major part for an incompatible change, the minor part for
backwards-compatible functionality, and the patch part for a backwards-compatible fix.

Reset the lower parts to zero whenever a higher one increases, and never reuse or edit a version
that has shipped. Consumers pin and resolve against these numbers, so a version that moves
silently breaks every build that trusted it.

## Writing

Maximize information density, while making text effortless to read.

Never use ASCII decoration. No banners, boxes, frames, separator bars, or ASCII art in code,
comments, output, or docs. Box-drawing in a directory tree is structure, not decoration.

Never use bold formatting in markdown text, unless the info is absolutely critical.

Never use emojis anywhere. This covers prose, headings, code, log output, file trees, and commit
messages.

Keep markdown and text headings unnumbered.
