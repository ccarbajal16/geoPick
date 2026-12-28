# Process sites in parallel chunks

Process sites in parallel chunks

## Usage

``` r
process_parallel_chunks(sites_list, process_function, cluster = NULL, ...)
```

## Arguments

- sites_list:

  List of site groups to process

- process_function:

  Function to apply to each group

- cluster:

  Cluster object from setup_parallel_processing

- ...:

  Additional arguments passed to process_function

## Value

List of results from each chunk
