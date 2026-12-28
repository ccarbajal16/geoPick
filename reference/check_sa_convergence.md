# Check convergence criteria for simulated annealing

Check convergence criteria for simulated annealing

## Usage

``` r
check_sa_convergence(
  scores_history,
  temperature,
  min_temp,
  convergence_window = 100
)
```

## Arguments

- scores_history:

  Vector of recent scores

- temperature:

  Current temperature

- min_temp:

  Minimum temperature threshold

- convergence_window:

  Number of iterations to check for improvement

## Value

TRUE if converged, FALSE otherwise
