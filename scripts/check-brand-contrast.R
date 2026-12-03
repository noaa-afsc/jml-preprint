#!/usr/bin/env Rscript
# Verify that every color token in brand.yml meets WCAG 2.1 AA contrast
# (>= 4.5:1 for normal text) against a white (#FFFFFF) background.

brand_path <- "_extensions/noaa-afsc/jml-preprint/brand.yml"
report_path <- "_508-evidence/brand-contrast.md"

if (!file.exists(brand_path)) {
  stop("Cannot find brand.yml at ", brand_path, call. = FALSE)
}

rel_luminance <- function(hex) {
  rgb <- grDevices::col2rgb(hex)[, 1] / 255
  lin <- ifelse(rgb <= 0.03928, rgb / 12.92, ((rgb + 0.055) / 1.055)^2.4)
  sum(c(0.2126, 0.7152, 0.0722) * lin)
}

contrast_ratio <- function(c1, c2 = "#FFFFFF") {
  l1 <- rel_luminance(c1)
  l2 <- rel_luminance(c2)
  (max(l1, l2) + 0.05) / (min(l1, l2) + 0.05)
}

# Parse color.palette hex entries from brand.yml without requiring extra packages
lines <- readLines(brand_path, warn = FALSE)
in_palette <- FALSE
tokens <- character()
hexes <- character()

for (ln in lines) {
  if (grepl("^\\s*palette:\\s*$", ln)) {
    in_palette <- TRUE
    next
  }
  if (in_palette) {
    if (grepl("^\\s{0,2}[A-Za-z0-9_-]+:", ln)) {
      break
    }
    m <- regexec('^\\s+([A-Za-z0-9_-]+):\\s*"?(#[0-9A-Fa-f]{6})"?', ln)
    parts <- regmatches(ln, m)[[1]]
    if (length(parts) == 3) {
      tokens <- c(tokens, parts[2])
      hexes <- c(hexes, toupper(parts[3]))
    }
  }
}

if (length(tokens) == 0) {
  stop("No hex palette entries found in ", brand_path, call. = FALSE)
}

ratios <- vapply(hexes, contrast_ratio, numeric(1))
passes_aa <- ratios >= 4.5
levels <- ifelse(ratios >= 7.0, "AAA", ifelse(passes_aa, "AA", "FAIL"))

dir.create(dirname(report_path), recursive = TRUE, showWarnings = FALSE)
md_lines <- c(
  "# Brand Palette WCAG 2.1 Contrast Check",
  "",
  sprintf(
    "Source: `%s` against `#FFFFFF` (threshold: `>= 4.5:1` for WCAG 2.1 AA normal text).",
    brand_path
  ),
  "",
  "| Token | Hex | Contrast vs. `#FFFFFF` | WCAG 2.1 Level | Status |",
  "|---|---|---:|---|---|",
  sprintf(
    "| `%s` | `%s` | %.2f:1 | %s | %s |",
    tokens,
    hexes,
    ratios,
    levels,
    ifelse(passes_aa, "PASS", "FAIL")
  )
)
writeLines(md_lines, report_path)

if (any(!passes_aa)) {
  failed <- sprintf(
    "%s (%s: %.2f:1)",
    tokens[!passes_aa],
    hexes[!passes_aa],
    ratios[!passes_aa]
  )
  stop(
    "Brand palette contrast check failed (< 4.5:1): ",
    paste(failed, collapse = ", "),
    call. = FALSE
  )
}

message(sprintf(
  "Brand palette contrast check passed (%d/%d tokens >= 4.5:1).",
  length(tokens),
  length(tokens)
))
