# Calculate comprehensive similarity statistics

Calculate comprehensive similarity statistics

## Usage

``` r
calculate_similarity_statistics(
  similarity_scores,
  original_sites = NULL,
  alternative_sites = NULL,
  environmental_data = NULL,
  confidence_level = 0.95
)
```

## Arguments

- similarity_scores:

  Numeric vector of similarity scores (0-1 scale)

- original_sites:

  Data frame with original site coordinates and values

- alternative_sites:

  Data frame with alternative site coordinates and values

- environmental_data:

  Environmental raster data or data frame

- confidence_level:

  Confidence level for intervals (default 0.95)

## Value

List with comprehensive similarity statistics
