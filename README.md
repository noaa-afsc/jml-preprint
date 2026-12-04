# jml-preprint

A Quarto brand and multi-format extension providing consistent scientific preprint styling for HTML (`jml-preprint-html`) and Typst (`jml-preprint-typst`).

## What's Included

- **Shared branding (`brand.yml`)**: WCAG 2.1 AA/AAA color palette (`body-text`, `heading`, `muted`, `link`, `caption`), typography (`STIX Two Text` body, `Source Sans 3` headings and tables), and Bootstrap tabular-numeral table styling.
- **HTML format (`jml-preprint-html`)**: Custom semantic title block (`title-metadata.html`) with inline authors, Oxford comma, accessible ORCID badges (`aria-label`), semantic `<ol>` affiliations, corresponding-author dagger footnote, `<time>` render date, abstract/keywords parity, consolidated SCSS (`styles/custom.scss`) wired to brand palette and Quarto 1.11 two-tone focus-ring variables, and MathJax v4 STIX2 configuration (preserving built-in speech/Braille exploration).
- **Typst format (`jml-preprint-typst`)**: Custom article layout (`typst-template.typ`, `typst-show.typ`) using `New Computer Modern` and `New Computer Modern Math`, semantic `#title()`, structured PDF document metadata (`title`, `author` array, `description`, `keywords`, BCP 47 `lang`/`region`), left-aligned captions in brand caption color, `Source Sans 3` tabular tables with semantic `table.header` styling, `2em` float spacing, optional Lists of Figures/Tables (`lof: true`, `lot: true`), and optional margin line numbers (`line-numbers: true`, automatically tagged as PDF artifacts).
- **Shared defaults**: `date-format: "MMMM YYYY"`, `citeproc: true`, `number-sections: false`, accessibility Lua filter (`filters/accessibility.lua` for inline math `alt` text, Typst `{lang="..."}` spans/divs, and HTML `gt` table `id`/`headers` sanitization), and silent code execution defaults (`echo: false`, `warning: false`, `message: false`).

## Requirements

- Quarto `>= 1.11.0` (includes Typst `>= 0.15.1`, multi-standard PDF/UA-1 + PDF/A-2a support, diagram `fig-alt`, two-tone focus rings, and `axe-core` integration)
- A `_quarto.yml` file in the consuming project (`project: { type: default }`) so Quarto merges the extension's `brand.yml`. To ensure brand styling also applies under `quarto preview` (e.g., Positron's Preview button), include `brand: _extensions/noaa-afsc/jml-preprint/brand.yml` in `_quarto.yml` (see [Usage](#usage)).
- **Fonts**:
  - HTML loads `STIX Two Text` and `Source Sans 3` automatically from Google Fonts via `brand.yml`.
  - Typst uses `New Computer Modern` and `New Computer Modern Math` (bundled with Typst) and downloads `Source Sans 3` automatically from Google Fonts via `brand.yml` (cached under `.quarto/typst/fonts/`). Installing `Source Sans 3` locally is still recommended for full italic weights (e.g., `MediumItalic` level-3 headings and `BoldItalic` table row groups), extended glyphs (such as Greek symbols and subscripts in tables), and offline renders.
  - R plots rendered with `ragg_png` require `Source Sans 3` installed locally (system fonts only; does not read Quarto's Typst font cache).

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

Line numbers apply to body text, headings, captions, and references while excluding the title block, table of contents, figure bodies, table cells, and footnotes. Typst 0.15 automatically marks margin line numbers as PDF `line-number` artifacts so they do not interrupt screen readers.

### Accessibility

Both formats are designed around WCAG 2.1 AA, Section 508, and PDF/UA-1 standards:

- **Color contrast**: All `brand.yml` palette tokens meet WCAG 2.1 AA against `#FFFFFF` (`body-text` 16.10:1, `heading` 13.97:1, `caption` 8.74:1, `muted` 7.00:1, `link` 6.63:1), and external links are underlined in prose in both HTML and Typst so links never rely on color alone.
- **Typst PDF/UA-1 & PDF/A-2a**: Typst emits Tagged PDFs by default without failing drafts that omit alt text. To enforce strict conformance during compilation (recommended for final manuscripts and demonstrated in `example.qmd`), opt in via `pdf-standard`:

  ```yaml
  format:
    jml-preprint-typst:
      pdf-standard: [a-2a, ua-1]
  ```

  When `pdf-standard: ua-1` is enabled, every figure, diagram, and equation must provide alternative text:
  - **Figures & diagrams**: Set `fig-alt` on code cells, images, and Mermaid/Graphviz diagrams.
  - **Display equations**: Use Quarto's native attribute syntax: `$$ ... $$ {#eq-model alt="Plain-language description"}`.
  - **Inline & unnumbered equations**: Wrap the formula in a span with `alt` (handled by `filters/accessibility.lua`): `[$N_t = N_0 \exp(r t)$]{alt="Population size N at time t..."}`. In HTML, the filter unwraps the span so MathJax v4 handles speech and Braille cleanly.
  - **Language spans & divs**: Tag inline phrases or blocks in another language with `[...]{lang="es"}` or `::: {lang="es"}` (propagated to `<span lang="...">` in HTML and `#text(lang: "...")` in Typst by `filters/accessibility.lua`).
  - **Accessible `gt` tables in HTML**: `filters/accessibility.lua` rewrites `gt` header cell `id` and `headers` attributes into valid, table-scoped HTML5 slugs so multi-word row groups (e.g., `"Aleutian Islands"`, `"Bering Sea & Gulf of Alaska"`) and multiple `gt` tables on the same page satisfy WCAG 2.0 A (1.3.1) `td-headers-attr` without changing R code.

- **Validation**:
  - **PDF/UA & PDF/A**: Install veraPDF with `quarto install verapdf`; Quarto will automatically validate rendered PDFs whenever `pdf-standard` is set. Note that Adobe Acrobat Pro's Accessibility Checker uses Adobe's own rule set and reports a known false positive (*Lists → Lbl and LBody*) on Typst footnotes because Typst validly nests `<Lbl>` inside `<Note>` per PDF/UA-1 (see the [Typst accessibility guide](https://typst.app/docs/guides/accessibility/)); use veraPDF or [PAC](https://pac.pdf-accessibility.org/en) for authoritative PDF/UA-1 validation.
  - **HTML (`axe-core`)**: Enable interactive browser checks during authoring with `axe: { standard: wcag21aa, best-practice: true }` under `jml-preprint-html`, or run headless desktop/mobile audits via `quarto call axe` (requires Chrome or `quarto install chrome-headless-shell`).

## Starting a New Project

For a full starter project including `_quarto.yml`, `R/theme.R` (`ggplot2`, `gt`, and `knitr` styling), `.gitignore`, starter `report.qmd`, and an automated Section 508 / WCAG 2.1 AA GitHub Actions workflow (`SECTION508.md`, audit scripts, and evidence bundle), use the companion template repository (`noaa-afsc/jml-preprint-template`).

## Migrating Existing Projects 

1. Add a `_quarto.yml` with `project: { type: default }` and `brand: _extensions/noaa-afsc/jml-preprint/brand.yml` if not already present.
2. Install the extension: `quarto add noaa-afsc/jml-preprint`.
3. Update the `.qmd` `format:` block to `jml-preprint-html: default` and `jml-preprint-typst: default` (removing manual `template-partials`, `css`, `number-sections`, `citeproc`, `date-format`, and `execute` defaults now supplied by the extension).
4. Remove the duplicated local files: `_brand.yml`, `custom.css`, `custom-author-styles.css`, `title-metadata.html`, `typst-template.typ`, and `typst-show.typ`.
5. Render both formats and verify visual parity.
