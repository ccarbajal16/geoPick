# Create standardized output format with all quality metrics

This function creates a comprehensive, standardized output format that
includes all quality metrics, diagnostics, and metadata required for
integration with existing workflows.

## Usage

``` r
create_standardized_output(
  results,
  validation_results = NULL,
  output_format = "standard",
  include_metadata = TRUE
)
```

## Arguments

- results:

  selection_results object from optimization

- validation_results:

  validation_results object (optional)

- output_format:

  Character: "standard", "detailed", or "legacy"

- include_metadata:

  Logical: include processing metadata

## Value

List with standardized output format
