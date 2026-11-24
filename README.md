# jml-preprint

A Quarto brand and multi-format extension providing consistent scientific preprint styling for HTML (`jml-preprint-html`) and Typst (`jml-preprint-typst`).

## What's Included

- **Shared branding (`brand.yml`)**: Color palette (`body-text`, `heading`, `muted`, `link`, `caption`), typography (`STIX Two Text` body, `Source Sans 3` headings and tables), and Bootstrap tabular-numeral table styling.
- **HTML format (`jml-preprint-html`)**: Custom scientific title block (`title-metadata.html`) with inline authors, Oxford comma, ORCID badges, stacked affiliations, corresponding author footnote, and right-aligned render date; consolidated SCSS (`styles/custom.scss`) wired to brand palette variables; MathJax STIX2 configuration.
- **Typst format (`jml-preprint-typst`)**: Custom article layout (`typst-template.typ`, `typst-show.typ`) using `New Computer Modern` and `New Computer Modern Math`, left-aligned captions in brand caption color, `Source Sans 3` tabular tables, and `2em` float spacing.
- **Shared defaults**: `date-format: "MMMM YYYY"`, `citeproc: true`, `number-sections: false`, and silent code execution defaults (`echo: false`, `warning: false`, `message: false`).

## Requirements

- Quarto `>= 1.8.0`
- A `_quarto.yml` file in the consuming project (at minimum `project: { type: default }`) so Quarto merges the extension's `brand.yml`.
- **Fonts**:
  - HTML loads `STIX Two Text` and `Source Sans 3` automatically from Google Fonts.
  - Typst requires `New Computer Modern` and `New Computer Modern Math` installed locally (`Source Sans 3` is resolved via `brand.yml` / local installation).
  - R plots rendered with `ragg_png` require `Source Sans 3` installed locally.

## Installing & Updating

Once hosted on GitHub (replace `<owner>` with your GitHub username or organization):

```bash
quarto add <owner>/jml-preprint
```

To pull future styling updates into an existing project:

```bash
quarto update <owner>/jml-preprint
```

For local development before pushing to GitHub:

```bash
quarto add /path/to/jml-preprint
```

## Usage

Ensure your project contains a `_quarto.yml`:

```yaml
project:
  type: default
```

Then target the extension formats in your document front matter:

```yaml
---
title: "My Scientific Preprint"
date: today
format:
  jml-preprint-html: default
  jml-preprint-typst: default
---
```

## Starting a New Project

For a full starter project including `_quarto.yml`, `R/theme.R` (`ggplot2`, `gt`, and `knitr` styling), `.gitignore`, and starter `report.qmd`, use the companion template repository (`jml-preprint-template`).

## Publishing & Migrating Existing Projects

### Publishing `jml-preprint`

```bash
git add .
git commit -m "Initial jml-preprint extension"
git tag v1.0.0
git push -u origin main --tags
```

### Migrating Existing Projects (e.g., `akhs-aleutians-esr`, `akhs-goa-esr`)

1. Add a minimal `_quarto.yml` (`project: { type: default }`) if not already present.
2. Install the extension: `quarto add <owner>/jml-preprint`.
3. Update the `.qmd` `format:` block to `jml-preprint-html: default` and `jml-preprint-typst: default` (removing manual `template-partials`, `css`, `number-sections`, `citeproc`, `date-format`, and `execute` defaults now supplied by the extension).
4. Remove the duplicated local files: `_brand.yml`, `custom.css`, `custom-author-styles.css`, `title-metadata.html`, `typst-template.typ`, and `typst-show.typ`.
5. Render both formats and verify visual parity.
