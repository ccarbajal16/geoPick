# Simulated annealing optimizer for spatial site selection

Simulated annealing optimizer for spatial site selection

## Usage

``` r
simulated_annealing_optimizer(
  candidate_sites,
  n_select,
  objective_function = NULL,
  max_iterations = 1000,
  initial_temp = 100,
  cooling_rate = 0.95,
  min_temp = 0.01
)
```

## Arguments

- candidate_sites:

  Pool of candidate sites (data.frame with x, y)

- n_select:

  Number of sites to select

- objective_function:

  Function to optimize (takes sites, returns score)

- max_iterations:

  Maximum iterations

- initial_temp:

  Initial temperature

- cooling_rate:

  Cooling rate (0 \< rate \< 1)

- min_temp:

  Minimum temperature threshold

## Value

List with optimized site selection and optimization details

## Examples

``` r
set.seed(1)
candidates <- data.frame(x = runif(30, 0, 100), y = runif(30, 0, 100))
result <- simulated_annealing_optimizer(candidates, n_select = 4,
                                        max_iterations = 100)
result$selected_sites
#>           x        y
#> 6  89.83897 66.84667
#> 28 38.23880 51.86343
#> 7  94.46753 79.42399
#> 2  37.21239 59.95658
```
