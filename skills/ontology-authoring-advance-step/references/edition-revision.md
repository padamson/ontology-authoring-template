# Revising an edition

How to carry a new book edition from its start to its release. Whether a
release needs one is decided by AGENTS.md "Book editions" (a release that
reverses a decision earlier chapters build on); this file covers the work
once it does. The rules it applies are in that section and are not repeated
here.

An edition is revised in this order, and each stage is its own commit:

1. Start the edition (a copy of the last one).
2. Rewind its listings.
3. Change the schema and prose, as many commits as the edition needs. No
   freeze happens here.
4. Audit the edition, before anything is frozen.
5. Freeze forward, stage by stage.
6. Release.

Below, `<book>` is the new edition's directory (`book/editions/<id>`),
`<prev>` is the previous edition's, and `<name>` is the schema name.

## 1. Start the edition

- Copy the previous edition: `cp -R <prev> <book>`, then delete any
  generated assets the copy carried (the edition's `.gitignore` lists them).
- In `panschema-publish.toml`, add an `[[editions.edition]]` with the new
  `id`, `name`, `book`, `from = "v<x.y.z>"` (the release that will start
  it), and `authoring = true`, and drop `authoring` from the previous one.
  Only the last edition may be unreleased, so this one builds before its
  tag exists.
- Set the schema's `version:` to `<x.y.z>-dev`. `[schema] version` in
  `panschema-publish.toml` stays at the last release until the release
  commit.
- Add `src/preface.md` ahead of the Introduction in `src/SUMMARY.md`. It
  says what changed from the previous edition, the way a textbook's
  second edition does, and its HTML-comment scaffold carries a
  `CARRIED-IN DEFERRALS` block for the rewind and the forward freeze.

## 2. Rewind the listings

The rewind point is the earliest listing whose stage the new model
changes: a class, a slot, a description, a callout the prose leans on.
Read the listings in order and stop at the first one the new model
contradicts.

Delete that listing and every later one from `<book>/listings.toml` and
`<book>/src/listings/`. Data listings (a frozen benchmark, say) rewind the
same way when the new model changes them. In the chapters, replace each
directive that named a deleted listing with a comment that records it:

```markdown
<!-- LISTING <name>-yaml-v4: diff from <name>-yaml-v3, context 7, caption "Step 5: the slots". Placeholder until the forward freeze. -->
```

each inline `{{#callout X}}` that pointed into one with
`<!-- callout X -->`, and each `{{#listing-ref X}}` whose label sat on a
replaced directive with `<!-- listing-ref X -->`, each where it stood.
Never leave a directive inside a comment, since the preprocessors may
still expand it. Delete any callout sidecar that names a deleted tag
(`<tag>.callouts.toml`, or a diff sidecar) with its listing; the previous
edition's copy in `<prev>/src/listings/` is where the forward freeze
takes it back from.

Record the rewind in the preface's `CARRIED-IN DEFERRALS`, with a line
that starts `REWIND`:

```text
REWIND (YYYY-MM-DD): listings from <name>-yaml-v4 on are placeholders.
Changes touch the schema and prose only until the forward freeze.
- [ ] Forward freeze, ch04 to ch07, once the <x.y.z> model is final.
```

Indent the line like the block's other items if you like, but keep the
word `REWIND` first on it: that is what Step 0 of `SKILL.md` matches to
know the edition is rewound, so Step 2 writes placeholders instead of
freezing.

**The rewind point can move earlier at any time.** Writing the new
edition is how you find which decisions it reverses, so finding one
before the rewind point is expected. Rewinding again is the same
operation from the earlier listing. It only deletes listings copied
from the previous edition, because nothing after the rewind point is
frozen until the end. Update the `REWIND` line to name the new point.

## 3. Change the schema and prose

Work chapter by chapter as `SKILL.md` describes, with one difference:
where a step would freeze a new tag, write or update the chapter's
`LISTING` placeholder instead, recording the tag and the directive's
parameters. A new callout is a `# CALLOUT:` marker in the schema plus a
`<!-- callout X -->` comment in the prose.

## 4. Audit before the forward freeze

Three checks, each its own commit, so prose fixes and listing changes
stay separately reviewable:

1. **Fold patch sections into the chapter where the construct enters.**
   A patch or refinement section copied from the previous edition (a
   later chapter that fixes what an earlier one taught) makes the new
   edition teach the old form and then correct it. Write the settled form
   where the construct first appears, drop the patch section, and drop
   any placeholder that existed only to show the fix.
2. **Check the listings before the rewind point.** Each one still shows
   the previous edition's `version:` and `description:`. Where either
   differs from the new edition's, re-freeze it. Commit the schema first,
   since `git restore` discards every unstaged change to it, the
   edition's own included. Then copy the listing over the schema, edit
   those lines, freeze it with the command in `SKILL.md` Step 2, and
   restore the schema with `git restore schema/<name>.yaml`. Freeze from
   `schema/<name>.yaml` rather than from a scratch copy, because
   `listings.toml` records the source path and the provenance line shows
   it. A listing whose record carries `allow-long-lines = true` needs
   `--allow-long-lines` again, or `freeze` refuses its long lines.
3. **Sweep counts and cross-references.** Term counts, question counts,
   CQ numbers, and chapter references that the new model moved, across
   every chapter, in one prose-only commit.

## 5. Freeze forward

Commit the final schema and any data file you will freeze (the
benchmark) first, so `git restore` returns each to its final form after
every stage. Then, for each placeholder tag in order from the rewind
point:

1. Write that stage into `schema/<name>.yaml`. Start from whichever is
   closer: the previous edition's listing of the same tag
   (`<prev>/src/listings/<tag>.yaml`) with this edition's changes for that
   stage applied, or the final schema with what later chapters add
   removed. Keep the `# CALLOUT:` markers the chapter references. A
   previous-edition listing still carries that edition's `version:` and
   `description:`, so set both to this edition's.
2. Freeze it from the edition's directory, with the command in
   `SKILL.md` Step 2. If `freeze` refuses a line over the book's
   `max-line-width`, fold it (a long `description:` takes a `>-` block
   scalar), or pass `--allow-long-lines` where the previous edition's
   record for that tag carried `allow-long-lines = true`.
3. Restore the schema: `git restore schema/<name>.yaml`.
4. Turn the stage's `LISTING` comments back into the directives they
   record, its `callout` comments into `{{#callout X}}`, and its
   `listing-ref` comments into `{{#listing-ref X}}`. Copy back any callout
   sidecar the rewind deleted for this tag. Re-read the
   prose around each one against what was frozen, since a diff or a
   listing the prose describes may have come out differently.

A data listing (the benchmark, say) freezes forward the same way, from
its own file, with `git restore` on that file after each stage.

When the last stage is frozen, compare it with the committed schema
(`diff <book>/src/listings/<last-tag>.yaml schema/<name>.yaml`). Any
difference is a stage that kept or dropped something it should not have.
That only checks the last stage, so also check that every schema listing
in the edition shows this edition's version:

```bash
grep -n '^version:' <book>/src/listings/<name>-yaml-*.yaml   # all <x.y.z>-dev
```

If the repo checks a frozen benchmark against the schema listing it was
written for (a script that pairs the two), point each pair at the newly
frozen tags.

Then check that nothing is left over, and that the book builds:

```bash
grep -rn '<!-- LISTING \|<!-- callout \|<!-- listing-ref ' <book>/src/   # expect no output
mdbook-listings verify --book-root <book>
(cd <book> && mdbook build)
```

Close the `REWIND` block in the preface: tick the forward-freeze TODO, and
delete the block once nothing in it is open.

## 6. Release

The release commit changes the version, and re-freezes what pins it:

- the schema's `version:`, from `<x.y.z>-dev` to `<x.y.z>`;
- `[schema] version` in `panschema-publish.toml`;
- any prose that calls the edition unreleased (the preface, AGENTS.md);
- anything that pins the version, such as the benchmark's target
  version. Search for the previous release's version string to find
  them.
- every frozen benchmark listing in the edition. Until this commit,
  `panschema verify --strict` holds the benchmark's pins to the
  previous release (they must agree with `[schema] version`), so the
  forward freeze froze them pinned there. Re-freeze each one the way
  audit check 2 does (copy it over the data file, set its pins to
  `<x.y.z>`, freeze, restore), or the published edition's benchmark
  targets the release whose model it reversed. Stage the version edits
  above (`git add`) before the first of these, since `git restore`
  returns the data file to its staged copy and would otherwise undo its
  bump.

The frozen schema listings keep `<x.y.z>-dev`, the version each stage
had while the edition was written. The edition's `from` already names
the tag.

Tag the commit and push the two together, so the branch push publishes
the release with its edition (AGENTS.md "A release is a tag"):

```bash
git tag -a v<x.y.z> -m "release v<x.y.z>"
git push --atomic origin main v<x.y.z>
```

Both are the user's to approve: the push publishes the site.
