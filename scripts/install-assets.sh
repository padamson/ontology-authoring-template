#!/usr/bin/env bash
# scripts/install-assets.sh
#
# Generate the CSS/JS assets the book needs to build: mdbook-admonish,
# mdbook-listings, and the mdbook-panschema schema-link button. These are
# produced (not source) files — intentionally gitignored (see .gitignore)
# — so a fresh clone has none of them and a bare `mdbook build` of an
# edition fails on the missing `mdbook-admonish.css` until this runs once.
#
# Run it once after cloning (and any time the assets go missing). Only the
# standalone `mdbook build` / `mdbook serve` path needs it: the dev loop
# (scripts/dev.sh) and CI build through `mdbook-panschema editions`, which
# runs the same installs in its own scratch checkout
# (panschema-publish.toml's `[editions.toolchain]`).
#
# Assumes `mdbook-admonish`, `mdbook-listings`, and `mdbook-panschema` are
# already installed and on PATH — see README "Toolchain -> Install" (all
# from Git; the admonish one from the feat/mdbook-0.5-compat fork branch,
# mdbook-panschema from the panschema workspace). This script only
# generates the book assets from those binaries; it does not install the
# binaries themselves.

set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

for book in book/editions/*/; do
  (
    cd "$book"
    mdbook-admonish install .
    mdbook-listings install
    mdbook-panschema install
  )
done
