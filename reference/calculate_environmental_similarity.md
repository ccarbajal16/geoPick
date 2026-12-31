# Calculate Environmental Similarity

Calculates multivariate environmental similarity between target sites
and candidate alternative sites using various distance metrics. Supports
continuous and categorical variables with flexible weighting and
normalization options.

## Usage

``` r
calculate_environmental_similarity(
  target_values,
  candidate_values,
  categorical_vars = NULL,
  weights = NULL,
  method = "mahalanobis",
  normalize = TRUE,
  missing_method = "pairwise"
)
```

## Arguments

- target_values:

  Environmental values at target site. Can be a vector, single-row
  data.frame, or named vector.

- candidate_values:

  Environmental values at candidate sites. Matrix or data.frame with
  sites as rows and variables as columns.

- categorical_vars:

  Character vector of categorical variable names. Only used with Gower
  distance.

- weights:

  Named vector of variable importance weights. Higher values indicate
  more important variables.

- method:

  Distance metric to use:

  - "mahalanobis": Accounts for variable correlations and scaling

  - "euclidean": Simple Euclidean distance with normalization

  - "gower": Handles mixed continuous/categorical data

- normalize:

  Logical. Whether to normalize variables before distance calculation.
  Recommended for variables with different scales.

- missing_method:

  Method for handling missing values:

  - "pairwise": Use available data for each comparison

  - "listwise": Remove cases with any missing values

  - "mean": Impute missing values with variable means

  - "median": Impute missing values with variable medians

## Value

Numeric vector of similarity scores between 0 and 1, where 1 indicates
perfect similarity and 0 indicates maximum dissimilarity. Length equals
the number of candidate sites.

## Details

This function implements three main distance metrics:

**Mahalanobis Distance:** Accounts for variable correlations and
different scales. Best for continuous variables when correlations are
important. Automatically handles singular covariance matrices with
regularization.

**Euclidean Distance:** Simple geometric distance after normalization.
Fastest method, good for independent variables or when correlations are
not important.

**Gower Distance:** Designed for mixed data types (continuous and
categorical). Handles each variable type appropriately and combines them
into a single distance measure.

Variable weights allow emphasizing more important environmental factors.
The function automatically converts distances to similarity scores using
exponential transformation for intuitive interpretation.

## See also

[`normalize_environmental_data`](https://ccarbajal16.github.io/geoPick/reference/normalize_environmental_data.md)
for data preprocessing,
[`compute_mahalanobis_distance`](https://ccarbajal16.github.io/geoPick/reference/compute_mahalanobis_distance.md),
[`compute_euclidean_distance`](https://ccarbajal16.github.io/geoPick/reference/compute_euclidean_distance.md),
[`compute_gower_distance`](https://ccarbajal16.github.io/geoPick/reference/compute_gower_distance.md)
for specific distance calculations,
[`calculate_environmental_similarity_fast`](https://ccarbajal16.github.io/geoPick/reference/calculate_environmental_similarity_fast.md)
for optimized version

## Author

Carlos Carbajal

## Examples

``` r
# Basic similarity calculation
target <- c(temp = 15.5, precip = 800, elev = 1200)
candidates <- matrix(c(
  15.2, 790, 1180,
  16.1, 820, 1250,
  14.8, 780, 1150
), nrow = 3, ncol = 3, byrow = TRUE)
colnames(candidates) <- c("temp", "precip", "elev")

# Euclidean distance
similarity_eucl <- calculate_environmental_similarity(
  target_values = target,
  candidate_values = candidates,
  method = "euclidean"
)

# Mahalanobis distance with variable weights
weights <- c(temp = 2.0, precip = 1.5, elev = 1.0)
similarity_mahal <- calculate_environmental_similarity(
  target_values = target,
  candidate_values = candidates,
  weights = weights,
  method = "mahalanobis"
)
#> Warning: Singular covariance matrix detected, added regularization

# Mixed data with Gower distance
mixed_data <- data.frame(
  temp = c(15.2, 16.1, 14.8),
  precip = c(790, 820, 780),
  landcover = c("forest", "grassland", "forest"),
  soil = c("clay", "sand", "loam")
)

similarity_gower <- calculate_environmental_similarity(
  target_values = c(temp = 15.5, precip = 800, 
                   landcover = "forest", soil = "clay"),
  candidate_values = mixed_data,
  categorical_vars = c("landcover", "soil"),
  method = "gower"
)
```
