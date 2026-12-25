# Hokusai GT table theme -----------------------------------------------------

#' Apply a Minimal Hokusai Theme to GT Tables
#'
#' @description
#' The recommended theme for reports, articles, and general use. Blue
#' typography and fine horizontal rules take their colors from Hokusai
#' prints. Column labels sit on a blue band, body rows are striped, and color
#' never encodes data values. No footer is added.
#'
#' @inheritParams gt_theme_ekio
#' @param font_size Numeric. Body font size in pixels (default: 14). Column
#'   labels and the subtitle are 2px larger, the title 8px larger, and source
#'   notes and footnotes 1px smaller.
#' @param font_stub A font family or registry key for stub (row label) cells.
#'   `NULL` uses the `ekiotable.font_stub` option and then the resolved body
#'   font, so row labels stay with the body typography unless you move them.
#' @param palette One of `"mountain"` (default), `"wind"`, `"blossom"`, or
#'   `"lake"`. Each uses blues and paper tones extracted from a different print.
#' @param stripe Logical. Apply subtle alternating row shading (default: TRUE).
#' @param gridlines Logical. Show light-gray horizontal and vertical cell rules
#'   (default: FALSE). Section and outer accent rules remain visible.
#' @param reversed Logical. Fill column labels and spanners with the palette blue
#'   and use the palette paper color for their text and rules (default: TRUE).
#'   `FALSE` sets labels in dark gray on the white canvas.
#' @details
#' Four palette variants (`"mountain"`, `"wind"`, `"blossom"`, `"lake"`) pair
#' blues with paper tones on a neutral white canvas. All palettes include a
#' shared neutral gray scale (`gray_50` to `gray_900`). Zebra stripes use
#' `gray_100`, gridlines use `gray_200`, and structural dividers use
#' `gray_300`.
#'
#' Body text uses dark gray; subtitles and notes use a softer dark gray. Blue
#' marks titles and summaries. Row group headings keep the body color under a
#' blue rule. Summary rows carry no fill: a thin gray rule opens each group
#' summary and a double blue rule opens the grand summary.
#'
#' Column labels sit above the body in size and are set in semibold. Stub cells
#' are also semibold. Families that ship semibold under a separate family name,
#' such as Host Grotesk, are named in the label and stub font stacks so the
#' weight resolves. When the labels or stub use such a family and its semibold
#' font is installed, they can look semibold even with a normal weight. To
#' avoid this, set the family and weight together with [gt::tab_style()] and
#' `gt::cell_text(font = , weight = )`.
#'
#' Apply the theme before any cell-specific highlighting. Font arguments and
#' options follow [gt_theme_ekio()]. The stub font comes from `font_stub`, so a
#' later [gt::opt_table_font()] call does not change it.
#' @inheritSection gt_theme_ekio Changing header styles after the theme
#' @return A styled gt table object.
#' @export
#' @examples
#' head(mtcars) |>
#'   gt::gt() |>
#'   gt_theme_hokusai()
#'
#' head(mtcars) |>
#'   gt::gt() |>
#'   gt_theme_hokusai(palette = "lake", reversed = FALSE, gridlines = TRUE)
gt_theme_hokusai <- function(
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
) {
  if (!inherits(data, "gt_tbl")) {
    cli::cli_abort("{.arg data} must be a gt table object")
  }

  if (!is.logical(gridlines) || length(gridlines) != 1L || is.na(gridlines)) {
    cli::cli_abort("{.arg gridlines} must be TRUE or FALSE.")
  }
  if (!is.logical(reversed) || length(reversed) != 1L || is.na(reversed)) {
    cli::cli_abort("{.arg reversed} must be TRUE or FALSE.")
  }
  grid_style <- if (gridlines) "solid" else "none"

  .validate_gt_theme_args(table_width, font_size, stripe)
  font_title <- .ekio_font("title", font_title)
  font_body <- .ekio_font("body", font_body)
  font_numeric <- .ekio_font("numeric", font_numeric, fallback = font_body)
  font_labels <- .ekio_font_semibold(
    .ekio_font("labels", font_labels, fallback = font_body)
  )
  # The stub follows the body font by default, so naming it here changes the
  # weight the browser matches without moving row labels to another family.
  font_stub <- .ekio_font_semibold(
    .ekio_font("stub", font_stub, fallback = font_body)
  )

  # Cell-level fonts carry their own fallbacks. `font_body` stays bare because
  # opt_table_font() appends the same stack itself.
  stack_title <- .ekio_font_stack(font_title)
  stack_body <- .ekio_font_stack(font_body)
  stack_numeric <- .ekio_font_stack(font_numeric)
  stack_labels <- .ekio_font_stack(font_labels)
  stack_stub <- .ekio_font_stack(font_stub)

  # Offsets from the body size so one argument scales the whole table. The
  # column labels sit above the body rather than below it.
  size_title <- font_size + 8
  size_subtitle <- font_size + 2
  size_labels <- font_size + 2
  size_notes <- font_size - 1

  palette <- .match_choice(palette, names(.hokusai_palettes), "palette")
  pal <- as.list(.hokusai_palettes[[palette]])
  colors <- list(
    title = pal$ink,
    editorial = pal$blue,
    structure = pal$blue,
    structure_dark = pal$ink,
    text = pal$gray_800,
    text_mid = pal$gray_700,
    text_light = pal$gray_600,
    border = pal$gray_300,
    stripe_bg = pal$gray_100
  )
  label_background <- if (reversed) pal$blue else pal$canvas
  label_color <- if (reversed) pal$paper else colors$text_mid
  label_rule <- if (reversed) pal$paper else colors$border

  styled_table <- data |>
    gt::opt_table_font(font = font_body) |>
    gt::tab_options(
      table.width = table_width,
      table.font.size = gt::px(font_size),
      table.font.color = colors$text,
      table.background.color = pal$canvas,
      table_body.hlines.style = grid_style,
      table_body.hlines.width = gt::px(1),
      table_body.vlines.style = grid_style,
      table_body.vlines.width = gt::px(1),
      table_body.hlines.color = pal$gray_200,
      table_body.vlines.color = pal$gray_200,
      stub.border.style = grid_style,
      stub.border.width = gt::px(1),
      stub.border.color = pal$gray_200,
      column_labels.vlines.style = grid_style,
      column_labels.vlines.width = gt::px(1),
      column_labels.vlines.color = if (reversed) pal$paper else pal$gray_200,
      table_body.border.top.style = "none",
      table_body.border.bottom.style = "none",

      heading.background.color = pal$canvas,
      heading.padding = gt::px(8),
      heading.align = "left",
      heading.title.font.size = gt::px(size_title),
      heading.title.font.weight = "600",
      heading.subtitle.font.size = gt::px(size_subtitle),
      heading.border.bottom.style = "solid",
      heading.border.bottom.width = gt::px(1),
      heading.border.bottom.color = colors$editorial,

      column_labels.background.color = label_background,
      column_labels.font.size = gt::px(size_labels),
      column_labels.font.weight = "600",
      column_labels.padding = gt::px(8),
      column_labels.border.top.style = "none",
      column_labels.border.bottom.style = "solid",
      column_labels.border.bottom.width = gt::px(1),
      column_labels.border.bottom.color = label_rule,

      # A rule above and no fill. The group heading reads as a heading
      # because of its weight and color, not because of a band.
      row_group.font.weight = "700",
      row_group.padding = gt::px(10),
      row_group.border.top.style = "solid",
      row_group.border.top.width = gt::px(1),
      row_group.border.top.color = colors$editorial,
      row_group.border.bottom.style = "none",

      stub.font.weight = "600",
      # gt reads this one when the groups sit in their own column.
      stub_row_group.font.weight = "700",

      data_row.padding = gt::px(8),
      row.striping.include_table_body = stripe,
      row.striping.include_stub = stripe,
      row.striping.background_color = colors$stripe_bg,

      # No summary fills. A fill competes with the stripes, and at the tint
      # the paper tones allow it reads lighter than a striped row.
      summary_row.background.color = pal$canvas,
      summary_row.padding = gt::px(8),
      summary_row.border.style = "solid",
      summary_row.border.width = gt::px(1),
      summary_row.border.color = colors$border,

      grand_summary_row.background.color = pal$canvas,
      grand_summary_row.padding = gt::px(8),
      grand_summary_row.border.style = "double",
      grand_summary_row.border.width = gt::px(3),
      grand_summary_row.border.color = colors$structure,

      table.border.top.style = "solid",
      table.border.top.width = gt::px(1),
      table.border.top.color = colors$editorial,
      table.border.bottom.style = "solid",
      table.border.bottom.width = gt::px(1),
      table.border.bottom.color = colors$editorial,
      table.border.left.style = "none",
      table.border.right.style = "none",

      source_notes.font.size = .px_min(size_notes),
      source_notes.border.lr.style = "none",
      source_notes.padding = gt::px(10),
      source_notes.background.color = pal$canvas,

      footnotes.font.size = .px_min(size_notes),
      footnotes.padding = gt::px(8),
      footnotes.background.color = pal$canvas
    ) |>
    gt::tab_style(
      style = list(
        gt::cell_text(
          color = label_color,
          font = stack_labels
        ),
        gt::cell_fill(color = label_background),
        gt::cell_borders(
          sides = "bottom",
          color = if (reversed) label_background else label_rule,
          weight = gt::px(1)
        ),
        .header_seam_css(label_background)
      ),
      locations = list(gt::cells_column_labels(), gt::cells_stubhead())
    ) |>
    gt::tab_style(
      style = list(
        gt::cell_text(
          color = label_color,
          weight = "600",
          font = stack_labels
        ),
        gt::cell_fill(color = label_background),
        # gt removes the outside padding from the first and last spanner.
        paste(.header_seam_css(label_background), "padding-inline: 4px;")
      ),
      locations = gt::cells_column_spanners()
    ) |>
    # gt overrides the title and subtitle weight options with its own
    # gt_font_normal class, so both weights stay cell styles.
    gt::tab_style(
      style = gt::cell_text(
        font = stack_title,
        color = colors$title,
        weight = "600"
      ),
      locations = gt::cells_title(groups = "title")
    ) |>
    gt::tab_style(
      style = gt::cell_text(
        # Without a font here, Word output falls back to Calibri.
        font = stack_body,
        color = colors$text_light,
        weight = "normal"
      ),
      locations = gt::cells_title(groups = "subtitle")
    ) |>
    # No stub fill. A mid-tone keeps the row label below the group heading
    # and above nothing, which is the level it occupies. gt centers a factor
    # stub, so the alignment is set explicitly.
    gt::tab_style(
      style = gt::cell_text(
        color = colors$text_mid,
        font = stack_stub,
        align = "left"
      ),
      locations = gt::cells_stub()
    ) |>
    gt::tab_style(
      style = gt::cell_text(font = stack_numeric),
      locations = gt::cells_body(columns = tidyselect::where(is.numeric))
    ) |>
    # Body text color, so a group heading does not read as a summary. The
    # blue rule above it carries the accent.
    gt::tab_style(
      style = gt::cell_text(color = colors$text),
      locations = gt::cells_row_groups()
    ) |>
    gt::tab_style(
      style = gt::cell_text(color = colors$text_light),
      locations = gt::cells_source_notes()
    ) |>
    gt::tab_style(
      style = gt::cell_text(color = colors$text_light),
      locations = gt::cells_footnotes()
    ) |>
    # A cell-level style, not opt_css(): gt copies opt_css() rules verbatim
    # into the <style> block, where an unscoped selector reaches every gt
    # table on the page.
    gt::tab_style(
      style = .figure_css,
      locations = list(gt::cells_body(), gt::cells_stub())
    )

  styled_table <- .hokusai_structure(
    styled_table,
    data,
    summary_color = colors$structure,
    grand_color = colors$structure_dark,
    rule_color = colors$editorial
  )
  if (reversed) {
    styled_table <- .header_link_css(styled_table)
  }

  return(styled_table)
}

# Shared structure ------------------------------------------------------------

# Row-label indent, group summaries, and the grand summary, shared by the
# Hokusai and dashboard themes. `data` is the unstyled table, which records
# the groups and summaries. `font` sets summary figures in the numeric font;
# NULL leaves them in the body font.
.hokusai_structure <- function(
  styled_table,
  data,
  summary_color,
  grand_color,
  rule_color,
  font = NULL
) {
  # gt keeps one raw CSS string per cell, so the indent restates the figure
  # style it would otherwise replace. Only rows inside a named group step in;
  # ungrouped rows keep the flush margin.
  if (.has_row_groups(data)) {
    styled_table <- gt::tab_style(
      styled_table,
      style = paste(.figure_css, .stub_indent_css),
      locations = gt::cells_stub(rows = .grouped_row_indices(data))
    )
  }

  # Style only groups that define summaries. Checking `_summary` keeps a
  # missing summary from discarding styles for groups that have them, without
  # swallowing unrelated errors.
  # TRUE avoids gt 1.3.0's everything() resolution error for summary rows.
  # Stub labels are words, so only the values take the numeric font.
  summary_style <- list(
    gt::cell_text(color = summary_color, weight = "700", font = font),
    .figure_css
  )
  summary_label_style <- list(
    gt::cell_text(color = summary_color, weight = "700"),
    .figure_css
  )
  summary_groups <- .summary_groups(data)
  for (group in summary_groups) {
    styled_table <- gt::tab_style(
      styled_table,
      style = summary_style,
      locations = gt::cells_summary(groups = group, rows = TRUE)
    )
    # The stub label of a summary row is a separate location. Without this
    # the label stays body-colored while its own value is emphasized.
    styled_table <- gt::tab_style(
      styled_table,
      style = summary_label_style,
      locations = gt::cells_stub_summary(groups = group, rows = TRUE)
    )
  }
  if (length(summary_groups) > 0L) {
    # gt marks the final rendered row and supplies its table id to Sass.
    # The extra class overrides the gray edge without coloring grand totals.
    styled_table <- gt::opt_css(
      styled_table,
      css = paste0(
        "@if $element_id != null {\n",
        "  ##{$element_id} .gt_summary_row.gt_last_summary_row {\n",
        "    border-bottom-color: ",
        rule_color,
        ";\n",
        "  }\n",
        "}"
      )
    )
  }

  grand_style <- list(
    gt::cell_text(color = grand_color, weight = "700", font = font),
    .figure_css
  )
  grand_label_style <- list(
    gt::cell_text(color = grand_color, weight = "700"),
    .figure_css
  )
  if (.has_grand_summary(data)) {
    styled_table <- gt::tab_style(
      styled_table,
      style = grand_style,
      locations = gt::cells_grand_summary(rows = TRUE)
    )
    styled_table <- gt::tab_style(
      styled_table,
      style = grand_label_style,
      locations = gt::cells_stub_grand_summary(rows = TRUE)
    )
  }

  return(styled_table)
}
