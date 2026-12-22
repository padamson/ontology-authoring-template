# myschema

A [LinkML](https://linkml.io) ontology grounded in BFO 2020 (ISO/IEC
21838-2:2020) and the Common Core Ontologies (CCO), authored via Noy &
McGuinness's *Ontology Development 101* (N&M) method, with the build
documented chapter by chapter as an mdbook.

> **`myschema` is a placeholder.** Rename it to your schema's name: the
> **`setup-ontology`** skill (say *"set up the template"*) does the rename,
> sets your `https://w3id.org/<name>/` namespace, and fills in the domain
> purpose. Both skills below live in `.claude/skills/`.

## Authoring the ontology

Work one N&M step at a time with the
**`ontology-authoring-advance-step`** skill (*"do Step 1"*), a managed
install pinned in `skills-lock.json` alongside `mdbook-listings` and
`panschema-usage` (see `AGENTS.md` "Agent skills"): write
`introduction.md`, then `ch01`…`ch07` (in `book/editions/1/src/`),
so the rendered Chapter N is N&M Step N. Each step advances
`schema/myschema.yaml` only as its worked example demands and freezes a
listing snapshot the chapter embeds. Grounding is by URI — reference reuse
vocabularies as prefixes, never LinkML `imports:`. When a later release
needs a new book edition (`AGENTS.md` "Book editions"), the same skill
carries it from start to release: say "start a new edition".

## Building the book

```
scripts/dev.sh                                                 # the whole site, as published
cd "$(mdbook-panschema editions --authoring)" && mdbook serve  # one edition, live reload
```

Preprocessors must be on `PATH`: `mdbook-listings`, the `mdbook-admonish`
fork, and `mdbook-panschema` — `scripts/install-assets.sh` installs all
three. Also once after cloning: `panschema fetch`, which downloads the
cqa contract (the schema the competency-question benchmark conforms to)
at the release `panschema.lock` pins, after which `panschema verify` /
`generate` and the pre-commit hook run offline. CI
(`.github/workflows/docs.yml`) checks the lockfile, verifies the
instance data, generates the machine-readable formats (via
`panschema.toml`), grades cqa-grader's baseline against the benchmark
once `[check.cqa]` is on (Step 7), builds every book edition, and deploys the
combined site to Pages. A pull request runs the same steps without deploying (checks reading the
checkout see the PR's changes, the book included; `panschema publish` reads `main`), which is
how a Dependabot PR (`.github/dependabot.yml`, weekly action bumps) is
tested before you merge it.

## Layout

```
schema/
  myschema.yaml           # source of truth (LinkML)
data/
  myschema-benchmark.yaml # the competency questions as cqa benchmark records (Step 1)
book/editions/1/          # mdbook documenting the N&M build, first edition
scripts/                  # dev loop, rebuild, schema-path, and baseline-grade helpers
panschema.toml            # panschema manifest: generate (ttl/shacl/...) + check gates
panschema.lock            # the cqa contract's resolved checksum (written by panschema fetch)
panschema-publish.toml    # panschema's release + publish manifest
.github/dependabot.yml
.github/workflows/docs.yml
```

The schema path is read from `panschema-publish.toml` (`[files].main`), so
CI, the pre-commit hooks, and the scripts follow the rename automatically —
nothing hardcodes the schema filename.
