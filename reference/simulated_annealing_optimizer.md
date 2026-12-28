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
