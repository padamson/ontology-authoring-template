# wine

> **This repo is the worked showcase for the ontology-authoring-template.**
> It builds a small wine ontology from scratch to demonstrate the method.
> A consumer who wants their own ontology runs the **erect-scaffold** skill,
> which discards this showcase and restores the blank template baseline
> (then **setup-ontology** renames it). See README "Start your own".

A [LinkML](https://linkml.io) ontology grounded in BFO 2020 (ISO/IEC
21838-2:2020) and the Common Core Ontologies (CCO), authored following
*Ontology Development 101* (Noy & McGuinness, 2001 — "N&M") adapted to
LinkML. It models wines, the grapes and regions behind them, and the
pairing and vintage-quality judgments made about them.

The repo is two things at once:

- **`schema/wine.yaml`** — the schema artifact itself.
- **`book/editions/`** — *Building wine*, an mdbook that is the public log of
  building the schema from scratch, following N&M adapted to LinkML.
  Each N&M step gets a chapter; the schema grows incrementally with
  **frozen listings** embedded at each stage.

## Chapter ↔ N&M step

Chapters map to the seven N&M steps and live in an edition's book
directory at `src/chNN-<kebab-title>.md` (the first edition is
`book/editions/1/`), listed in that edition's `src/SUMMARY.md`:

1. Determine domain and scope · 2. Reuse existing ontologies ·
3. Enumerate important terms · 4. Define classes and hierarchy ·
5. Define slots · 6. Facets (`slot_usage`) · 7. Instances + validate

(The Introduction is the unnumbered prefix chapter `introduction.md`;
the seven steps are `ch01`–`ch07`, so the rendered Chapter N is N&M
Step N.) Match the existing voice: design discussion aimed at a reader
comfortable with LinkML and ontology basics, N&M quotes in
`admonish quote` blocks,
external claims backed by citations.

## Authoring with mdbook-listings

This repo consumes the **mdbook-listings** skill as a managed install
(see "Agent skills" below). It documents the full mechanics —
`freeze`/`list`, the `{{#include}}` / `{{#callout}}` / `{{#diff}}`
directives, inline `# CALLOUT:` markers vs. sidecar TOML, the caption
rules, and the tag/SHA-256 identity model. **Consult that skill
(`references/cli.md`, `references/directives.md`,
`references/captions.md`) for how the tool works** — this section records
only what's specific to *this* repo.

The book embeds **frozen snapshots** of `schema/wine.yaml` so a
later edit can't silently change what a chapter renders. Repo
conventions on top of the tool:

- **Freeze from the authoring edition's book directory** ("Book
  editions"), source `../../../schema/wine.yaml`, tag
  `wine-yaml-v<N>`. Each chapter that advances the schema bumps
  the tag so earlier chapters keep pointing at the snapshot they
  froze:
  `cd "$(mdbook-panschema editions --authoring)" && mdbook-listings freeze ../../../schema/wine.yaml --tag wine-yaml-v2 --force --update-refs`
  (check any line range `freeze` flags with `check the range`).
- **Captions never name the artifact.** `show-listing-provenance = true`
  in `book.toml` renders the source path and frozen tag under every
  caption, so a caption that repeats `schema/wine.yaml` or its tag says it twice. A
  caption states what the reader is looking at *and why it is here*, or
  it is omitted — the provenance line already covers what the listing is.
  The full rule set is `references/captions.md` in the mdbook-listings
  skill. Keep the local binary at or past 0.2.1 (and current with `main`,
  which CI runs): 0.2.0 ignores the key silently, so a stale local binary
  previews without the line CI renders with.
- **Callouts on files we author here** (e.g. `schema/wine.yaml`)
  go *inline* as `# CALLOUT:` markers — never sidecar TOML, which is
  reserved for generated/third-party/no-comment-syntax listings.
- **Line-width budget:** `max-line-width = 72` in `book.toml` caps
  listing lines as they render (`# CALLOUT:` lines are stripped, so
  they don't count). `freeze` refuses a source with a longer line, so
  fold a long `description:` with a `>-` block scalar before freezing.
  Content the book cannot reflow (a third-party file, a listing frozen
  before the budget) takes `allow-long-lines = true` on its
  `listings.toml` record. `book.toml` says why 72.
- **Integrity check:** two gates run. `mdbook-listings verify
  --book-root`, run on every edition, fails on a frozen snapshot whose bytes no longer
  match `listings.toml` (edited but not re-frozen), a broken
  `{{#include}}` / `{{#callout}}`, or a line over the budget; it is
  wired into both the `.pre-commit-config.yaml` hook and the `docs.yml`
  CI (before the build). `mdbook build` additionally fails on a missing
  `{{#callout}}` label or an include of an unfrozen listing. Both fail
  on a `listings/` include mdbook would expand that the preprocessor
  skips (one inside an HTML comment, say). An `{{#include}}` of any
  other path is mdbook's own, and a missing one logs an `ERROR` and
  still exits 0, so a book that includes non-listing files should read
  the build log for it.

### Dev loop (`scripts/dev.sh`) and the freeze foot-gun

`scripts/dev.sh` watches `schema/`, `panschema-publish.toml`, and each
edition's `src/` and `*.toml`, and rebuilds the combined `site/` on
change (via `scripts/rebuild.sh`, which builds every edition from the
working tree with `mdbook-panschema editions --edge-from-worktree`).
But **editing `schema/wine.yaml` does not re-freeze the listing**
— a frozen listing is a point-in-time snapshot by design. The watcher
will rebuild from the *old* frozen bytes, so callout/listing changes
won't appear until you re-freeze. The loop:

1. Edit `schema/wine.yaml` (markers and all).
2. `cd "$(mdbook-panschema editions --authoring)" && mdbook-listings freeze ../../../schema/wine.yaml --tag <tag> --force --update-refs`
   (writing the edition's `src/listings/<tag>.yaml` — itself watched — triggers the rebuild; inspect any range flagged `check the range`).
3. Hard-refresh the browser (Cmd+Shift+R) to bust cached CSS/JS/HTML.

If callouts seem missing, suspect a **stale `site/`** first: confirm
the freshly built `site/book/<id>/<chapter>.html` has `callout-badge`
elements before debugging anything deeper.

For anything not covered above, defer to the installed mdbook-listings
skill, then `mdbook-listings <cmd> --help`.

## Building

```
scripts/dev.sh                                             # the whole site, as published
cd "$(mdbook-panschema editions --authoring)" && mdbook serve  # one edition, live reload
```

Preprocessors must be on `PATH`: `mdbook-listings`, and the
`mdbook-admonish` fork (`feat/mdbook-0.5-compat`); `mdbook-panschema`
(from the panschema workspace) must be there too — it generates the
gitignored book→schema toolbar-link assets that `book.toml` references
(`scripts/install-assets.sh` runs all three installers in every edition;
a bare `mdbook serve` needs them, and the editions build makes its own).

The cqa contract is a pinned dependency: `panschema.toml` names it by
`source = "github:padamson/cqa-schema"` plus `version`, and
`panschema.lock` (committed) records the checksum that pin resolved to.
Run `panschema fetch` once after cloning to populate the local cache
(`~/Library/Caches/dev.padamson.panschema` on macOS, `~/.cache/panschema` on Linux);
manifest-wide `panschema verify`, `generate`, and the pre-commit hook
then run offline. CI runs `panschema fetch --check` instead, which
fails on lockfile drift. Moving to a newer cqa release is one edit to
`version` and a re-run of `panschema fetch`. `mdbook build` does not
need the dependency.

CI also grades cqa-grader's naive baseline against the benchmark, over the
Turtle `panschema generate` just wrote, in one command:

```
cqa-grader grade --baseline --allow unanswered \
  --benchmark site/artifacts/wine-benchmark.ttl --graph site/artifacts/wine.ttl
```

The graph states the dataset and version it holds (`[schema] version` in
`panschema-publish.toml`, the field panschema's own pin check reads), and
grading refuses one that is not the benchmark's target, so the two gates
agree on which release the graph is. The workflow derives both paths from
the schema path, so a renamed copy runs the same step. The grader is
installed from its main SHA, as panschema is, since it has no crates.io
release yet, and both the install and the grade are skipped until
`[check.cqa]` is on in `panschema.toml`.
The baseline passes wine with `cq-03` and `cq-08` unanswered: it never
asserts absence and returns no sequence for an ordered question, and
`--allow unanswered` lets those through while every other question must
pass. Every record wine's answers need sits within the
baseline's default one hop of a record the question names, and the grade
passes no `--hops`. If an answer ever sits further out, do not add
`--hops` to get green, since that sets grading policy the benchmark never
states; remove the cqa-grader steps from `.github/workflows/docs.yml`
instead. To run the gate locally, put `cqa-grader` on `PATH`
(`cargo install --git https://github.com/padamson/cqa-grader --locked cqa-grader`).

The published
docs site (schema HTML + the book) is built and deployed by
`.github/workflows/docs.yml` via the panschema toolchain on push to
`main`. A tag push builds nothing on its own: every push to `main`
publishes every `v<semver>` tag and the editions that cover them, so push
a release tag together with its version bump ("Book editions").

`docs.yml` also runs on a pull request into `main`, running the same steps
as a push without deploying. Checks that read the checkout see the PR's
changes, and so does the editions build, which builds `main`'s edition
from the checkout; `panschema publish` reads `main`, so it tests the PR's
tools against `main`'s content. That run is what tests a Dependabot PR. `.github/dependabot.yml` proposes action bumps once a week,
grouped into one PR, which you merge by hand once it is green. That PR
also moves mdbook and wasm-pack: `docs.yml` installs both through
`taiki-e/install-action` (`tool: mdbook@0.5,wasm-pack`, holding mdbook on
the 0.5 line for the `mdbook-admonish` fork's `feat/mdbook-0.5-compat`),
so the action's pinned SHA is their pin. Because Dependabot can truncate
long grouped release-note bodies (and `mdbook-listings verify` checks
frozen sources, not rendered HTML), check the action's manifest diff
before merging:

```bash
gh api repos/taiki-e/install-action/compare/<old-sha>...<new-sha> \
  --jq '[.files[] | select(.filename == "manifests/mdbook.json" or .filename == "manifests/wasm-pack.json") | .filename]'
```

A new release can change the rendered book, so before merging a PR that
moves either manifest, install it locally, rebuild, and compare with the
published site; after merging, move the README's matching `--version`. To
hold a tool to an exact version, write `mdbook@0.5.4` in that step's
`tool:` list with a comment saying why. mdbook-listings is not in the
action's manifest; this repo installs it from its `main` SHA in `docs.yml`
(the active-iteration dogfood slot for the tool), while pinned schema
books keep an exact `env:` pin and a `cargo install --locked` line.

Math is **opt-in** and not shipped in the stock template: to write `$…$`
in chapters, enable `mdbook-katex` (pin `0.10.0`, ordered
`after = ["admonish"]`) per the README "Math (optional)" section. Once
enabled it becomes a required preprocessor, so also add it to CI.

## Agent skills

Agent skills are pinned dependencies, the same as the cqa contract.
`skills-lock.json` (committed) records each source and a content hash;
`npx skills add` fetches the content. Run the installs once after cloning:

```bash
npx skills add padamson/mdbook-listings -s mdbook-listings -a claude-code -y
npx skills add padamson/panschema -s panschema-usage -a claude-code -y
```

This repo is also a skill *producer*: `ontology-authoring-advance-step`
lives in `skills/` and is reached through a tracked symlink in
`.claude/skills/`, so it is never installed here. Nor are `erect-scaffold`
and `setup-ontology`, which are bootstrap-only and marked
`metadata.internal: true` so the CLI does not offer them.

**Run installs and refreshes from a plain terminal, never from inside a
Claude Code session.** The sandbox denies writes under `.claude/skills/`;
the CLI exits 2 on `EPERM: mkdir .claude/skills` having installed nothing
— no content, no lock entry. Older versions failed *silently* and still
printed `✓ Updated N skill(s)`, so treat the success message as no
evidence either way.

Refresh with `npx skills update -p`. Bare `npx skills update` prompts and
defaults to **Global** scope — choose **Project**. Verify by listing
`.claude/skills/` and reading `metadata.version` out of an installed
`SKILL.md`; that field is the only version an installed copy carries.

With `-a claude-code` the CLI writes a real directory per skill under
`.claude/skills/<name>/` and no `.agents/` hub, so the check is that the
*entry* exists, not that a symlink resolves. `.gitignore` names the fetched
skills one at a time rather than ignoring the directory, because most of
`.claude/skills/` here is tracked on purpose.

The Claude Code plugin channel is **not** used for ecosystem skills, and
this repo carries no `enabledPlugins` for them. Two channels on the same
`main` went stale in opposite directions; `.claude/skills/README.md` records
why.

## Conventions

- **Trunk-based on `main`.** Commit directly to `main`; don't propose
  feature branches as a workflow.
- **Schema edits are chapter-scoped.** When a chapter advances the
  schema, freeze a new listing tag in the same change so the prose and
  the snapshot stay consistent.
- **Demand-driven dogfood.** The schema grows because the worked
  example (Appendix A) needs it, not speculatively. The worked example
  should drive the build from Step 1 — if a class or slot only earns
  its keep once instances are built (Step 7), that is a smell.
- **External grounding is by URI, not import.** BFO/CCO/etc. are
  referenced via `subclass_of` + prefixes, *not* LinkML `imports:`
  (which is for other LinkML schemas — only `linkml:types` is
  imported). (`class_uri` asserts identity, which ch04 rejects as too
  strong; a slot that needs external grounding uses `slot_uri`, as
  `name` does with `rdfs:label`.)
- **Declare `default_range` once; never repeat it per slot.** A slot
  whose range is the default omits `range:` entirely, so a `range:`
  line always means the slot differs (an enum, a class, a `uri`, a
  number).
- **Schema descriptions state domain and purpose, nothing else.**
  `description:` fields ship with the artifact (generated docs, RDF,
  downstream graphs), so they carry only what a consumer of the *artifact*
  needs: what the ontology is about and what it is for. They never
  reference the book's structure (no chapter/step numbers, no "N&M", no
  CQ numbers, no "a later chapter will…") — and, just as important, they
  never carry the *method* story: no "built following Ontology
  Development 101", no "grounded in BFO/CCO", no "adapted to LinkML". The
  grounding is self-documenting in the schema structure (prefixes,
  `subclass_of`); the methodology belongs to the book.
  Book-facing and method-facing context goes in `#` comments or
  `# CALLOUT:` markers (which stay out of the artifact's data), not in
  permanent metadata.
- **Deferrals are tracked in the target chapter's scaffold.** When
  prose defers work to a later chapter or N&M step ("deferred to
  Chapter 6", "Step 5 work", "Chapter 7 will revisit"), add a
  matching `[ ]` TODO line in that chapter's `.md` scaffold,
  inside the HTML-comment `CARRIED-IN DEFERRALS` block (every step
  stub ships with one), citing the source chapter/section. Write
  the prose deferral and the scaffold TODO *together* so nothing
  promised is dropped. The HTML comments never render.
  (Within-chapter "next increment" work — not yet deferred to a
  *later* chapter — stays in the buildout plan, not these blocks.)
- **Strip a chapter's scaffold once finalized.** When a chapter is
  authored, delete its whole HTML-comment scaffold block
  (`CHARTER`/`SECTION OUTLINE`/`AUTHORING CHECKLIST`, and its own
  now-discharged `CARRIED-IN DEFERRALS`). Only *unwritten* chapters keep
  scaffolds — their `CARRIED-IN DEFERRALS` blocks still hold live TODOs
  that earlier chapters wrote forward. A finished chapter's own forward
  deferrals live in the *later* chapters' scaffolds, not its own, so
  deleting its scaffold loses nothing. The same goes for the
  instructional comments above `description:` and `license:` in the
  schema: each says to delete it once its field is filled, and a frozen
  listing that still carries one shows the reader meta-commentary
  instead of the schema.

## Book editions

The book is published in editions, declared in `panschema-publish.toml`
under `[editions]`. Each edition is a book directory on `main`,
`book/editions/<id>/` (the id is the directory name, which the dev
scripts rely on), covering the releases from its `from` up to the next
edition's `from`; the newest edition also covers `main`. Every edition
is published at `book/<id>/`, and the current one (the edition holding
the newest release) is copied to the site root.
Wine has one edition, `book/editions/1/`, from `v0.1.0`, and it is the
authoring edition.

- **Within an edition, the book is a log.** Narrate reversals and dead
  ends as they happened, and do not retro-edit earlier chapters to hide a
  path that was later abandoned. Work that comes from using the ontology
  rather than from an N&M step goes in the refinements chapter after the
  seven steps (`ch08-refinements.md` here), one section per refinement,
  in release order. Wine's `v0.2.0` and `v0.2.1` both landed this way: the
  model grew and tightened, and no decision ch01–ch07 derive was
  reversed.
- **A release starts a new edition when the log would mislead.** If the
  release reverses a decision earlier chapters build on, a reader who
  follows the book from Chapter 1 ends up with a model the schema no
  longer has, and a refinement section at the back does not fix that. The
  new edition is a new directory and a new `[[editions.edition]]` whose
  `from` is that release. It derives the new model from Chapter 1, opens
  with a short preface saying what changed from the previous edition (the
  way a textbook's second edition does), and is a log from then on. The
  default is not to start one, a patch release never does, and an edition
  can only start at a release. Each edition has its own `listings.toml`,
  so its listing tags never collide with another edition's.
- **A new edition's listings are rewound, then frozen forward once.** An
  edition starts as a copy of the last one, frozen listings included, but
  its schema is already ahead of every stage those listings snapshot.
  Re-freezing a stage means rebuilding what `schema/wine.yaml` looked
  like at that chapter, and every later listing carries the same edit, so
  re-freezing per change repeats that work for each listing after it.
  Instead, pick the rewind point: the earliest listing the new model
  changes. Delete it and every listing after it from the edition's
  `listings.toml` and `src/listings/`. In the chapters, replace each
  `{{#include}}` or `{{#diff}}` that named one with an HTML comment
  starting `LISTING <tag>:` that records its parameters, and each inline
  `{{#callout X}}` with `<!-- callout X -->` where it stood (never a
  directive inside a comment, since the preprocessors may still expand
  it). Record the rewind and a forward-freeze TODO in the preface's
  `CARRIED-IN DEFERRALS`. Changes then touch the schema and prose only.
  The forward freeze, chapter by chapter from the rewind point, comes once
  the edition's model is final and before its release: for each stage,
  rewrite `schema/wine.yaml` to that stage in the working tree, freeze
  it from there, and restore it. The rewind point can move earlier at any
  time; that only deletes more listings copied from the last edition,
  because nothing after the rewind point is frozen until the end.
- **New chapters and listings go into the authoring edition**: the one
  marked `authoring = true`, else the last. `mdbook-panschema editions
  --authoring` prints its book directory, and the freeze commands above
  use it.
- **A release is a tag.** `panschema-publish.toml` lists no `versions` or
  `current`: every `v<semver>` tag is a version, and the newest release is
  current. A release is the version bump on `main` plus its tag, pushed
  together (`git push --atomic origin main v<x.y.z>`), and the branch push
  publishes both.
- **An older edition is fixed on `main`.** A commit to its directory
  republishes it for every release in its span. A schema patch to an
  older line (`v0.1.2` while `main` carries a later minor) is a commit on
  that line's newest tag, tagged and pushed on its own; a fix that also
  applies to `main` lands there separately. A tag runs the workflow in its
  own commit, which on an older line predates the current one, so publish
  it by running the docs workflow on `main`: `gh workflow run docs.yml
  --ref main`. There is no long-lived release branch.

## Lessons

These are lessons-learned baked into the template; each step-chapter
stub carries the matching one as a LESSON line in its authoring
checklist.

- **Worked example as demand-driver from Step 1.** Pick the worked
  example early and let it pull every class and slot into existence; if
  something only earns its keep at Step 7, that is a smell.
- **Verify the upper-ontology CATEGORY, not just the IRI.** A resolving
  BFO/CCO IRI is not enough — confirm the category fit (e.g. don't
  ground a Quality as an Information Content Entity).
- **Graph viz as island detector.** Build the panschema class graph and
  treat island (disconnected) nodes as bugs to explain or remove.
- **A concern that fights the layer wants a companion ontology.** If a
  concept keeps resisting the foundational grounding, that is a signal
  it belongs in a separate companion ontology, not bolted on here.
- **The book is a chronological log within an edition.** Narrate
  reversals and dead-ends as they happened; do not retro-edit earlier
  chapters to hide a path that was later abandoned. Only a new
  edition, started at a release, rewrites them ("Book editions").
- **Speculative forward-references stay in private notes.** Keep
  future-repo names, roadmap, and speculative plans out of the public
  book and commits.

## Manual checks

Checks a sandboxed session cannot run or verify on its own.

### From a plain terminal

- **Contract lockfile:** `panschema fetch --check` (blocked by network in
  the sandbox). Passes when it exits 0 with no lockfile drift.
- **Managed agent skills:** `npx skills add ...` after cloning, or
  `npx skills update -p` to refresh (blocked by writes under
  `.claude/skills/`). Passes when `.claude/skills/<name>/SKILL.md` exists
  and its `metadata.version` matches the expected release.
- **Pre-commit hooks:** `prek install` (writes `.git/hooks/`). Passes when
  a test commit invokes the local hooks in `.pre-commit-config.yaml`.
- **Combined site preview:** `./scripts/dev.sh` (binds a local HTTP port).
  Passes when the script prints the resolved binary paths and versions and
  serves the site at `http://localhost:8000/`.

### Not from a session at all

- **GitHub Pages source:** on a public repo, Settings → Pages → Source must
  be set to "GitHub Actions", or `docs.yml`'s `deploy` job fails with
  `HttpError: Not Found`. (A private repo skips `deploy`.)

### By eye

- **Rendered book chapters:** open `http://localhost:8000/` from
  `./scripts/dev.sh` after editing prose or freezing a listing. Check each
  changed chapter for `{{#include}}` and `{{#diff}}` listings with
  provenance lines under their captions, `{{#callout}}` badges, `admonish`
  blocks, line wrapping, and the book↔schema toolbar link.
- **Schema and instance graphs:** on schema-changing chapters (Step 4+),
  inspect the rendered `panschema` class graph (and the instance graph at
  Step 7) for island nodes and label readability.
- **User-facing prose:** read any README, skill instruction, or setup
  command a consumer will copy and run before committing.
