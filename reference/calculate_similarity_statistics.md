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

## Examples

``` r
calculate_similarity_statistics(c(0.92, 0.85, 0.78, 0.95, 0.81))
#> Similarity Statistics Summary
#> =============================
#> Basic Statistics:
#>   Count: 5 
#>   Mean: 0.862 
#>   Median: 0.85 
#>   SD: 0.072 
#>   Range: 0.78 - 0.95 
#> 
#> Quality Assessment:
#>   Overall Quality: good 
#>   Quality Score: 4 /5
#> 
#> Confidence Intervals (95%):
#>   Mean: 0.773 - 0.951 
```
