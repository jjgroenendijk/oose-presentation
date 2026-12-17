# Kennisdeling: assignment and grading criteria

Summary of how the *Kennisdeling voor/door collega's* assignment (`B_Kennisdeling`) is graded. Compiled from the
course materials in `../oose/`.

## The assignment

| Item          | Value                                                                                         |
| ------------- | --------------------------------------------------------------------------------------------- |
| Code          | `B_Kennisdeling` ("Student Co-created material")                                              |
| EVL           | EVL 4 Craftmanship (2.5 EC)                                                                   |
| Weight        | 30% of the EVL 4 grade (Clean Code portfolio 40%, Learning Journal 30%)                       |
| Minimum grade | 4 (the EVL as a whole needs at least 5.5)                                                     |
| Learning outcome | *Leven Lang Leren*: independently acquire new knowledge within the module theme and share it with peers |
| Group size    | Alone or in a group of at most 3                                                              |
| Examiner      | John Gorter (responsible for EVL 4 / Kennisdeling); sessions run by John and Marco            |

### Assignment description (original, Dutch)

> Bestudeer zelfstandig een onderwerp dat relevant is voor studenten van het semester OOSE (bijvoorbeeld een nieuw
> framework, nieuwe functionaliteit in een cloudplatform of een tool voor continuous integration) en deel je vers
> opgedane kennis met vak- of klasgenoten.

In short: study a topic relevant to OOSE students on your own (e.g. a new framework, a new cloud feature, a CI tool)
and share that fresh knowledge with classmates.

The module description adds: *"deelt deze nieuwe kennis met vakgenoten in een community. Je toont deze vaardigheid aan
met een geschikte communicatievorm zoals een presentatie, pecha kucha, video tutorial of workshop en door een actieve
bijdrage te leveren in forumdiscussies."*

### Formats and time guidelines

| Format                              | Duration guideline |
| ----------------------------------- | ------------------ |
| Presentation without live demo      | 15 minutes         |
| Live demo                           | 10 minutes         |
| Video tutorial                      | 5 minutes          |
| Other (workshop, pecha kucha, ...)  | Ask the lecturer first |

### Our constraints

- Format: presentation, about 15 minutes, with a short live demo.
- Subject: related to software engineering.
- Chosen subject (2026-12-17): Infrastructure as Code with Terraform. Slides in
  `docs/presentation/` (published on GitHub Pages), demo in `present/`, infrastructure in `infra/`, demo web app in `app/`.
- Subjects already taken by others (avoid these and close overlaps):
  - Realtime technologies
  - Hexagonal Architecture
  - Thymeleaf
  - Password hashing
  - Performance optimalisatie
  - Godot: signal driven architecture
  - ArgoCD

## Rubric

Source: `Toetsing/Toets- Kennisdeling voor-door collega's/beoordelingscriteria kennisdeling.md`.

| Dimension          | Criterion name          | Weight | Minimum |
| ------------------ | ----------------------- | ------ | ------- |
| `B_Kennisdeling-1` | onderdelen kennisdeling | 100    | 4       |

### Score levels

| Grade | Requirement (Dutch original)                | Meaning                                          |
| ----- | ------------------------------------------- | ------------------------------------------------ |
| 10    | aan alle criteria voldaan                   | All criteria met                                 |
| 8     | 4 criteria plus inhoud correct              | 4 criteria met, and content is correct           |
| 6     | 3 criteria plus inhoud correct              | 3 criteria met, and content is correct           |
| 4     | 2 criteria plus inhoud correct              | 2 criteria met, and content is correct           |
| 1     | inhoud niet correct of alleen 1 criterium   | Content incorrect, or only 1 criterion met       |

**Content correctness is a hard gate**: if the content is not correct, the grade is 1 regardless of anything else.

### The criteria

| #   | Dutch original                                   | What it means for our presentation                                                       |
| --- | ------------------------------------------------ | ---------------------------------------------------------------------------------------- |
| 1   | inhoud correct                                   | Everything we say/show is technically accurate. Gatekeeper for any grade above 1.        |
| 2   | meerdere en verschillende bronnen gebruikt       | Multiple *and different kinds* of sources (official docs, books, articles, talks, ...). Show a source list. |
| 3   | inhoud en vorm passend bij doelgroep             | Content and form fit the audience: OOSE (part-time) software students.                   |
| 4   | duidelijke opbouw/structuur                      | Clear structure: intro / agenda, body, wrap-up.                                          |
| 5   | leerdoelen geformuleerd en meegenomen in opzet   | Explicit learning objectives, stated up front, and the session is built around them.     |
| 6   | check of leerdoelen zijn behaald                 | At the end, check whether the audience reached the learning objectives (quiz, questions, exercise). |
| 7   | actieve bijdrage in kennisdelingssessies         | Actively contribute in *other students'* sessions: useful questions and remarks.         |

### Bonus for criterion 7

> actieve bijdrage in kennisdelings sessies (als hieraan voldaan, dan laagste cijfer (maar niet cijfer 1!) uit EVL
> Craftsmanship +2) — actief = zinvolle bijdragen in een sessie (vragen, opmerkingen)

If you actively participate in other sessions, your lowest grade within EVL Craftmanship is raised by 2 (does not
apply if that lowest grade is a 1).

### Ambiguities in the rubric

- The rubric lists 7 criteria but only defines levels for "all", 4, 3 and 2 (+ correct content). What 5 or 6 criteria
  yields is not specified (presumably 8 or a value between 8 and 10).
- It is not explicit whether "4 criteria plus inhoud correct" counts *inhoud correct* among the 4. Safest reading:
  aim for all 7.

## Planning

The sessions take place in the second (Thursday) lesson of block 2. Sources disagree slightly on which weeks:

- Kick-off presentation: weeks 2-5, 2-6, 2-7 and 2-8 list "Kennisdeling".
- 2025-2026 lesson planning: lesweek 14, 15 and 17 (Thursdays), with lesweek 17 being the
  *"laatste mogelijkheid voor kennisdeling"*.
- The assignment is introduced in week 1-3 (clean code lesson).

Slots are limited, so claim one early. Check the current toetsrooster / Brightspace for the actual dates.

## Checklist for our presentation

- [ ] Topic chosen that is relevant for OOSE students
- [ ] Content fact-checked (criterion 1, the gate)
- [ ] Source list with several different kinds of sources in `docs/sources.md`, linked from the last slide (criterion 2)
- [ ] Content and examples pitched at OOSE students (criterion 3)
- [ ] Agenda slide and clear intro / body / conclusion (criterion 4)
- [ ] Learning objectives slide at the start; every section maps to an objective (criterion 5)
- [ ] Closing check of the objectives, e.g. short quiz or questions (criterion 6)
- [ ] Rehearsed and within time (15 min presentation / 10 min live demo / 5 min video)
- [ ] Attend other sessions and ask questions / make remarks (criterion 7 + bonus)

## Sources in `../oose/`

- `craftmanship-2026-p1a-md/Toetsing/Toets- Kennisdeling voor-door collega's/Modulebeschrijving.md` (assignment)
- `craftmanship-2026-p1a-md/Toetsing/Toets- Kennisdeling voor-door collega's/beoordelingscriteria kennisdeling.md` (rubric)
- `craftmanship-2026-p1a-md/Cursusinformatie/Modulebeschrijving/Modulebeschrijving.md` (EVL 4 weights, learning outcome)
- `craftmanship-2026-p1a-md/Onderwijsweek 14..17/Les 2-*/Modulebeschrijving.md` (session lessons)
- `craftmanship-2026-p1a-md/Onderwijsweek 0 of 1- Aftrap/Aftrappresentatie/` (kick-off and lesson planning)
- `assessments/05-product-kennisdeling/README.md` (existing summary)
