# Generate publication-quality figures for the geoPick ECSSR blog post.
#
# Run with an installed geoPick package:
#   Rscript scripts/make_figures.R
#
# Or run directly from a local geoPick checkout by setting GEOPICK_SRC_DIR:
#   GEOPICK_SRC_DIR=/path/to/geoPick Rscript scripts/make_figures.R

src_dir <- Sys.getenv("GEOPICK_SRC_DIR", unset = "")
if (nzchar(src_dir)) {
  if (!dir.exists(src_dir)) {
    stop("GEOPICK_SRC_DIR does not exist: ", src_dir)
  }
  env_pkg <- new.env(parent = globalenv())
  r_files <- sort(list.files(file.path(src_dir, "R"), pattern = "[.]R$",
                             full.names = TRUE))
  for (f in r_files) {
    sys.source(f, envir = env_pkg)
  }
  load(file.path(src_dir, "data", "environmental_data.rda"), envir = env_pkg)
  attach(env_pkg, name = "geoPick_src")
} else {
  library(geoPick)
}

library(terra)
library(ggplot2)
library(patchwork)
library(scales)
library(ragg)

# Resolve output directory relative to this script when run via Rscript --file
script_arg <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
if (length(script_arg)) {
  script_dir <- dirname(normalizePath(sub("^--file=", "", script_arg[1])))
  out_dir <- normalizePath(file.path(script_dir, "..", "figures"), mustWork = FALSE)
} else {
  out_dir <- file.path(getwd(), "figures")
}
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# Restrained, colorblind-safe editorial palette
pal <- list(
  navy    = "#1B365D",
  teal    = "#009E73",
  orange  = "#D55E00",
  sky     = "#0072B2",
  slate   = "#64748B",
  muted   = "#CBD5E1",
  faint   = "#E2E8F0",
  ink     = "#1E293B",
  bg_hold = "#FEE2E2",
  bg_buf  = "#FEF3C7"
)

theme_blog <- function(base_size = 11) {
  theme_minimal(base_size = base_size) +
    theme(
      text              = element_text(color = pal$ink),
      plot.title        = element_text(face = "bold", size = base_size + 1.5,
                                       color = pal$ink, margin = margin(b = 4)),
      plot.subtitle     = element_text(size = base_size - 1, color = pal$slate,
                                       margin = margin(b = 8)),
      plot.caption      = element_text(size = base_size - 2, color = pal$slate,
                                       hjust = 0, margin = margin(t = 8)),
      axis.title        = element_text(size = base_size - 0.5, color = pal$ink),
      axis.text         = element_text(size = base_size - 1, color = "#334155"),
      panel.grid.minor  = element_blank(),
      panel.grid.major  = element_line(color = "#E2E8F0", linewidth = 0.4),
      legend.title      = element_text(face = "bold", size = base_size - 1),
      legend.text       = element_text(size = base_size - 1.2),
      strip.text        = element_text(face = "bold", size = base_size - 0.5,
                                       color = pal$ink),
      plot.background   = element_rect(fill = "white", color = NA),
      panel.background  = element_rect(fill = "white", color = NA),
      plot.margin       = margin(10, 14, 10, 10)
    )
}

# ==============================================================================
# FIGURE 1: 1D conceptual micro-example (distribution-preservation tradeoff)
# ==============================================================================
r_1d <- terra::rast(
  nrows = 1, ncols = 9, xmin = 0, xmax = 90, ymin = 0, ymax = 10,
  crs = "EPSG:32618"
)
vals_1d <- c(0, 0.5, 0.25, 1, 0.4, 0.25, 0.6, 0.2, 0.8)
r_1d <- terra::setValues(r_1d, vals_1d)
names(r_1d) <- "elevation"

sites_1d <- data.frame(
  site_id = letters[1:9],
  x = seq(5, 85, by = 10),
  y = 5,
  value = vals_1d
)
original_1d <- sites_1d[c(1, 2, 4, 5), ]
lost_1d     <- c("e", "b")
pool_1d     <- sites_1d[c(3, 6, 7), ]

local_1d <- ecssr_design(
  original_sites = original_1d,
  inaccessible_ids = lost_1d,
  candidates = pool_1d,
  raster_data = r_1d,
  buffer_distance = 22,
  weights = c(similarity = 1, spatial = 0, accessibility = 0,
              representativeness = 0)
)
ecssr_1d <- ecssr_design(
  original_sites = original_1d,
  inaccessible_ids = lost_1d,
  candidates = pool_1d,
  raster_data = r_1d,
  buffer_distance = 22,
  weights = c(similarity = 0.6, spatial = 0, accessibility = 0,
              representativeness = 0.4)
)

row_levels <- c(
  "ECSSR\n(rep = 0.4)",
  "Local-only\n(rep = 0)",
  "Retained\n(no swaps)",
  "Original\nplan"
)

pts_1d <- rbind(
  data.frame(design = "Original\nplan",        site_id = c("a", "b", "d", "e"),
             value = c(0.00, 0.50, 1.00, 0.40),
             role = c("Retained", "Lost", "Retained", "Lost"),
             y_off = c(0, 0, 0, 0)),
  data.frame(design = "Retained\n(no swaps)",  site_id = c("a", "d", "b", "e"),
             value = c(0.00, 1.00, 0.50, 0.40),
             role = c("Retained", "Retained", "Lost", "Lost"),
             y_off = c(0, 0, 0, 0)),
  data.frame(design = "Local-only\n(rep = 0)", site_id = c("a", "d", "c", "f"),
             value = c(0.00, 1.00, 0.25, 0.25),
             role = c("Retained", "Retained", "Replacement", "Replacement"),
             y_off = c(0, 0, 0.14, -0.14)),
  data.frame(design = "ECSSR\n(rep = 0.4)",    site_id = c("a", "d", "c", "g"),
             value = c(0.00, 1.00, 0.25, 0.60),
             role = c("Retained", "Retained", "Replacement", "Replacement"),
             y_off = c(0, 0, 0, 0))
)
pts_1d$design <- factor(pts_1d$design, levels = row_levels)
pts_1d$y_num  <- as.numeric(pts_1d$design) + pts_1d$y_off

mean_lost <- mean(original_1d$value[original_1d$site_id %in% lost_1d])

# Label formatting with exact values and clean offsets to prevent collisions
pts_1d$label <- sprintf("%s (%.2f)", pts_1d$site_id, pts_1d$value)
pts_1d$x_lab <- pts_1d$value
pts_1d$x_lab[pts_1d$site_id == "e"] <- 0.375
pts_1d$x_lab[pts_1d$site_id == "b"] <- 0.525
pts_1d$y_lab <- pts_1d$y_num + ifelse(pts_1d$y_off < 0, -0.28, 0.30)

p1a <- ggplot() +
  geom_vline(xintercept = mean_lost, linetype = "dashed", color = pal$orange,
             linewidth = 0.55, alpha = 0.75) +
  annotate("label", x = mean_lost, y = 4.56,
           label = "Mean of lost sites (0.45)", size = 2.9,
           color = pal$orange, fontface = "italic",
           fill = "white", linewidth = 0, label.padding = unit(0.12, "lines")) +
  geom_segment(
    data = data.frame(y = 1:4),
    aes(x = 0, xend = 1, y = y, yend = y),
    color = pal$faint, linewidth = 1.0
  ) +
  geom_point(
    data = pts_1d,
    aes(x = value, y = y_num, color = role, shape = role, fill = role),
    size = 3.6, stroke = 1.1
  ) +
  geom_text(
    data = pts_1d,
    aes(x = x_lab, y = y_lab, label = label, color = role),
    size = 2.85, fontface = "bold", show.legend = FALSE
  ) +
  annotate("label", x = 0.73, y = 2.38,
           label = "Stacked at 0.25\n(sim 0.85 beats 0.80)",
           size = 2.6, color = pal$slate, fill = "#F8FAFC",
           linewidth = 0.25, label.padding = unit(0.24, "lines")) +
  annotate("label", x = 0.78, y = 1.38,
           label = "g balances c\nacross lost mean",
           size = 2.6, color = pal$teal, fill = "#F0FDF4",
           linewidth = 0.25, label.padding = unit(0.24, "lines")) +
  scale_color_manual(
    name = "Site role",
    values = c("Retained" = pal$navy, "Lost" = pal$orange, "Replacement" = pal$teal)
  ) +
  scale_fill_manual(
    name = "Site role",
    values = c("Retained" = pal$navy, "Lost" = "white", "Replacement" = pal$teal)
  ) +
  scale_shape_manual(
    name = "Site role",
    values = c("Retained" = 21, "Lost" = 4, "Replacement" = 24)
  ) +
  scale_y_continuous(breaks = 1:4, labels = row_levels, limits = c(0.48, 4.78)) +
  scale_x_continuous(breaks = seq(0, 1, 0.2), limits = c(-0.08, 1.12)) +
  labs(
    title = "A. Covariate-space site positions",
    subtitle = "Sites b (0.50) and e (0.40) are lost; b has only one option (c = 0.25)",
    x = "Scaled environmental value (0 to 1)",
    y = NULL
  ) +
  theme_blog(11) +
  theme(
    panel.grid.major.y = element_blank(),
    legend.position = "bottom"
  )

energy_1d <- data.frame(
  design = factor(
    c("ECSSR\n(rep = 0.4)", "Local-only\n(rep = 0)",
      "Retained\n(no swaps)", "Original\nplan"),
    levels = row_levels
  ),
  energy = c(
    ecssr_1d$diagnostics$energy[3],
    local_1d$diagnostics$energy[3],
    ecssr_1d$diagnostics$energy[2],
    ecssr_1d$diagnostics$energy[1]
  ),
  bar_fill = c("ECSSR", "Local", "Retained", "Original")
)
energy_1d$lab <- ifelse(
  energy_1d$bar_fill == "ECSSR",
  sprintf("%.5f\n(-64.3%% vs local)", energy_1d$energy),
  sprintf("%.5f", energy_1d$energy)
)

p1b <- ggplot(energy_1d, aes(x = energy, y = design, fill = bar_fill)) +
  geom_col(width = 0.56, show.legend = FALSE) +
  geom_text(aes(label = lab), hjust = -0.08, size = 3.0,
            color = pal$ink, fontface = "bold", lineheight = 0.95) +
  scale_fill_manual(values = c(
    "Original" = pal$navy,
    "Retained" = pal$slate,
    "Local"    = pal$sky,
    "ECSSR"    = pal$teal
  )) +
  scale_x_continuous(limits = c(0, 0.148), breaks = seq(0, 0.12, 0.03),
                     expand = expansion(mult = c(0, 0))) +
  labs(
    title = "B. Full-design energy discrepancy",
    subtitle = "Lower is closer to original (0 = identical)",
    x = "Empirical energy discrepancy vs. original plan",
    y = NULL
  ) +
  theme_blog(11) +
  theme(
    panel.grid.major.y = element_blank(),
    axis.text.y = element_blank()
  )

fig1 <- (p1a + p1b + plot_layout(widths = c(1.65, 1))) +
  plot_annotation(
    title = "Why Distribution Preservation Changes a Replacement Choice (1D Example)",
    subtitle = "Accepting a small local similarity drop (0.85 -> 0.80) cuts full-design energy by 72.2% vs. retained and 64.3% vs. local-only",
    caption = "Source: geoPick test suite (tests/testthat/test-ecssr.R), reproduced via scripts/make_figures.R.",
    theme = theme(
      plot.title    = element_text(face = "bold", size = 13.5, color = pal$ink),
      plot.subtitle = element_text(size = 10.5, color = pal$slate, margin = margin(b = 6)),
      plot.caption  = element_text(size = 8.5, color = pal$slate, hjust = 0)
    )
  )

ragg::agg_png(file.path(out_dir, "fig1-1d-distribution-tradeoff.png"),
              width = 10.8, height = 4.6, units = "in", res = 300)
print(fig1)
dev.off()

# ==============================================================================
# Shared setup for Figures 3 and 4 (vignettes/ecssr.Rmd five-block setup)
# ==============================================================================
grid <- as.data.frame(environmental_data)
variables <- c("temperature", "precipitation", "elevation", "slope")
env <- terra::rast(grid[c("x", "y", variables)], type = "xyz", crs = "EPSG:3857")

ix <- match(grid$x, sort(unique(grid$x))) - 1L
iy <- match(grid$y, sort(unique(grid$y))) - 1L
on_grid <- ix %% 4 == 0 & iy %% 4 == 0
planned <- ix %% 12 == 0 & iy %% 12 == 0
locations <- data.frame(site_id = seq_len(nrow(grid)), x = grid$x, y = grid$y)
measured <- function(rows) {
  data.frame(locations[rows, ], response = grid$soil_ph[rows])
}

split_region <- function(block) {
  left <- (block - 1) * 120
  right <- block * 120
  test <- on_grid & grid$x >= left & grid$x < right
  train <- on_grid & (grid$x < left - 30 | grid$x >= right + 30)
  original <- which(train & planned)
  cutoff <- quantile(grid$slope[original], 0.8)
  lost <- original[grid$slope[original] > cutoff]
  pool <- which(train & !planned & grid$slope <= cutoff)
  list(original = original, lost = lost, pool = pool, test = which(test),
       cutoff = as.numeric(cutoff), left = left, right = right)
}

plan <- function(s, representation) {
  ecssr_design(
    original_sites = locations[s$original, ],
    inaccessible_ids = locations$site_id[s$lost],
    candidates = locations[s$pool, ],
    raster_data = env,
    buffer_distance = 80,
    min_distance = 15,
    min_similarity = 0.6,
    weights = c(similarity = 0.4, spatial = 0.2, accessibility = 0,
                representativeness = representation)
  )
}

# ==============================================================================
# FIGURE 3: Block 1 adaptation in geographic space and covariate space
# ==============================================================================
s1 <- split_region(1)
design1 <- plan(s1, 0.4)

lost_idx <- match(design1$assignments$original_id, locations$site_id)
rep_idx  <- match(design1$assignments$replacement_id, locations$site_id)

arrows_df <- data.frame(
  x0 = grid$x[lost_idx],
  y0 = grid$y[lost_idx],
  x1 = grid$x[rep_idx],
  y1 = grid$y[rep_idx],
  elev0  = grid$elevation[lost_idx],
  slope0 = grid$slope[lost_idx],
  elev1  = grid$elevation[rep_idx],
  slope1 = grid$slope[rep_idx]
)

pts_b1 <- rbind(
  data.frame(grid[s1$pool, c("x", "y", "elevation", "slope")],
             role = "Candidate pool (n = 492)"),
  data.frame(grid[s1$test, c("x", "y", "elevation", "slope")],
             role = "Spatial holdout (n = 180)"),
  data.frame(grid[setdiff(s1$original, s1$lost), c("x", "y", "elevation", "slope")],
             role = "Retained original (n = 56)"),
  data.frame(grid[s1$lost, c("x", "y", "elevation", "slope")],
             role = "Inaccessible site (n = 14)"),
  data.frame(grid[rep_idx, c("x", "y", "elevation", "slope")],
             role = "ECSSR replacement (n = 14)")
)
role_order <- c(
  "Candidate pool (n = 492)",
  "Spatial holdout (n = 180)",
  "Retained original (n = 56)",
  "Inaccessible site (n = 14)",
  "ECSSR replacement (n = 14)"
)
pts_b1$role <- factor(pts_b1$role, levels = role_order)

p3a <- ggplot() +
  geom_raster(data = grid, aes(x = x, y = y, fill = elevation), alpha = 0.65) +
  scale_fill_gradient(
    name = "Elevation (m)",
    low = "#F1F5F9", high = "#64748B",
    guide = guide_colorbar(
      title.position = "top", barwidth = unit(4.0, "cm"),
      barheight = unit(0.28, "cm"), order = 2
    )
  ) +
  annotate("rect", xmin = 0, xmax = 120, ymin = 0, ymax = 600,
           fill = "#FCA5A5", alpha = 0.16, color = pal$orange,
           linewidth = 0.45, linetype = "solid") +
  annotate("rect", xmin = 120, xmax = 150, ymin = 0, ymax = 600,
           fill = "#FDE68A", alpha = 0.30, color = "#B45309",
           linewidth = 0.35, linetype = "dashed") +
  annotate("text", x = 58, y = 614, label = "Holdout",
           size = 2.65, fontface = "bold", color = "#9A3412", vjust = 0) +
  annotate("text", x = 135, y = 614, label = "30 m\ngap",
           size = 2.15, fontface = "italic", color = "#92400E", vjust = 0, lineheight = 0.85) +
  geom_point(
    data = subset(pts_b1, role == "Candidate pool (n = 492)"),
    aes(x = x, y = y, color = role, shape = role),
    size = 1.0, alpha = 0.65
  ) +
  geom_point(
    data = subset(pts_b1, role == "Spatial holdout (n = 180)"),
    aes(x = x, y = y, color = role, shape = role),
    size = 1.4, alpha = 0.85
  ) +
  geom_segment(
    data = arrows_df,
    aes(x = x0, y = y0, xend = x1, yend = y1),
    arrow = arrow(length = unit(0.14, "cm"), type = "closed"),
    color = pal$ink, linewidth = 0.45, alpha = 0.85
  ) +
  geom_point(
    data = subset(pts_b1, role %in% c("Retained original (n = 56)",
                                      "Inaccessible site (n = 14)",
                                      "ECSSR replacement (n = 14)")),
    aes(x = x, y = y, color = role, shape = role),
    size = 2.6, stroke = 0.9
  ) +
  scale_color_manual(
    name = NULL,
    values = c(
      "Candidate pool (n = 492)"   = "#475569",
      "Spatial holdout (n = 180)"  = "#9A3412",
      "Retained original (n = 56)" = pal$navy,
      "Inaccessible site (n = 14)" = pal$orange,
      "ECSSR replacement (n = 14)" = pal$teal
    ),
    guide = guide_legend(nrow = 2, order = 1, override.aes = list(size = 2.8, alpha = 1))
  ) +
  scale_shape_manual(
    name = NULL,
    values = c(
      "Candidate pool (n = 492)"   = 16,
      "Spatial holdout (n = 180)"  = 15,
      "Retained original (n = 56)" = 16,
      "Inaccessible site (n = 14)" = 4,
      "ECSSR replacement (n = 14)" = 17
    ),
    guide = guide_legend(nrow = 2, order = 1)
  ) +
  coord_equal(xlim = c(0, 600), ylim = c(0, 600), expand = FALSE, clip = "off") +
  labs(
    title = "A. Geographic space (Block 1)",
    subtitle = "Arrows connect each inaccessible site to its assigned reserve",
    x = "X coordinate (m, EPSG:3857)",
    y = "Y coordinate (m, EPSG:3857)"
  ) +
  theme_blog(10.5) +
  theme(
    plot.subtitle = element_text(size = 9.5, color = pal$slate, margin = margin(b = 26)),
    legend.position = "bottom",
    legend.box = "horizontal",
    legend.box.just = "center",
    legend.spacing.x = unit(0.6, "cm")
  )

p3b <- ggplot() +
  geom_hline(yintercept = s1$cutoff, linetype = "dashed",
             color = pal$orange, linewidth = 0.65) +
  annotate("label", x = -55, y = s1$cutoff + 1.0,
           label = sprintf("80th-percentile slope cutoff (%.2f)", s1$cutoff),
           hjust = 0, vjust = 0, size = 2.85, color = pal$orange,
           fontface = "italic", fill = "white", linewidth = 0,
           label.padding = unit(0.15, "lines")) +
  geom_point(
    data = subset(pts_b1, role == "Candidate pool (n = 492)"),
    aes(x = elevation, y = slope, color = role, shape = role),
    size = 1.1, alpha = 0.45
  ) +
  geom_segment(
    data = arrows_df,
    aes(x = elev0, y = slope0, xend = elev1, yend = slope1),
    arrow = arrow(length = unit(0.14, "cm"), type = "closed"),
    color = pal$ink, linewidth = 0.4, alpha = 0.7
  ) +
  geom_point(
    data = subset(pts_b1, role %in% c("Retained original (n = 56)",
                                      "Inaccessible site (n = 14)",
                                      "ECSSR replacement (n = 14)")),
    aes(x = elevation, y = slope, color = role, shape = role),
    size = 2.6, stroke = 0.9
  ) +
  scale_color_manual(
    name = NULL,
    values = c(
      "Candidate pool (n = 492)"   = "#64748B",
      "Spatial holdout (n = 180)"  = "#9A3412",
      "Retained original (n = 56)" = pal$navy,
      "Inaccessible site (n = 14)" = pal$orange,
      "ECSSR replacement (n = 14)" = pal$teal
    ),
    guide = "none"
  ) +
  scale_shape_manual(
    name = NULL,
    values = c(
      "Candidate pool (n = 492)"   = 16,
      "Spatial holdout (n = 180)"  = 15,
      "Retained original (n = 56)" = 16,
      "Inaccessible site (n = 14)" = 4,
      "ECSSR replacement (n = 14)" = 17
    ),
    guide = "none"
  ) +
  labs(
    title = "B. Covariate space (Elevation vs. Slope)",
    subtitle = "Replacements stay below the slope cutoff while matching lost terrain",
    x = "Elevation (m)",
    y = "Slope"
  ) +
  theme_blog(10.5)

fig3 <- (p3a + p3b + plot_layout(widths = c(1.05, 1.15), guides = "collect")) &
  theme(legend.position = "bottom", legend.box = "horizontal")
fig3 <- fig3 +
  plot_annotation(
    title = "ECSSR Adaptation in Block 1: Geographic and Environmental Views",
    subtitle = sprintf(
      "All 14 inaccessible sites resolved (n = 56 -> 70); environmental energy drops from %.5f (retained) to %.5f (adapted)",
      design1$diagnostics$energy[2], design1$diagnostics$energy[3]
    ),
    caption = "Source: built-in geoPick environmental_data grid (vignettes/ecssr.Rmd setup), reproduced via scripts/make_figures.R.",
    theme = theme(
      plot.title    = element_text(face = "bold", size = 13.5, color = pal$ink),
      plot.subtitle = element_text(size = 10.2, color = pal$slate, margin = margin(b = 6)),
      plot.caption  = element_text(size = 8.5, color = pal$slate, hjust = 0)
    )
  )

ragg::agg_png(file.path(out_dir, "fig3-block1-spatial-adaptation.png"),
              width = 11.4, height = 5.9, units = "in", res = 300)
print(fig3)
dev.off()

# ==============================================================================
# FIGURE 4: Five-block spatial holdout benchmark (ECSSR vs. local-only)
# ==============================================================================
evaluate <- function(s, design) {
  validate_ecssr(
    design = design,
    observations = measured(c(s$original, s$pool)),
    holdout = measured(s$test),
    raster_data = env,
    min_separation = 30
  )
}

compare_block <- function(block) {
  s <- split_region(block)
  local_val <- evaluate(s, plan(s, 0))
  full_val  <- evaluate(s, plan(s, 0.4))
  baseline  <- subset(local_val$metrics, design == "adapted")
  baseline$design <- "local"
  results <- rbind(full_val$metrics, baseline)
  stopifnot(all(results$status == "ok"))
  data.frame(block = block, results, row.names = NULL)
}

folds <- do.call(rbind, lapply(1:5, compare_block))

summary_df <- do.call(rbind, lapply(split(folds, folds$design), function(d) {
  data.frame(
    design = d$design[1],
    mean_energy = mean(d$energy),
    rmse = sqrt(weighted.mean(d$rmse^2, d$n_test)),
    mae = weighted.mean(d$mae, d$n_test)
  )
}))

design_labels <- c(
  "retained" = "Retained (n = 57.6)",
  "local"    = "Local-only, rep = 0 (n = 72)",
  "adapted"  = "ECSSR, rep = 0.4 (n = 72)",
  "original" = "Original ref. (n = 72)"
)
summary_df$label <- factor(
  design_labels[summary_df$design],
  levels = unname(design_labels)
)

p4a_top <- ggplot(summary_df, aes(x = mean_energy, y = label, fill = design)) +
  geom_col(width = 0.56, show.legend = FALSE) +
  geom_text(aes(label = sprintf("%.5f", mean_energy)),
            hjust = -0.1, size = 3.0, fontface = "bold", color = pal$ink) +
  scale_fill_manual(values = c(
    "original" = pal$navy, "adapted" = pal$teal,
    "local" = pal$sky, "retained" = pal$slate
  )) +
  scale_x_continuous(limits = c(0, 0.0118), breaks = seq(0, 0.010, 0.0025),
                     expand = expansion(mult = c(0, 0))) +
  labs(
    title = "A. Pooled 5-block summary: energy and RMSE",
    subtitle = "Mean environmental energy discrepancy (lower is closer)",
    x = "Mean energy discrepancy",
    y = NULL
  ) +
  theme_blog(10.5) +
  theme(panel.grid.major.y = element_blank())

p4a_bot <- ggplot(summary_df, aes(x = rmse, y = label, color = design)) +
  geom_segment(aes(x = 0.304, xend = rmse, y = label, yend = label),
               linewidth = 1.0, alpha = 0.35, show.legend = FALSE) +
  geom_point(size = 3.8, show.legend = FALSE) +
  geom_text(aes(label = sprintf("%.5f", rmse)),
            hjust = -0.22, size = 3.0, fontface = "bold", color = pal$ink) +
  scale_color_manual(values = c(
    "original" = pal$navy, "adapted" = pal$teal,
    "local" = pal$sky, "retained" = pal$slate
  )) +
  scale_x_continuous(limits = c(0.304, 0.3135), breaks = seq(0.304, 0.312, 0.002)) +
  labs(
    subtitle = "Pooled holdout RMSE (zoomed axis; lower is better)",
    x = "Pooled RMSE (soil pH units)",
    y = NULL
  ) +
  theme_blog(10.5) +
  theme(panel.grid.major.y = element_blank())

paired <- merge(
  subset(folds, design == "adapted"),
  subset(folds, design == "local"),
  by = "block",
  suffixes = c("_ecssr", "_local")
)
paired$delta_rmse <- paired$rmse_ecssr - paired$rmse_local
paired$outcome <- ifelse(paired$delta_rmse < 0, "ECSSR lower", "Tied")
paired$block_lab <- factor(paste("Block", paired$block),
                           levels = rev(paste("Block", 1:5)))
paired$dlab <- ifelse(
  paired$delta_rmse < 0,
  sprintf("%.5f", paired$delta_rmse),
  "0.00000 (tied)"
)

p4b <- ggplot(paired, aes(x = delta_rmse, y = block_lab, color = outcome)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = pal$slate, linewidth = 0.65) +
  geom_segment(aes(x = 0, xend = delta_rmse, y = block_lab, yend = block_lab),
               linewidth = 1.6, show.legend = FALSE) +
  geom_point(size = 4.0) +
  geom_text(
    aes(label = dlab,
        hjust = ifelse(delta_rmse < 0, 1.18, -0.14)),
    size = 3.0, fontface = "bold", show.legend = FALSE
  ) +
  scale_color_manual(
    name = "Comparison",
    values = c("ECSSR lower" = pal$teal, "Tied" = pal$slate)
  ) +
  scale_x_continuous(limits = c(-0.0033, 0.0014),
                     breaks = seq(-0.003, 0.001, 0.001)) +
  labs(
    title = "B. Paired RMSE change (ECSSR - Local)",
    subtitle = "Negative values favor ECSSR (2 blocks lower, 3 tied)",
    x = expression(Delta * " RMSE (soil pH units)"),
    y = NULL
  ) +
  theme_blog(10.5) +
  theme(
    panel.grid.major.y = element_blank(),
    legend.position = "bottom"
  )

fig4 <- ((p4a_top / p4a_bot) | p4b) +
  plot_layout(widths = c(1.18, 1)) +
  plot_annotation(
    title = "Five-Block Spatial Holdout Benchmark: ECSSR vs. Matched Local-Only Baseline",
    subtitle = "Rebuilding both designs inside each training strip avoids holdout leakage; gains in energy do not guarantee large RMSE drops",
    caption = "Source: geoPick environmental_data (5 contiguous strips, 30 m buffer gap, OLS via validate_ecssr()). Lower energy alone is not proof of better prediction.",
    theme = theme(
      plot.title    = element_text(face = "bold", size = 13.5, color = pal$ink),
      plot.subtitle = element_text(size = 10.2, color = pal$slate, margin = margin(b = 6)),
      plot.caption  = element_text(size = 8.5, color = pal$slate, hjust = 0)
    )
  )

ragg::agg_png(file.path(out_dir, "fig4-five-block-benchmark.png"),
              width = 11.6, height = 5.7, units = "in", res = 300)
print(fig4)
dev.off()

cat("Saved figures to:", out_dir, "\n")
print(list.files(out_dir, pattern = "[.]png$", full.names = FALSE))
