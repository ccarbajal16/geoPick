# Calculate Clark-Evans clustering index

Calculate Clark-Evans clustering index

## Usage

``` r
calculate_clustering_index(sites, nn_distances)
```

## Arguments

- sites:

  Data.frame with x, y coordinates

- nn_distances:

  Vector of nearest neighbor distances

## Value

Clark-Evans clustering index (1 = random, \<1 = clustered, \>1 =
regular)
