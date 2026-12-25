# Token resolution ----------------------------------------------------------

.ekio <- function(group, n) {
  if (!is.character(group) || length(group) != 1L || is.na(group)) {
    cli::cli_abort("{.arg group} must be a single token group name.")
  }
  if (length(n) != 1L || is.na(n) || !(is.character(n) || is.numeric(n))) {
    cli::cli_abort("{.arg n} must be a single color name or shade.")
  }
  pal <- if (group %in% names(.ekio_local)) {
    .ekio_local[[group]]
  } else {
    ekioplot::ekio_pal(group)
  }

  hex <- pal[as.character(n)]

  if (is.na(hex)) {
    cli::cli_abort(c(
      "Unknown color {.val {as.character(n)}} in {.val {group}}.",
      "i" = "Available: {.val {names(pal)}}"
    ))
  }
  return(unname(hex))
}

# Choice arguments ----------------------------------------------------------

# match.arg() for theme arguments, with errors that name the argument and the
# theme. `choices` must repeat the argument's default vector, which stands for
# its first element, as does NULL. Unique partial matches are accepted.
.match_choice <- function(value, choices, arg, call = parent.frame()) {
  if (is.null(value) || identical(value, choices)) {
    return(choices[[1L]])
  }
  if (!is.character(value) || length(value) != 1L || is.na(value)) {
    cli::cli_abort("{.arg {arg}} must be a single string.", call = call)
  }

  matched <- pmatch(value, choices)
  if (is.na(matched)) {
    cli::cli_abort(
      c(
        "{.arg {arg}} must be one of {.val {choices}}.",
        "x" = "Got {.val {value}}."
      ),
      call = call
    )
  }
  return(choices[[matched]])
}

# Surface resolution --------------------------------------------------------

# Same vocabulary as theme_ekio(background =): three named surfaces on one
# warm-to-cold axis, the card surface for tables placed on dashboard cards,
# the transparent sentinel, and a hex escape hatch. ekioplot keeps its
# resolver internal, so the names are repeated here.
.gt_surfaces <- c("offwhite", "white", "card", "cold", "transparent")

.resolve_surface <- function(background, call = parent.frame()) {
  if (
    !is.character(background) ||
      length(background) != 1L ||
      is.na(background)
  ) {
    cli::cli_abort(
      "{.arg background} must be a single string.",
      call = call
    )
  }

  if (grepl("^#([0-9A-Fa-f]{3}|[0-9A-Fa-f]{6})$", background)) {
    return(background)
  }

  surface <- switch(
    background,
    offwhite = .ekio("basic", "offwhite"),
    white = .ekio("basic", "white"),
    card = .ekio("basic", "card"),
    cold = .ekio("basic", "cold"),
    # gt emits this as rgba(255, 255, 255, 0), so the page shows through.
    transparent = "transparent",
    cli::cli_abort(
      c(
        "{.arg background} must be one of {.val {(.gt_surfaces)}}, or a hex
         code.",
        "x" = "Got {.val {background}}."
      ),
      call = call
    )
  )
  return(surface)
}

# Font resolution -----------------------------------------------------------

# Tabular lining figures keep digits in one column aligned across rows. gt
# sets tabular-nums on right-aligned cells only; this covers every row cell.
.figure_css <- "font-variant-numeric: tabular-nums lining-nums;"

# Derived sizes keep a 1px floor so every accepted font_size, down to 1,
# still produces a valid, visible CSS size for the smaller roles.
.px_min <- function(size) {
  return(gt::px(max(1, size)))
}

# Row labels under a group heading step in from it. gt's stub padding is 5px;
# this adds 12px. Padding rather than text-indent keeps wrapped labels aligned.
.stub_indent_css <- "padding-left: 17px;"

# Header cells often end on fractional pixel edges, and the browser leaves a
# hairline between two filled cells that the table background shows through.
# gt cannot fill the header row itself, so each cell paints 1px of its own
# fill over the seam to its right.
.header_seam_css <- function(fill) {
  return(paste0("box-shadow: 1px 0 0 0 ", toupper(fill), ";"))
}

# Links do not inherit the header cell's text color, so on a filled band they
# keep the browser blue. The rule goes through opt_css() because a cell style
# cannot reach a link inside the cell, and the table id keeps it off other
# tables on the page.
.header_link_css <- function(styled_table) {
  styled_table <- gt::opt_css(
    styled_table,
    css = paste0(
      "@if $element_id != null {\n",
      "  ##{$element_id} .gt_col_headings a {\n",
      "    color: inherit;\n",
      "    text-decoration: underline;\n",
      "  }\n",
      "}"
    )
  )
  return(styled_table)
}

.ekio_font_stacks <- c(
  lora = "Lora",
  lato = "Lato",
  georgia = "Georgia",
  roboto_slab = "Roboto Slab",
  fira_code = "Fira Code",
  host_grotesk = "Host Grotesk",
  ibm_plex_mono = "IBM Plex Mono"
)

.font_defaults <- c(
  title = "Lora",
  body = "Lato",
  numeric = "Lato",
  labels = "Lato",
  stub = "Lato"
)

# Some families ship every weight under its own family name, so the base
# family holds only 400 and 700. A CSS request for weight 600 against it
# matches the 700 face. Naming the semibold family first gives the browser
# an exact match and leaves the base family as the fallback.
.ekio_semibold_families <- c(
  "Host Grotesk" = "Host Grotesk SemiBold"
)

# opt_table_font() appends the system stack to whatever family it is given.
# tab_style() emits the family exactly as written, so a cell-level font needs
# the same fallbacks added back or a missing family drops to the browser
# default while the rest of the table drops to system-ui.
.ekio_font_stack <- function(family) {
  return(c(family, gt::default_fonts()))
}

# Assumes an already-resolved family name. Families that carry their own
# semibold face pass through unchanged.
.ekio_font_semibold <- function(family) {
  semibold <- .ekio_semibold_families[family]
  if (is.na(semibold)) {
    return(family)
  }
  return(unname(c(semibold, family)))
}

# Resolution order: explicit family, then the ekiotable option, then the
# ekioplot option so a user who themes their charts themes their tables,
# then the EKIO default. A registry key resolves to its family name;
# anything else passes through as a literal family.
.ekio_font <- function(
  role,
  family = NULL,
  fallback = NULL,
  call = parent.frame()
) {
  role <- match.arg(role, names(.font_defaults))

  if (is.null(family)) {
    family <- getOption(paste0("ekiotable.font_", role))
  }
  if (is.null(family)) {
    family <- switch(
      role,
      title = getOption("ekioplot.font_title"),
      body = getOption("ekioplot.font_text"),
      NULL
    )
  }
  if (is.null(family)) {
    family <- if (is.null(fallback)) .font_defaults[[role]] else fallback
  }
  if (
    !is.character(family) ||
      length(family) != 1L ||
      is.na(family) ||
      !nzchar(trimws(family))
  ) {
    cli::cli_abort(
      "{.arg {paste0('font_', role)}} must be a single non-empty family name.",
      call = call
    )
  }
  if (family %in% names(.ekio_font_stacks)) {
    family <- .ekio_font_stacks[[family]]
  }
  return(unname(family))
}

# Summary introspection -------------------------------------------------------

# Assumes a gt table object with a `_summary` entry. Returns the row groups
# that actually define summaries, so callers style only those groups instead
# of catching gt's missing-summary error.
.summary_groups <- function(data) {
  summaries <- data[["_summary"]]
  if (length(summaries) == 0L) {
    return(character(0))
  }
  groups <- unlist(lapply(summaries, `[[`, "groups"), use.names = FALSE)
  groups <- setdiff(groups, ":GRAND_SUMMARY:")
  return(groups[!is.na(groups)])
}

# Assumes a gt table object. Rows outside any group have an NA group id.
.has_row_groups <- function(data) {
  return(any(!is.na(data[["_stub_df"]]$group_id)))
}

# Assumes a gt table object. Row positions that sit inside a named group;
# rows outside any group keep the flush margin.
.grouped_row_indices <- function(data) {
  return(which(!is.na(data[["_stub_df"]]$group_id)))
}

# Assumes a gt table object with a `_summary` entry.
.has_grand_summary <- function(data) {
  summaries <- data[["_summary"]]
  if (length(summaries) == 0L) {
    return(FALSE)
  }
  groups <- unlist(lapply(summaries, `[[`, "groups"), use.names = FALSE)
  return(":GRAND_SUMMARY:" %in% groups)
}

# Hokusai palettes ----------------------------------------------------------

# Shared neutral scale for structural elements, independent of print colors.
.hokusai_grays <- c(
  gray_50 = "#FAFAFA",
  gray_100 = "#F5F5F5",
  gray_200 = "#E5E5E5",
  gray_300 = "#D4D4D4",
  gray_400 = "#A3A3A3",
  gray_500 = "#737373",
  gray_600 = "#525252",
  gray_700 = "#404040",
  gray_800 = "#262626",
  gray_900 = "#171717"
)

# Representative RGB colors extracted from the four supplied reproductions
# (cropped 4% at each edge, reduced to 400 px, median-cut quantized to 10 colors).
# Ink, blue, and paper are extracted colors. White is a neutral canvas.
# Each palette includes the shared gray scale for rules, zebra stripes, and
# other neutral elements.
# These describe the supplied digital images, not original print pigments.
.hokusai_palettes <- list(
  # Inume Pass in Kai Province
  mountain = c(
    ink = "#204D6D",
    blue = "#204D6D",
    paper = "#EFEADE",
    canvas = "#FFFFFF",
    .hokusai_grays
  ),
  # Ejiri in Suruga Province
  wind = c(
    ink = "#3F5C6C",
    blue = "#3F5C6C",
    paper = "#DDD5C4",
    canvas = "#FFFFFF",
    .hokusai_grays
  ),
  # Bullfinch and Weeping Cherry (Uso, shidarezakura)
  blossom = c(
    ink = "#2C4254",
    blue = "#2A5471",
    paper = "#D3C8A9",
    canvas = "#FFFFFF",
    .hokusai_grays
  ),
  # Lake Suwa in Shinano Province
  lake = c(
    ink = "#3D5369",
    blue = "#416880",
    paper = "#FCE8C6",
    canvas = "#FFFFFF",
    .hokusai_grays
  )
)
