# Reproducible ECSSR walkthrough for the geoPick blog post
#
# Run with an installed geoPick package:
#   Rscript scripts/run_ecssr_walkthrough.R
#
# Or run directly from a local geoPick checkout by setting GEOPICK_SRC_DIR:
#   GEOPICK_SRC_DIR=/path/to/geoPick Rscript scripts/run_ecssr_walkthrough.R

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

cat("=================================================================\n")
cat("1. 1D conceptual micro-example (from tests/testthat/test-ecssr.R)\n")
cat("=================================================================\n")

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
  value = vals_1d,
  response = 3 + 2 * vals_1d
)

original_1d <- sites_1d[c(1, 2, 4, 5), ]  # a, b, d, e
lost_1d <- c("e", "b")
pool_1d <- sites_1d[c(3, 6, 7), ]         # c, f, g
test_1d <- sites_1d[8:9, ]                # h, i

cat("\nOriginal sites:\n")
print(original_1d[, c("site_id", "x", "value")])
cat("\nCandidate pool:\n")
print(pool_1d[, c("site_id", "x", "value")])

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

cat("\nLocal-only adapted site IDs:", paste(local_1d$adapted$site_id, collapse = ", "), "\n")
cat("Local-only assignments:\n")
print(local_1d$assignments)
cat("Local-only diagnostics:\n")
print(local_1d$diagnostics)

cat("\nECSSR adapted site IDs:", paste(ecssr_1d$adapted$site_id, collapse = ", "), "\n")
cat("ECSSR assignments:\n")
print(ecssr_1d$assignments)
cat("ECSSR diagnostics:\n")
print(ecssr_1d$diagnostics)

cat("\nCheck relation 1 - representativeness[row e] == E_full * (4 / 2):\n")
cat("  1 - representativeness[1] =", 1 - ecssr_1d$assignments$representativeness[1], "\n")
cat("  E_full * 4 / 2            =", ecssr_1d$diagnostics$energy[3] * 4 / 2, "\n")

cat("\n=================================================================\n")
cat("2. Block 1 walkthrough on environmental_data (vignettes/ecssr.Rmd)\n")
cat("=================================================================\n")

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
  list(original = original, lost = lost, pool = pool, test = which(test))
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
    weights = c(
      similarity = 0.4,
      spatial = 0.2,
      accessibility = 0,
      representativeness = representation
    )
  )
}

s1 <- split_region(1)
cat("\nBlock 1 counts: original =", length(s1$original),
    "| lost =", length(s1$lost),
    "| retained =", length(s1$original) - length(s1$lost),
    "| pool =", length(s1$pool),
    "| test =", length(s1$test), "\n")

design1 <- plan(s1, 0.4)
cat("\nhead(design1$assignments):\n")
print(head(design1$assignments))

unresolved1 <- subset(design1$assignments, status == "unresolved",
                      select = c(original_id, reason))
cat("\nUnresolved sites in Block 1:", nrow(unresolved1), "\n")

cat("\ndesign1$diagnostics:\n")
print(design1$diagnostics)

cat("\n--- 2a. Retrospective validation (original + pool measured) ---\n")
val_retro <- validate_ecssr(
  design = design1,
  observations = measured(c(s1$original, s1$pool)),
  holdout = measured(s1$test),
  raster_data = env,
  min_separation = 30
)
print(val_retro$metrics)

cat("\n--- 2b. Field-campaign validation (inaccessible sites omitted) ---\n")
field_rows <- c(setdiff(s1$original, s1$lost), s1$pool)
val_field <- validate_ecssr(
  design = design1,
  observations = measured(field_rows),
  holdout = measured(s1$test),
  raster_data = env,
  min_separation = 30
)
print(val_field$metrics)

cat("\n=================================================================\n")
cat("3. Five-block spatial holdout benchmark (ECSSR vs. local-only)\n")
cat("=================================================================\n")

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
  full_val <- evaluate(s, plan(s, 0.4))
  baseline <- subset(local_val$metrics, design == "adapted")
  baseline$design <- "local"
  results <- rbind(full_val$metrics, baseline)
  stopifnot(all(results$status == "ok"))
  data.frame(block = block, results, row.names = NULL)
}

folds <- do.call(rbind, lapply(1:5, compare_block))

summary_table <- do.call(rbind, lapply(split(folds, folds$design), function(d) {
  data.frame(
    mean_train_size = mean(d$n),
    mean_energy = mean(d$energy),
    rmse = sqrt(weighted.mean(d$rmse^2, d$n_test)),
    mae = weighted.mean(d$mae, d$n_test)
  )
}))

cat("\nPooled summary table (rounded to 5 decimals):\n")
print(round(summary_table, 5))

paired <- merge(
  subset(folds, design == "adapted"),
  subset(folds, design == "local"),
  by = "block",
  suffixes = c("_ecssr", "_local")
)

paired_out <- with(paired, data.frame(
  block,
  n_ecssr,
  n_local,
  energy_ecssr = round(energy_ecssr, 6),
  energy_local = round(energy_local, 6),
  delta_energy = round(energy_ecssr - energy_local, 6),
  rmse_ecssr = round(rmse_ecssr, 6),
  rmse_local = round(rmse_local, 6),
  delta_rmse = round(rmse_ecssr - rmse_local, 6)
))

cat("\nPaired block-by-block comparison:\n")
print(paired_out)

cat("\nBlocks with lower RMSE under ECSSR:", sum(paired$rmse_ecssr < paired$rmse_local), "\n")
cat("Blocks tied in RMSE:               ", sum(paired$rmse_ecssr == paired$rmse_local), "\n")
cat("Blocks with higher RMSE under ECSSR:", sum(paired$rmse_ecssr > paired$rmse_local), "\n")
cat("Blocks with lower energy (ECSSR):  ", sum(paired$energy_ecssr < paired$energy_local), "\n")
cat("Blocks tied in energy:             ", sum(paired$energy_ecssr == paired$energy_local), "\n")
