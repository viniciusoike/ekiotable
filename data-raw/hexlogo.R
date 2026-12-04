library(ggplot2)
library(grid)

colors <- list(
  paper = "#FCE8C6",
  ink = "#204D6D",
  waves = c("#9DB4C0", "#6E8FA3", "#416880", "#2C4254", "#204D6D"),
  foam = "#EFEADE"
)


# Hexagon -----------------------------------------------------------------

angles <- seq(90, 390, by = 60)[1:6] * pi / 180
hex <- data.frame(x = cos(angles), y = sin(angles))

# Waves -------------------------------------------------------------------

# Each wave band is a ribbon from the bottom of the plot up to a sine crest.
# The crest lines double as table row rules.
x <- seq(-1.1, 1.1, length.out = 400)
bands <- 5
waves <- do.call(
  rbind,
  lapply(seq_len(bands), \(i) {
    base <- -0.12 - (i - 1) * 0.17
    data.frame(
      x = x,
      ymax = base + 0.045 * sin(x * 7 + i * 1.3),
      band = i,
      fill = colors$waves[i]
    )
  })
)

# Table -------------------------------------------------------------------

# A mini booktabs table: thick top rule, title, thin mid rule, two rows of
# right-aligned figures. The first wave crest acts as the bottom rule.
figures <- expand.grid(col = 1:3, row = 1:2) |>
  transform(
    x = c(-0.06, 0.29, 0.62)[col],
    y = c(0.145, 0.03)[row],
    label = c("12.4", "8.91", "103", "7.06", "45.2", "86.7"),
    color = c(rep(colors$waves[3], 4), "#CF7126", colors$waves[3])
  )

p <- ggplot() +
  geom_ribbon(
    data = waves,
    aes(x, ymin = -1.2, ymax = ymax, group = band, fill = fill)
  ) +
  geom_line(
    data = waves,
    aes(x, ymax, group = band),
    color = colors$foam,
    linewidth = 1.6
  ) +
  annotate(
    "segment",
    x = -0.62,
    xend = 0.62,
    y = 0.555,
    yend = 0.555,
    color = colors$ink,
    linewidth = 2.6
  ) +
  annotate(
    "segment",
    x = -0.62,
    xend = 0.62,
    y = 0.25,
    yend = 0.25,
    color = colors$ink,
    linewidth = 0.9
  ) +
  annotate(
    "text",
    x = 0,
    y = 0.40,
    label = "ekiotable",
    family = "Inter 24pt",
    fontface = "bold",
    size = 13,
    color = colors$ink
  ) +
  geom_segment(
    data = figures[figures$col == 1, ],
    aes(x = -0.6, xend = c(-0.42, -0.47), y = y, yend = y),
    color = colors$waves[1],
    linewidth = 2.4,
    lineend = "round"
  ) +
  geom_text(
    data = figures,
    aes(x, y, label = label, color = color),
    hjust = 1,
    family = "Inter 24pt",
    size = 5.6
  ) +
  scale_color_identity() +
  scale_fill_identity() +
  coord_fixed(xlim = c(-1, 1), ylim = c(-1, 1), expand = FALSE) +
  theme_void() +
  theme(
    plot.background = element_rect(fill = colors$paper, color = NA),
    plot.margin = margin(0, 0, 0, 0)
  )

# Render ------------------------------------------------------------------

# Draw the plot masked to the hexagon, then the border on top. Masks need
# R >= 4.1 and a device that supports them (ragg does).

hex_grob <- \(...) {
  polygonGrob(
    x = unit(0.5 + hex$x / 2, "npc"),
    y = unit(0.5 + hex$y / 2, "npc"),
    ...
  )
}

out <- here::here("man", "figures", "logo.png")

ragg::agg_png(
  out,
  width = 518,
  height = 600,
  res = 144,
  background = "transparent"
)
pushViewport(viewport(
  width = unit(290, "points"),
  height = unit(290, "points")
))
pushViewport(viewport(mask = hex_grob(gp = gpar(fill = "black"))))
grid.draw(ggplotGrob(p))
popViewport()
grid.draw(hex_grob(gp = gpar(fill = NA, col = colors$ink, lwd = 8)))
popViewport()
dev.off()
