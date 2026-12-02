# jml-preprint

A Quarto brand and multi-format extension providing consistent scientific preprint styling for HTML (`jml-preprint-html`) and Typst (`jml-preprint-typst`).

## What's Included

- **Shared branding (`brand.yml`)**: Color palette (`body-text`, `heading`, `muted`, `link`, `caption`), typography (`STIX Two Text` body, `Source Sans 3` headings and tables), and Bootstrap tabular-numeral table styling.
- **HTML format (`jml-preprint-html`)**: Custom scientific title block (`title-metadata.html`) with inline authors, Oxford comma, ORCID badges, stacked affiliations, corresponding author footnote, and right-aligned render date; consolidated SCSS (`styles/custom.scss`) wired to brand palette variables; MathJax STIX2 configuration.
- **Typst format (`jml-preprint-typst`)**: Custom article layout (`typst-template.typ`, `typst-show.typ`) using `New Computer Modern` and `New Computer Modern Math`, left-aligned captions in brand caption color, `Source Sans 3` tabular tables, `2em` float spacing, and optional margin line numbers (`line-numbers: true`).
- **Shared defaults**: `date-format: "MMMM YYYY"`, `citeproc: true`, `number-sections: false`, and silent code execution defaults (`echo: false`, `warning: false`, `message: false`).

## Requirements

- Quarto `>= 1.8.0`
- A `_quarto.yml` file in the consuming project (`project: { type: default }`) so Quarto merges the extension's `brand.yml`. To ensure brand styling also applies under `quarto preview` (e.g., Positron's Preview button), include `brand: _extensions/noaa-afsc/jml-preprint/brand.yml` in `_quarto.yml` (see [Usage](#usage)).
- **Fonts**:
  - HTML loads `STIX Two Text` and `Source Sans 3` automatically from Google Fonts.
  - Typst requires `New Computer Modern` and `New Computer Modern Math` installed locally (`Source Sans 3` is resolved via `brand.yml` / local installation).
  - R plots rendered with `ragg_png` require `Source Sans 3` installed locally.

## Installing & Updating

Install from GitHub:

```bash
quarto add noaa-afsc/jml-preprint
```

To pull future styling updates into an existing project:

```bash
quarto update noaa-afsc/jml-preprint
```



## Usage

Ensure your project contains a `_quarto.yml` with the following minimal config:

```yaml
project:
  type: default
brand: _extensions/noaa-afsc/jml-preprint/brand.yml
```

> **Note (`quarto preview` workaround):** `quarto render` merges the extension's `brand.yml` automatically from `_extension.yml`, so `project: { type: default }` alone is sufficient for full renders. However, `quarto preview` (including Positron's Preview button) currently does not merge extension-contributed `project.brand` metadata; adding `brand: _extensions/noaa-afsc/jml-preprint/brand.yml` to `_quarto.yml` ensures consistent brand styling in both `quarto preview` and `quarto render`. Restart any running preview server after editing `_quarto.yml`.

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

### Caption Color

Figure and table captions default to full brand caption color (`#254E70`) in Source Sans 3 (`color-captions: true`). Set `color-captions: false` (at the document level or per format) to use the hybrid style—keeping the bold label (`Figure 1:`, `Table 1:`) in `#254E70` while setting the caption body in muted text color (`#595959`):

```yaml
color-captions: false
```

### Line Numbers (Typst)

Margin line numbers are disabled by default and can be enabled for `jml-preprint-typst` (for example, when preparing a manuscript for peer review). By default, every line is numbered continuously across the document (`line-number-step: 1`, `line-number-scope: document`):

```yaml
format:
  jml-preprint-typst:
    line-numbers: true
    # Optional overrides (defaults: step 1, scope "document"):
    # line-number-step: 5
    # line-number-scope: page
```

Line numbers apply to body text, headings, captions, and references while excluding the title block, table of contents, figure bodies, table cells, and footnotes.

## Starting a New Project

For a full starter project including `_quarto.yml`, `R/theme.R` (`ggplot2`, `gt`, and `knitr` styling), `.gitignore`, and starter `report.qmd`, use the companion template repository (`noaa-afsc/jml-preprint-template`).

## Migrating Existing Projects 

1. Add a `_quarto.yml` with `project: { type: default }` and `brand: _extensions/noaa-afsc/jml-preprint/brand.yml` if not already present.
2. Install the extension: `quarto add noaa-afsc/jml-preprint`.
3. Update the `.qmd` `format:` block to `jml-preprint-html: default` and `jml-preprint-typst: default` (removing manual `template-partials`, `css`, `number-sections`, `citeproc`, `date-format`, and `execute` defaults now supplied by the extension).
4. Remove the duplicated local files: `_brand.yml`, `custom.css`, `custom-author-styles.css`, `title-metadata.html`, `typst-template.typ`, and `typst-show.typ`.
5. Render both formats and verify visual parity.
