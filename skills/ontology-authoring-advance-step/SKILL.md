---
name: ontology-authoring-advance-step
description: Advance a LinkML ontology book one Noy & McGuinness step, in a repo built from the ontology-authoring-template (a `schema/` + `book/` pair, the book in editions or not, with frozen mdbook-listings snapshots). Advances the schema only as the worked example demands, adds inline callouts, re-freezes a new listing tag (avoiding the stale-frozen-bytes foot-gun), writes the chapter prose in the N&M voice, reconciles carried-in deferrals, and verifies the build. Also carries a new book edition through rewind, audit, forward freeze, and release. Use when the user says "write the next chapter", "do Step N", "advance the schema", "work on ch0N", or wants to move the book forward one N&M step; and when they say "start a new edition", "rewind the listings", "freeze the edition forward", or "release the edition".
license: Apache-2.0
metadata:
  version: "0.2.0"
---

# Advance one N&M step-chapter

The connective workflow for moving the book forward one *Ontology
Development 101* step. It orchestrates the schema edit, the re-freeze,
and the prose so they stay consistent — the thing neither AGENTS.md (the
standing conventions) nor the mdbook-listings skill (the tool mechanics)
owns by itself.

Read **AGENTS.md** first — its "Authoring with mdbook-listings",
"freeze foot-gun", and "Conventions" sections are binding and not
repeated here.

## Step 0 — orient

- Derive the schema name from `panschema-publish.toml` (`[schema].name`)
  or the `schema/*.yaml` filename — never assume `myschema`; derive it,
  don't hardcode it.
- Find the next chapter to advance. The Introduction is the unnumbered
  prefix chapter (`introduction.md`); the seven N&M steps are ch01…ch07,
  so the rendered Chapter N is N&M Step N (mapping in AGENTS.md). The next
  target is the
  first step stub still at scaffold state (only seeded N&M quotes +
  HTML-comment CHARTER/OUTLINE/DEFERRALS/CHECKLIST, no authored prose).
- With `[editions]`, check whether the authoring edition is rewound: a
  `REWIND` line in its preface's `CARRIED-IN DEFERRALS`, indented or not:

  ```bash
  grep -n '^[[:space:]]*REWIND' "$(mdbook-panschema editions --authoring)/src/preface.md"
  ```

  If it is, Step 2 writes a placeholder instead of freezing. An edition
  with no preface (grep reports the file missing) is not rewound: only a
  new edition is, and it always has one.
- Read that chapter's scaffold in full. The HTML comments are the
  contract for this step:
  - **CHARTER** — what the chapter must establish.
  - **SECTION OUTLINE** — the section spine to follow.
  - **CARRIED-IN DEFERRALS** — work promised to *this* step by earlier
    chapters; each `[ ]` must be discharged or explicitly re-deferred.
  - **AUTHORING CHECKLIST** — including the step's **LESSON** line.

## Step 1 — advance the schema, demand-driven

Edit `schema/<name>.yaml` **only as the Appendix A worked example
requires** (demand-driven dogfood — AGENTS.md). If a class or slot can't
be justified by the worked example yet, it doesn't go in. Grounding is by
URI (`subclass_of` + prefixes), never LinkML `imports:`.

Verify the upper-ontology **category**, not just that the IRI resolves
(LESSON): don't ground a Quality as an Information Content Entity.

Put callouts on what the prose will reference as **inline**
`# CALLOUT:` markers in the YAML — never sidecar TOML (AGENTS.md reserves
sidecar for generated/third-party listings).

The competency questions are data (AGENTS.md "Competency questions are
data"). **At Step 1**, write each question as a record in
`data/<name>-benchmark.yaml` — the cqa contract's `question`,
`ground_truth`, `answer_kind`, and the `expected_anchors` a correct
answer must reach. No record exists yet to anchor, so each anchor is the
id the worked example must mint; `panschema verify --strict` passes with
the anchors enumerated as outbound references. **At Step 7**, uncomment
`[check.cqa]` in `panschema.toml` so those anchors resolve against the
A-box, re-read every record against the finished graph, and re-pin the
target versions if the package version moved.

## Step 2 — re-freeze (the foot-gun)

Editing the schema does **not** re-freeze the embedded listing — a frozen
listing is a point-in-time snapshot, and the dev watcher rebuilds from
the *old* bytes. Bump the tag and re-freeze from the book directory. In a
repo whose `panschema-publish.toml` has `[editions]` (AGENTS.md "Book
editions"), that is the authoring edition's, three levels below the root:

```bash
cd "$(mdbook-panschema editions --authoring)" &&
  mdbook-listings freeze ../../../schema/<name>.yaml \
  --tag <name>-yaml-vN --force --update-refs
```

In a repo with a single `book/` and no `[editions]`, it is `book/`, one
level down:

```bash
cd book && mdbook-listings freeze ../schema/<name>.yaml \
  --tag <name>-yaml-vN --force --update-refs
```

**In a rewound edition** (Step 0), don't freeze. Write or update the
chapter's `<!-- LISTING <tag>: ... -->` placeholder and its
`<!-- callout X -->` comments instead; the forward freeze turns them back
into directives once the edition's model is final
(`references/edition-revision.md`). If the change reaches a stage whose
listing is still frozen (one before the rewind point, still copied from
the previous edition), the rewind point moves earlier: load the
reference and rewind again from that listing before going on, or the
chapter keeps showing the previous edition's model.

`--update-refs` requires `mdbook-listings >= 0.4.0` (omit it on older
pins); check any line range `freeze` flags with `check the range`.

Bump `N` so earlier chapters keep pointing at the snapshot they froze.
The benchmark freezes the same way (`data/<name>-benchmark.yaml` at the same depth, tag
`<name>-benchmark-vN`) whenever a step changes its records.
Wire the new tag into this chapter with `{{#include}}` / `{{#callout}}`
/ `{{#diff}}` against the previous tag as the prose needs. For directive
syntax and the tag/SHA identity model, consult the **mdbook-listings**
skill (`references/cli.md`, `references/directives.md`) — don't
reconstruct it here.

## Step 3 — write the prose

Follow the SECTION OUTLINE. Voice: plain, technical design
discussion for a reader comfortable with LinkML and ontology basics.
The N&M quote(s) are already seeded as `admonish
quote` blocks; build the discussion around them. Jargon blocks at first
use. Back external claims with citations. Every `# CALLOUT:` marker needs
a matching `{{#callout}}` label or `mdbook build` fails.

The book is a **chronological log** within its edition — narrate
reversals and dead-ends as they happened; never retro-edit earlier
chapters to hide an abandoned path. Only a new edition (a rewrite of
the whole book, started at a release) rewrites earlier chapters, and
advancing a step never is one. Keep speculative forward-references (future repo names, roadmap)
out — those go in private notes.

## Step 4 — reconcile deferrals (both directions)

- Discharge each `[ ]` in this chapter's CARRIED-IN DEFERRALS block, or
  explicitly re-defer it (and move the TODO forward).
- For every new "deferred to Chapter X / Step N" you write in the prose,
  add a matching `[ ]` TODO in *that* chapter's CARRIED-IN DEFERRALS
  HTML-comment block, citing this chapter as the source. Write the prose
  deferral and the scaffold TODO **together** (AGENTS.md) — nothing
  promised may be dropped.

## Step 5 — run the checklist & verify

- Walk the chapter's AUTHORING CHECKLIST and satisfy each item,
  including the freeze-a-new-tag and demand-check items.
- Build and confirm the listing actually rendered:

```bash
panschema verify --strict    # every dataset conforms; the [check] gates hold
(cd "$(mdbook-panschema editions --authoring)" && mdbook build)   # must exit 0
```

(In a repo with no `[editions]`, build with `cd book && mdbook build`.)

`verify` resolves the cqa contract from panschema's local cache; on a
fresh clone run `panschema fetch` once first (README "Fresh clone").

On a fresh clone this fails on a missing `mdbook-admonish.css` — the
admonish/listings assets are gitignored and generated. If you hit that,
run `./scripts/install-assets.sh` once (see README "Fresh clone"), then
rebuild.

`mdbook build` fails on a missing `{{#callout}}` label or an include of
an unfrozen listing. From mdbook-listings 0.3.0, `verify` and the build
also fail on a `listings/` include the preprocessor leaves alone, such
as one inside a chapter's HTML-comment scaffold, which mdbook would
expand anyway. (Before 0.3.0 mdbook expanded it, logged `ERROR`, and
exited 0, so on an older pin read the build output for `ERROR`.) Escape
a directive meant as documentation as `\{{#include …}}`. If callouts seem missing, suspect a **stale
`site/`** first — confirm the freshly built `<chapter>.html` in `site/`
has `callout-badge` elements before debugging deeper (AGENTS.md).

- Optional sanity check: build the panschema class graph and treat
  island (disconnected) nodes as bugs to explain or remove (LESSON).

## Step 6 — strip the scaffold, keep the change chapter-scoped

Now that the chapter is authored, delete its HTML-comment scaffold block
(CHARTER/OUTLINE/CHECKLIST and its own discharged CARRIED-IN DEFERRALS) —
only unwritten chapters keep scaffolds, since their CARRIED-IN blocks still
hold live forward-TODOs (AGENTS.md: "Strip a chapter's scaffold once
finalized"). The forward deferrals this chapter wrote live in *later*
chapters' scaffolds, so nothing is lost.

The schema edit, any new freeze tag, and the chapter prose are **one
change** (AGENTS.md: schema edits are chapter-scoped; trunk-based on
`main`). Don't propose a feature branch. Commit only if the user asks.

## Revising an edition

Starting a new edition, rewinding its listings, auditing it, freezing it
forward, and releasing it are not N&M steps, so they have their own
procedure: `references/edition-revision.md`. Load it when the user starts
an edition, when a change in a rewound edition reaches a listing before
the rewind point (Step 2), and when the edition's model is final.

## Boundaries

- Tool mechanics → the **mdbook-listings** skill.
- Standing conventions, voice, lessons → **AGENTS.md**.
- The one-time bootstrap (discarding the template's showcase, renaming
  the `myschema` placeholder) happens before this skill ever runs, and
  its skills live only in the template's own checkout. If the schema
  still has a placeholder name, that bootstrap has not been done.
