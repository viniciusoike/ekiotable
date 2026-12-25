# Behavior every theme shares. Each test runs once per theme.
themes <- list(
  ekio = gt_theme_ekio,
  hokusai = function(data) gt_theme_hokusai(data, reversed = TRUE),
  dashboard = gt_theme_ekio_dashboard
)

# Themes that fill the column-label band.
filled_themes <- themes[c("ekio", "hokusai")]

# A factor stub is the case gt centers by default.
factor_stub_tbl <- function() {
  d <- data.frame(
    g = c("a", "a", "b"),
    size = factor(c("S", "M", "L"), levels = c("S", "M", "L")),
    n = 1:3
  )
  gt::gt(d, groupname_col = "g", rowname_col = "size") |>
    gt::tab_stubhead(label = "Size") |>
    gt::summary_rows(groups = "a", columns = "n", fns = list(Total = ~ sum(.)))
}

test_that("stub labels are left-aligned, whatever the stub column type", {
  local_font_options()
  for (theme in themes) {
    html <- html_block_css(theme(factor_stub_tbl()))
    stub_tags <- grep("gt_stub", gt_row_tags(html), value = TRUE)

    # Summary stubs arrive left-aligned through gt's own class.
    left <- grepl("text-align: left", stub_tags, fixed = TRUE) |
      grepl("gt_left", stub_tags, fixed = TRUE)

    expect_gt(length(stub_tags), 0L)
    expect_true(all(left))
  }
})

test_that("row labels sit indented under group headings, and only there", {
  local_font_options()
  indent <- .stub_indent_css
  data_stub_tags <- function(tbl) {
    tags <- grep("gt_stub", gt_row_tags(html_block_css(tbl)), value = TRUE)
    return(grep("summary", tags, value = TRUE, invert = TRUE))
  }

  for (theme in themes) {
    grouped <- data_stub_tags(theme(factor_stub_tbl()))
    plain <- data_stub_tags(theme(gt::gt(
      head(mtcars, 3),
      rownames_to_stub = TRUE
    )))
    partly <- data_stub_tags(theme(partly_grouped_tbl()))

    expect_true(all(grepl(indent, grouped, fixed = TRUE)))
    expect_false(any(grepl(indent, plain, fixed = TRUE)))
    # Rows outside any group keep the flush margin.
    expect_identical(grepl(indent, partly, fixed = TRUE), c(TRUE, TRUE, FALSE))
  }
})

test_that("group headings use body text color, not the summary color", {
  local_font_options()
  for (theme in themes) {
    out <- theme(factor_stub_tbl())
    group_color <- gt_styles_at(out, "row_groups")[[1]]$cell_text$color
    summary_color <- summary_entries(out, "summary_cells")$styles[[1]][[
      1
    ]]$cell_text$color

    expect_equal(group_color, as_hex(gt_option(out, "table_font_color")))
    expect_false(identical(group_color, summary_color))
  }
})

test_that("the stubhead matches the column labels", {
  local_font_options()
  for (theme in themes) {
    out <- theme(factor_stub_tbl())
    labels <- gt_styles_at(out, "columns_columns")[[1]]
    stubhead <- gt_styles_at(out, "stubhead")

    expect_length(stubhead, 1L)
    expect_equal(stubhead[[1]]$cell_text$color, labels$cell_text$color)
    expect_equal(stubhead[[1]]$cell_fill$color, labels$cell_fill$color)
  }
})

test_that("filled header cells cover the sub-pixel seams between them", {
  local_font_options()
  for (theme in filled_themes) {
    out <- theme(factor_stub_tbl())
    fill <- gt_styles_at(out, "columns_columns")[[1]]$cell_fill$color
    html <- html_block_css(out)
    header_tags <- regmatches(
      html,
      gregexpr("<th[^>]*class=\"gt_col_heading[^>]*>", html)
    )[[1]]

    expect_gt(length(header_tags), 0L)
    expect_true(all(grepl(
      paste0("box-shadow: 1px 0 0 0 ", fill),
      header_tags,
      fixed = TRUE
    )))
  }
})

# One cell in every header location. The text of each cell names its place.
header_tbl <- function(group_column = FALSE) {
  d <- data.frame(g = "group", row = "stub", x = "cell")
  gt::gt(
    d,
    groupname_col = "g",
    rowname_col = "row",
    row_group_as_column = group_column
  ) |>
    gt::cols_label(x = "label") |>
    gt::tab_spanner(label = "spanner", columns = "x") |>
    gt::tab_stubhead(label = "stubhead") |>
    gt::tab_header(title = "title", subtitle = "subtitle")
}

# The value of a CSS property that reaches each cell of header_tbl(). gt
# inlines the CSS and may repeat a property, so the last declaration wins.
header_css <- function(tbl, property) {
  cells <- c(
    "title",
    "subtitle",
    "label",
    "stubhead",
    "spanner",
    "stub",
    "group"
  )
  html <- as.character(gt::as_raw_html(tbl))
  vapply(
    cells,
    function(cell) {
      tag <- paste0("<t[dh][^>]*>(?=\\s*(<(div|span)[^>]*>)?", cell, "<)")
      tag <- regmatches(html, regexpr(tag, html, perl = TRUE))
      value <- paste0("(?<=[ ;\"])", property, ": [^;\"]+")
      values <- regmatches(tag, gregexpr(value, tag, perl = TRUE))[[1]]
      sub(".*: ", "", values[length(values)])
    },
    character(1)
  )
}

test_that("header cells keep their weight, subtitle size, and alignment", {
  local_font_options()
  spanner_weight <- c(ekio = "700", hokusai = "600", dashboard = "600")
  subtitle_size <- c(ekio = "14px", hokusai = "16px", dashboard = "13px")

  for (name in names(themes)) {
    for (group_column in c(FALSE, TRUE)) {
      out <- themes[[name]](header_tbl(group_column))

      expect_identical(
        header_css(out, "font-weight"),
        c(
          title = "600",
          subtitle = "normal",
          label = "600",
          stubhead = "600",
          spanner = spanner_weight[[name]],
          stub = "600",
          group = "700"
        )
      )
      expect_identical(
        header_css(out, "font-size")[["subtitle"]],
        subtitle_size[[name]]
      )
      align <- header_css(out, "text-align")
      expect_identical(unname(align[c("title", "subtitle")]), c("left", "left"))
    }
  }
})

test_that("table options set after a theme reach the header cells", {
  local_font_options()
  for (theme in themes) {
    for (group_column in c(FALSE, TRUE)) {
      out <- theme(header_tbl(group_column)) |>
        gt::tab_options(
          heading.align = "right",
          heading.subtitle.font.size = gt::px(30),
          column_labels.font.weight = "300",
          stub.font.weight = "400",
          row_group.font.weight = "500",
          stub_row_group.font.weight = "800"
        )
      weight <- header_css(out, "font-weight")
      align <- header_css(out, "text-align")

      expect_identical(weight[["label"]], "300")
      expect_identical(weight[["stubhead"]], "300")
      expect_identical(weight[["stub"]], "400")
      expect_identical(weight[["group"]], if (group_column) "800" else "500")
      expect_identical(header_css(out, "font-size")[["subtitle"]], "30px")
      expect_identical(align[["title"]], "right")
      expect_identical(align[["subtitle"]], "right")
    }
  }
})

test_that("a second theme sets every header weight, size, and alignment", {
  local_font_options()
  properties <- c("font-weight", "font-size", "text-align")
  for (group_column in c(FALSE, TRUE)) {
    tbl <- header_tbl(group_column)
    for (second in names(themes)) {
      alone <- themes[[second]](tbl)
      for (first in setdiff(names(themes), second)) {
        stacked <- themes[[second]](themes[[first]](tbl))
        for (property in properties) {
          expect_identical(
            header_css(stacked, property),
            header_css(alone, property),
            info = paste(first, "then", second)
          )
        }
      }
    }
  }
})

test_that("a later tab_style() changes the label fill and color", {
  local_font_options()
  for (theme in themes) {
    out <- theme(header_tbl()) |>
      gt::tab_style(
        style = list(
          gt::cell_fill(color = "#FFD700"),
          gt::cell_text(color = "#102030")
        ),
        locations = gt::cells_column_labels()
      )

    expect_identical(header_css(out, "background-color")[["label"]], "#FFD700")
    expect_identical(header_css(out, "color")[["label"]], "#102030")
  }
})

# One link in every header location, and one in every other place that takes one.
linked_tbl <- function(id = NULL) {
  link <- function(text) {
    gt::md(paste0("[", text, "](https://ekio.io/", text, ")"))
  }
  d <- data.frame(row = "a", x = "[cell](https://ekio.io/cell)", y = 1)
  gt::gt(d, rowname_col = "row", id = id) |>
    gt::fmt_markdown(columns = "x") |>
    gt::cols_label(x = link("label")) |>
    gt::tab_spanner(label = link("spanner"), columns = c("x", "y")) |>
    gt::tab_stubhead(label = link("stubhead")) |>
    gt::tab_header(title = link("title")) |>
    gt::tab_source_note(link("note"))
}

# The opening tags of every link, named by the place each one sits in. gt
# inlines the CSS, so a tag carries whatever rules reach it.
link_tags <- function(tbl) {
  html <- as.character(gt::as_raw_html(tbl))
  tags <- regmatches(html, gregexpr("<a [^>]*>", html))[[1]]
  names(tags) <- sub(".*https://ekio.io/([a-z]+).*", "\\1", tags)
  return(tags)
}

header_links <- c("label", "spanner", "stubhead")

test_that("links on a filled header take the cell color and an underline", {
  local_font_options()
  plain <- link_tags(linked_tbl())
  outside <- setdiff(names(plain), header_links)
  expect_setequal(outside, c("title", "cell", "note"))

  for (theme in filled_themes) {
    tags <- link_tags(theme(linked_tbl()))

    expect_match(tags[header_links], "[\" ;]color: inherit")
    expect_match(tags[header_links], "text-decoration: underline", fixed = TRUE)
    expect_identical(tags[outside], plain[outside])
  }
})

test_that("links on a filled header follow a color set after the theme", {
  local_font_options()
  for (theme in filled_themes) {
    out <- theme(linked_tbl()) |>
      gt::tab_style(
        style = gt::cell_text(color = "#FFD700"),
        locations = gt::cells_column_labels(columns = "x")
      )
    html <- as.character(gt::as_raw_html(out))
    cell <- regmatches(html, regexpr('<th[^>]*id="x"[^>]*>', html))

    expect_match(cell, "[\" ;]color: #FFD700")
    expect_match(link_tags(out)[["label"]], "[\" ;]color: inherit")
  }
})

test_that("the header link rule reaches only its own table", {
  local_font_options()
  for (theme in filled_themes) {
    page <- paste(
      html_block_css(theme(linked_tbl(id = "themed"))),
      html_block_css(linked_tbl(id = "plain"))
    )
    lines <- strsplit(page, "\n")[[1]]
    link_rules <- grep("(^|[ ,>])a(:[a-z]+)? *[,{]", lines, value = TRUE)

    expect_identical(link_rules, "#themed .gt_col_headings a {")
  }
})

test_that("links on a light header keep the plain gt look", {
  local_font_options()
  plain <- link_tags(linked_tbl())

  expect_identical(
    link_tags(gt_theme_hokusai(linked_tbl(), reversed = FALSE)),
    plain
  )
  expect_identical(link_tags(gt_theme_ekio_dashboard(linked_tbl())), plain)
})

test_that("grand totals keep their double rule across summary placements", {
  cases <- expand.grid(
    summary_side = c("top", "bottom"),
    grand_side = c("top", "bottom"),
    final_group = c("a", "b"),
    stringsAsFactors = FALSE
  )
  for (theme in themes[c("hokusai", "dashboard")]) {
    for (i in seq_len(nrow(cases))) {
      case <- cases[i, ]
      tbl <- grouped_tbl() |>
        gt::row_group_order(groups = setdiff(c("a", "b"), case$final_group)) |>
        gt::summary_rows(
          groups = "a",
          columns = x,
          fns = list(Total = ~ sum(.)),
          side = case$summary_side
        ) |>
        gt::grand_summary_rows(
          columns = x,
          fns = list("Grand total" = ~ sum(.)),
          side = case$grand_side
        )
      tags <- gt_row_tags(as.character(gt::as_raw_html(theme(tbl))))
      grand <- grep("gt_grand_summary_row", tags)
      edge <- if (case$grand_side == "top") "bottom" else "top"

      expect_length(grand, 2)
      expect_match(tags[grand], paste0("border-", edge, "-style: double"))
      if (case$grand_side == "bottom") {
        adjacent <- case$final_group == "a" && case$summary_side == "bottom"
        above <- tags[grand[[1]] - 1L]
        expect_equal(grepl("gt_summary_row", above, fixed = TRUE), adjacent)
        if (adjacent) {
          subtotal <- tags[grand[[1]] - c(2L, 1L)]
          expect_match(subtotal, "gt_last_summary_row", fixed = TRUE)
          expect_match(subtotal, "border-bottom-color: #204D6D", fixed = TRUE)
        }
      }
    }
  }
})

two_summary_calls <- function(second_id, second_label) {
  second_summary <- bquote(
    list(id = .(second_id), label = .(second_label)) ~ mean(.)
  )
  tbl <- gt::gt(
    data.frame(g = c("a", "a", "b"), x = 1:3, y = 4:6),
    groupname_col = "g"
  ) |>
    gt::summary_rows(
      groups = "a",
      columns = "x",
      fns = list(list(id = "total_x", label = "Total") ~ sum(.))
    ) |>
    gt::summary_rows(
      groups = "a",
      columns = "y",
      fns = list(second_summary)
    )
  return(tbl)
}

expect_summary_closing_rule <- function(tbl) {
  tags <- grep(
    "gt_summary_row",
    gt_row_tags(as.character(gt::as_raw_html(tbl))),
    value = TRUE
  )
  closing <- rep(c(FALSE, TRUE), each = 3)
  blue <- grepl("border-bottom-color: #204D6D", tags, fixed = TRUE)
  expect_length(grep("gt_stub", tags, value = TRUE), 2)
  expect_identical(grepl("gt_last_summary_row", tags, fixed = TRUE), closing)
  return(expect_identical(blue, closing))
}

test_that("the closing rule follows the last rendered summary row", {
  local_font_options()
  # gt merges the two plain Total labels despite their distinct ids.
  shared_label_tbl <- two_summary_calls("total_y", "Total") |>
    gt::summary_rows(
      groups = "a",
      columns = "x",
      fns = list(Average = ~ mean(.))
    )
  cases <- list(
    shared_label_tbl,
    two_summary_calls("total_y", gt::md("**Total**")),
    two_summary_calls("total_y", gt::md("Total"))
  )
  for (theme in themes[c("hokusai", "dashboard")]) {
    for (tbl in cases) {
      expect_summary_closing_rule(theme(tbl))
    }
  }
})

test_that("the closing rule handles a summary id reused with another label", {
  local_font_options()
  tbl <- two_summary_calls("total_x", "Mean")
  for (theme in themes[c("hokusai", "dashboard")]) {
    expect_summary_closing_rule(theme(tbl))
  }
})

test_that("summary closing rules use the rendered table id and palette", {
  local_font_options()
  for (theme in list(gt_theme_hokusai, gt_theme_ekio_dashboard)) {
    for (palette in names(.hokusai_palettes)) {
      tbl <- theme(
        two_summary_calls("total_y", gt::md("Total")),
        palette = palette
      )
      html <- html_block_css(tbl)
      id <- sub('^<div id="([^"]+)".*', '\\1', strsplit(html, "\n")[[1]][[1]])
      color <- .hokusai_palettes[[palette]][["blue"]]
      expect_true(grepl(
        paste0(
          "#",
          id,
          " .gt_summary_row.gt_last_summary_row {\n",
          "  border-bottom-color: ",
          color,
          ";\n}"
        ),
        html,
        fixed = TRUE
      ))
    }
  }
})

test_that("the smallest accepted font size keeps every role visible", {
  local_font_options()
  ekio <- gt_theme_ekio(small_tbl(), font_size = 1)
  hokusai <- gt_theme_hokusai(small_tbl(), font_size = 1)
  dashboard <- gt_theme_ekio_dashboard(small_tbl(), font_size = 1)

  expect_identical(gt_option(ekio, "column_labels_font_size"), "1px")
  for (out in list(ekio, hokusai, dashboard)) {
    expect_identical(gt_option(out, "source_notes_font_size"), "1px")
    expect_identical(gt_option(out, "footnotes_font_size"), "1px")
  }
})

test_that("a bad palette or density names the argument and the theme", {
  expect_snapshot(error = TRUE, {
    gt_theme_hokusai(small_tbl(), palette = "lakes")
    gt_theme_hokusai(small_tbl(), palette = c("wind", "lake"))
    gt_theme_hokusai(small_tbl(), palette = 1)
    gt_theme_ekio_dashboard(small_tbl(), palette = "lakes")
    gt_theme_ekio_dashboard(small_tbl(), density = "tight")
    gt_theme_ekio_dashboard(small_tbl(), density = NA_character_)
  })
})

test_that("palette and density accept NULL and unique partial matches", {
  local_font_options()
  title_color <- function(tbl) gt_styles_at(tbl, "title")[[1]]$cell_text$color

  for (theme in list(gt_theme_hokusai, gt_theme_ekio_dashboard)) {
    mountain <- title_color(theme(small_tbl(), palette = "mountain"))
    lake <- title_color(theme(small_tbl(), palette = "lake"))

    expect_identical(title_color(theme(small_tbl())), mountain)
    expect_identical(title_color(theme(small_tbl(), palette = NULL)), mountain)
    expect_identical(title_color(theme(small_tbl(), palette = "la")), lake)
  }

  padding <- function(density) {
    out <- gt_theme_ekio_dashboard(small_tbl(), density = density)
    return(gt_option(out, "data_row_padding"))
  }
  expect_identical(padding(NULL), "4px")
  expect_identical(padding("d"), "2px")
})
