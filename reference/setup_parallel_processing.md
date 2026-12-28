# Setup parallel processing for large datasets

Setup parallel processing for large datasets

## Usage

``` r
setup_parallel_processing(n_cores = NULL, memory_limit = 4)
```

## Arguments

- n_cores:

  Number of cores to use (NULL for auto-detection)

- memory_limit:

  Memory limit in GB

## Value

Cluster object or NULL if parallel processing not available
