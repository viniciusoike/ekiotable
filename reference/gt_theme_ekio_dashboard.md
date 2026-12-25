# Apply a Dense Dashboard Theme to GT Tables

**\[experimental\]**

A tight theme for tables in dashboards and other dense screens. Rows are
separated by thin gray rules instead of stripes, column labels are plain
semibold text over a blue rule, and numeric cells use a monospace font
with tabular figures. Stub, group, and summary styling follow
[`gt_theme_hokusai()`](https://viniciusoike.github.io/ekiotable/reference/gt_theme_hokusai.md),
and so do the palettes.

## Usage

``` r
gt_theme_ekio_dashboard(
  data,
  density = c("compact", "dense"),
  palette = c("mountain", "wind", "blossom", "lake"),
  table_width = "100%",
  font_size = NULL,
  font_title = NULL,
  font_body = NULL,
  font_numeric = NULL,
  font_labels = NULL,
  font_stub = NULL
)
```

## Arguments

- data:

  A gt table object.

- density:

  One of `"compact"` (default) or `"dense"`. Compact uses 4px row
  padding and a 13px base size; dense uses 2px and 12px.

- palette:

  One of `"mountain"` (default), `"wind"`, `"blossom"`, or `"lake"`.
  Each uses blues and paper tones extracted from a different print.

- table_width:

  Character. Width of the table (default: `"100%"`).

- font_size:

  Numeric. Body font size in pixels. `NULL` (default) uses the size set
  by `density`. Column labels match the body; the title is 4px larger
  and notes 1px smaller.

- font_title, font_body, font_labels:

  A font family or registry key. `NULL` resolves as in
  [`gt_theme_ekio()`](https://viniciusoike.github.io/ekiotable/reference/gt_theme_ekio.md).

- font_numeric:

  A font family or registry key for numeric body cells and summary
  values. `NULL` uses the `ekiotable.font_numeric` option and then IBM
  Plex Mono. The font must be available to the renderer; this function
  does not load it.

- font_stub:

  A font family or registry key for stub (row label) cells. `NULL` uses
  the `ekiotable.font_stub` option and then the resolved body font, so
  row labels stay with the body typography unless you move them.

## Value

A styled gt table object.

## Details

Apply the theme before any cell-specific highlighting. Other font
arguments and options follow
[`gt_theme_ekio()`](https://viniciusoike.github.io/ekiotable/reference/gt_theme_ekio.md).
Dashboards usually need less than the full width; set `table_width` or
use
[`gt::cols_width()`](https://gt.rstudio.com/reference/cols_width.html)
when a narrow table leaves a gap after the stub.

This theme adds no header fill, so a later
`gt::tab_options(column_labels.background.color = )` call works here. It
has no effect when the table already had a theme that fills the header.
The stub font comes from `font_stub`, so a later
[`gt::opt_table_font()`](https://gt.rstudio.com/reference/opt_table_font.html)
call does not change it.

Some families, such as Host Grotesk, ship semibold under a separate
family name, which comes first in the label and stub fonts. When the
labels or stub use such a family and its semibold font is installed,
they can look semibold even with a normal weight. To avoid this, set the
family and weight together with
[`gt::tab_style()`](https://gt.rstudio.com/reference/tab_style.html) and
`gt::cell_text(font = , weight = )`.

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
head(mtcars) |>
  gt::gt() |>
  gt_theme_ekio_dashboard()


  

mpg
```
