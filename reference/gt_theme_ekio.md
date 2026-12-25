# Apply the EKIO Theme to GT Tables

EKIO styling for gt table objects. It uses a blue column-label band,
blue rules above unfilled group headings, and tabular figures for body
numerals. The table sits on the same warm offwhite surface as
[`ekioplot::theme_ekio()`](https://viniciusoike.github.io/ekioplot/reference/theme_ekio.html),
so a chart and a table in one document share a background. No footer is
added.

## Usage

``` r
gt_theme_ekio(
  data,
  table_width = "100%",
  font_size = 14,
  stripe = TRUE,
  font_title = NULL,
  font_body = NULL,
  font_numeric = NULL,
  font_labels = NULL,
  background = "offwhite"
)
```

## Arguments

- data:

  A gt table object.

- table_width:

  Character. Width of the table (default: `"100%"`).

- font_size:

  Numeric. Base font size in pixels (default: 14).

- stripe:

  Logical. Apply alternating row striping (default: `TRUE`).

- font_title, font_body, font_numeric, font_labels:

  A font family or registry key (`lora`, `lato`, `georgia`,
  `roboto_slab`, `fira_code`, `host_grotesk`, `ibm_plex_mono`). `NULL`
  uses the corresponding `ekiotable.font_<role>` option. Title and body
  then use `ekioplot.font_title` and `ekioplot.font_text`, respectively,
  before falling back to Lora and Lato. Numeric and label fonts inherit
  the resolved body font unless explicitly set or configured through
  their role option. Fonts must be available to the renderer; this
  function does not install them.

- background:

  Character. Table surface, using the same vocabulary as
  [`ekioplot::theme_ekio()`](https://viniciusoike.github.io/ekioplot/reference/theme_ekio.html):
  `"offwhite"` (default, `#FBFBF6`, a warm white), `"white"`, `"card"`
  (`#FFFFFC`, for tables on dashboard cards), `"cold"` (`#F6F7F8`, a
  cool white), or `"transparent"` to let the page show through. A hex
  code is also accepted, though only the named surfaces are checked for
  contrast against the brand scales.

## Value

A styled gt table object.

## Changing header styles after the theme

A later
[`gt::tab_options()`](https://gt.rstudio.com/reference/tab_options.html)
call changes the weight of column labels, stub cells, and row groups,
the subtitle size, and the heading alignment. Tables built with
`row_group_as_column = TRUE` take the row group weight from
`stub_row_group.font.weight`.

Use a later
[`gt::tab_style()`](https://gt.rstudio.com/reference/tab_style.html)
call with
[`gt::cell_fill()`](https://gt.rstudio.com/reference/cell_fill.html) or
[`gt::cell_text()`](https://gt.rstudio.com/reference/cell_text.html) to
change the header fill, the label color, or the weight of the title,
subtitle, and spanners.

The `font_*` arguments set the fonts of the title, subtitle, column
labels, stubhead, spanners, and numeric cells. A later
[`gt::opt_table_font()`](https://gt.rstudio.com/reference/opt_table_font.html)
call does not change those fonts.

## Examples

``` r
library(gt)
head(mtcars, 10) |>
  gt() |>
  gt_theme_ekio()


  

mpg
```
