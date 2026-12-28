# Check convergence criteria for genetic algorithm

Check convergence criteria for genetic algorithm

## Usage

``` r
check_ga_convergence(fitness_history, generation, convergence_window = 20)
```

## Arguments

- fitness_history:

  Vector of mean fitness scores by generation

- generation:

  Current generation number

- convergence_window:

  Number of generations to check for improvement

## Value

TRUE if converged, FALSE otherwise
