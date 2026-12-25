# Apply a Minimal Hokusai Theme to GT Tables

The recommended theme for reports, articles, and general use. Blue
typography and fine horizontal rules take their colors from Hokusai
prints. Column labels sit on a blue band, body rows are striped, and
color never encodes data values. No footer is added.

## Usage

``` r
gt_theme_hokusai(
  data,
  palette = c("mountain", "wind", "blossom", "lake"),
  table_width = "100%",
  font_size = 14,
  stripe = TRUE,
  font_title = NULL,
  font_body = NULL,
  font_numeric = NULL,
  font_labels = NULL,
  font_stub = NULL,
  gridlines = FALSE,
  reversed = TRUE
)
```

## Arguments

- data:

  A gt table object.

- palette:

  One of `"mountain"` (default), `"wind"`, `"blossom"`, or `"lake"`.
  Each uses blues and paper tones extracted from a different print.

- table_width:

  Character. Width of the table (default: `"100%"`).

- font_size:

  Numeric. Body font size in pixels (default: 14). Column labels and the
  subtitle are 2px larger, the title 8px larger, and source notes and
  footnotes 1px smaller.

- stripe:

  Logical. Apply subtle alternating row shading (default: TRUE).

- font_title, font_body, font_numeric, font_labels:

  A font family or registry key (`lora`, `lato`, `georgia`,
  `roboto_slab`, `fira_code`, `host_grotesk`, `ibm_plex_mono`). `NULL`
  uses the corresponding `ekiotable.font_<role>` option. Title and body
  then use `ekioplot.font_title` and `ekioplot.font_text`, respectively,
  before falling back to Lora and Lato. Numeric and label fonts inherit
  the resolved body font unless explicitly set or configured through
  their role option. Fonts must be available to the renderer; this
  function does not install them.

- font_stub:

  A font family or registry key for stub (row label) cells. `NULL` uses
  the `ekiotable.font_stub` option and then the resolved body font, so
  row labels stay with the body typography unless you move them.

- gridlines:

  Logical. Show light-gray horizontal and vertical cell rules (default:
  FALSE). Section and outer accent rules remain visible.

- reversed:

  Logical. Fill column labels and spanners with the palette blue and use
  the palette paper color for their text and rules (default: TRUE).
  `FALSE` sets labels in dark gray on the white canvas.

## Value

A styled gt table object.

## Details

Four palette variants (`"mountain"`, `"wind"`, `"blossom"`, `"lake"`)
pair blues with paper tones on a neutral white canvas. All palettes
include a shared neutral gray scale (`gray_50` to `gray_900`). Zebra
stripes use `gray_100`, gridlines use `gray_200`, and structural
dividers use `gray_300`.

Body text uses dark gray; subtitles and notes use a softer dark gray.
Blue marks titles and summaries. Row group headings keep the body color
under a blue rule. Summary rows carry no fill: a thin gray rule opens
each group summary and a double blue rule opens the grand summary.

Column labels sit above the body in size and are set in semibold. Stub
cells are also semibold. Families that ship semibold under a separate
family name, such as Host Grotesk, are named in the label and stub font
stacks so the weight resolves. When the labels or stub use such a family
and its semibold font is installed, they can look semibold even with a
normal weight. To avoid this, set the family and weight together with
[`gt::tab_style()`](https://gt.rstudio.com/reference/tab_style.html) and
`gt::cell_text(font = , weight = )`.

Apply the theme before any cell-specific highlighting. Font arguments
and options follow
[`gt_theme_ekio()`](https://viniciusoike.github.io/ekiotable/reference/gt_theme_ekio.md).
The stub font comes from `font_stub`, so a later
[`gt::opt_table_font()`](https://gt.rstudio.com/reference/opt_table_font.html)
call does not change it.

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
  gt_theme_hokusai()


  

mpg
```
