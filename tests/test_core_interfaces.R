# Test Core Interfaces
# ============================================================================

# Source all R files
source_files <- list.files("R", pattern = "\\.R$", full.names = TRUE)
for (file in source_files) {
  source(file)
}

# Also source the original alternative_sites.R for backward compatibility
source("alternative_sites.R")

cat("Testing core interfaces...\n")

# Test 1: Configuration creation and validation
cat("1. Testing configuration creation...\n")
config <- create_optimization_config()
print(config)
validate.optimization_config(config)
cat("✓ Configuration creation and validation successful\n\n")

# Test 2: Site data creation
cat("2. Testing site data creation...\n")
coords <- data.frame(x = c(100, 200, 300), y = c(100, 200, 300))
env_values <- data.frame(temp = c(15, 18, 20), precip = c(800, 900, 1000))
metadata <- list(crs = "EPSG:4326", buffer_distance = 250)

site_data <- create_site_data(coords, env_values, metadata)
print(site_data)
summary(site_data)
cat("✓ Site data creation successful\n\n")

# Test 3: Selection results creation
cat("3. Testing selection results creation...\n")
alt_sites <- data.frame(
  x = c(105, 205), y = c(105, 205),
  similarity_score = c(0.85, 0.92),
  spatial_score = c(0.78, 0.88),
  composite_score = c(0.82, 0.90),
  original_site_id = c(1, 2)
)

quality_metrics <- list(
  similarity_stats = list(mean = 0.885, median = 0.885, sd = 0.049),
  spatial_metrics = list(mean_distance = 150, clustering_index = 0.75),
  success_rate = 0.67
)

diagnostics <- list(
  failed_sites = data.frame(site_id = 3, failure_reason = "No candidates"),
  algorithm_parameters = list(method = "mahalanobis")
)

processing_info <- list(
  processing_time = 2.5,
  start_time = Sys.time(),
  end_time = Sys.time()
)

results <- create_selection_results(alt_sites, quality_metrics, diagnostics, processing_info)
print(results)
summary(results)
cat("✓ Selection results creation successful\n\n")

# Test 4: Check that placeholder functions exist and throw appropriate errors
cat("4. Testing placeholder function interfaces...\n")

test_placeholder <- function(func_name, func_call) {
  tryCatch({
    eval(func_call)
    cat("✗ Function", func_name, "should throw an error but didn't\n")
  }, error = function(e) {
    if (grepl("will be implemented in task", e$message)) {
      cat("✓ Function", func_name, "correctly indicates future implementation\n")
    } else {
      cat("✗ Function", func_name, "threw unexpected error:", e$message, "\n")
    }
  })
}

# Test similarity functions
test_placeholder("calculate_environmental_similarity", 
                quote(calculate_environmental_similarity(c(1,2), matrix(1:4, 2, 2))))

test_placeholder("normalize_environmental_data", 
                quote(normalize_environmental_data(data.frame(x=1:3))))

# Test spatial functions  
test_placeholder("optimize_spatial_selection", 
                quote(optimize_spatial_selection(data.frame(x=1:3, y=1:3))))

# Test decision functions
test_placeholder("multi_criteria_selection", 
                quote(multi_criteria_selection(c(0.8, 0.9), c(0.7, 0.8))))

# Test evaluation functions
test_placeholder("evaluate_selection_quality", 
                quote(evaluate_selection_quality(coords, coords, NULL, NULL)))

cat("\n✓ All core interfaces created successfully!\n")
cat("✓ Project structure established with modular components\n")
cat("✓ S3 classes and methods implemented\n")
cat("✓ System boundaries defined through main interface\n")