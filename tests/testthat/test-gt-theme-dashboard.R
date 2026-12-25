test_that("the dashboard theme rejects bad input", {
  expect_error(gt_theme_ekio_dashboard(mtcars), "gt table")
  expect_error(gt_theme_ekio_dashboard(small_tbl(), density = "loose"))
  expect_error(gt_theme_ekio_dashboard(small_tbl(), palette = "sea"))
  expect_error(gt_theme_ekio_dashboard(small_tbl(), font_size = -1))
})

test_that("density sets row padding and the base size", {
  local_font_options()
  compact <- gt_theme_ekio_dashboard(small_tbl())
  dense <- gt_theme_ekio_dashboard(small_tbl(), density = "dense")

  expect_equal(gt_option(compact, "data_row_padding"), "4px")
  expect_equal(gt_option(compact, "table_font_size"), "13px")
  expect_equal(gt_option(dense, "data_row_padding"), "2px")
  expect_equal(gt_option(dense, "table_font_size"), "12px")

  sized <- gt_theme_ekio_dashboard(
    small_tbl(),
    density = "dense",
    font_size = 14
  )
  expect_equal(gt_option(sized, "table_font_size"), "14px")
  expect_equal(gt_option(sized, "data_row_padding"), "2px")
})

test_that("rows are separated by thin gray rules, not stripes", {
  local_font_options()
  out <- gt_theme_ekio_dashboard(small_tbl())

  expect_equal(gt_option(out, "row_striping_include_table_body"), FALSE)
  expect_equal(gt_option(out, "table_body_hlines_style"), "solid")
  expect_equal(gt_option(out, "table_body_hlines_width"), "1px")
  expect_equal(gt_option(out, "table_body_hlines_color"), "#E5E5E5")
  expect_equal(gt_option(out, "table_body_vlines_style"), "none")
})

test_that("numeric cells use IBM Plex Mono with tabular figures", {
  local_font_options()
  out <- gt_theme_ekio_dashboard(small_tbl())

  expect_equal(
    font_stack(body_font(out)),
    c("IBM Plex Mono", gt::default_fonts())
  )
  expect_match(gt::as_raw_html(out), "tabular-nums", fixed = TRUE)

  custom <- gt_theme_ekio_dashboard(small_tbl(), font_numeric = "fira_code")
  expect_equal(font_stack(body_font(custom))[1], "Fira Code")
})

test_that("column labels are plain text over a blue rule", {
  local_font_options()
  out <- small_tbl() |>
    gt::tab_spanner(label = "Values", columns = gt::everything()) |>
    gt_theme_ekio_dashboard(palette = "lake")

  expect_equal(gt_option(out, "column_labels_background_color"), "#FFFFFF")
  expect_equal(gt_option(out, "column_labels_border_bottom_style"), "solid")
  expect_equal(gt_option(out, "column_labels_border_bottom_width"), "2px")
  expect_equal(gt_option(out, "column_labels_border_bottom_color"), "#416880")
  expect_equal(gt_option(out, "column_labels_font_size"), "13px")
  expect_equal(gt_option(out, "column_labels_font_weight"), "600")

  for (location in c("columns_columns", "columns_groups")) {
    style <- gt_styles_at(out, location)[[1]]
    expect_equal(style$cell_text$color, "#262626")
    expect_null(style$cell_fill)
  }
  spanner <- gt_styles_at(out, "columns_groups")[[1]]
  expect_equal(spanner$cell_text$weight, "600")
})

test_that("a later background option sets dashboard header cells without fills", {
  local_font_options()
  tbl <- gt::gt(data.frame(x = 1, y = 2, z = 3)) |>
    gt::tab_spanner(label = "Values", columns = c(y, z))
  partly_filled <- tbl |>
    gt::tab_style(
      style = gt::cell_fill(color = "#204D6D"),
      locations = gt::cells_column_labels(columns = x)
    )

  for (input in list(tbl, partly_filled)) {
    out <- gt_theme_ekio_dashboard(input) |>
      gt::tab_options(column_labels.background.color = "#F2E8D5")
    html <- as.character(gt::as_raw_html(out))
    pattern <- '<th[^>]*class="[^"]*gt_(col_heading|column_spanner_outer)[^>]*>'
    tags <- regmatches(html, gregexpr(pattern, html))[[1]]
    colors <- rep("background-color: #F2E8D5", 4)
    if (identical(input, partly_filled)) {
      colors[[1]] <- "background-color: #FFFFFF"
    }

    expect_length(tags, 4)
    expect_true(all(mapply(grepl, colors, tags, MoreArgs = list(fixed = TRUE))))
  }
})

test_that("the header resets a filled band left by another theme", {
  local_font_options()
  stacked <- gt::gt(head(mtcars, 3), rownames_to_stub = TRUE) |>
    gt::tab_stubhead(label = "Model") |>
    gt::tab_spanner(label = "Values", columns = c(mpg, cyl)) |>
    gt_theme_hokusai() |>
    gt_theme_ekio_dashboard()
  html <- html_block_css(stacked)
  header_tags <- regmatches(
    html,
    gregexpr(
      '<th[^>]*class="[^"]*gt_(col_heading|column_spanner_outer)[^>]*>',
      html
    )
  )[[1]]

  expect_gt(length(header_tags), 0)
  expect_true(all(grepl(
    "background-color: #FFFFFF",
    header_tags,
    fixed = TRUE
  )))
  expect_false(any(grepl(
    "box-shadow: 1px 0 0 0 #204D6D",
    header_tags,
    fixed = TRUE
  )))
})

test_that("the dashboard reuses the Hokusai palettes", {
  local_font_options()
  for (palette in names(.hokusai_palettes)) {
    out <- gt_theme_ekio_dashboard(summarized_tbl(), palette = palette)
    expect_equal(
      gt_option(out, "grand_summary_row_border_color"),
      .hokusai_palettes[[palette]][["blue"]]
    )
  }
})

test_that("summaries follow the Hokusai rules", {
  local_font_options()
  out <- gt_theme_ekio_dashboard(summarized_tbl())

  expect_equal(gt_option(out, "summary_row_background_color"), "#FFFFFF")
  expect_equal(gt_option(out, "summary_row_border_color"), "#D4D4D4")
  expect_equal(gt_option(out, "grand_summary_row_border_style"), "double")

  # Summary values are figures and share the numeric font. Their stub
  # labels are words and stay in the body font.
  for (locname in c("summary_cells", "grand_summary_cells")) {
    entries <- summary_entries(out, locname)
    fonts <- lapply(entries$styles, function(style) style$cell_text$font)
    is_label <- is.na(entries$colname)
    value_font <- fonts[!is_label & !vapply(fonts, is.null, logical(1))]

    expect_equal(font_stack(value_font[[1]])[1], "IBM Plex Mono")
    expect_true(all(vapply(fonts[is_label], is.null, logical(1))))
  }
})
