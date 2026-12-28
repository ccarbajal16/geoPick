# Compile optimization results from all processed sites

Compile optimization results from all processed sites

## Usage

``` r
compile_optimization_results(
  all_results,
  processing_errors,
  inaccessible_sites,
  config,
  start_time,
  progress_summary
)
```

## Arguments

- all_results:

  List of results from individual sites

- processing_errors:

  List of processing errors

- inaccessible_sites:

  Original inaccessible sites data

- config:

  Optimization configuration

- start_time:

  Processing start time

- progress_summary:

  Progress tracking summary

## Value

Compiled selection_results object
