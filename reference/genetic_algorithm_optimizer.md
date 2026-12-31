# Genetic algorithm optimizer for spatial site selection

Genetic algorithm optimizer for spatial site selection

## Usage

``` r
genetic_algorithm_optimizer(
  candidate_sites,
  n_select,
  objective_function = NULL,
  population_size = 50,
  max_generations = 100,
  mutation_rate = 0.1,
  crossover_rate = 0.8,
  elitism_rate = 0.1
)
```

## Arguments

- candidate_sites:

  Pool of candidate sites (data.frame with x, y)

- n_select:

  Number of sites to select

- objective_function:

  Function to optimize (takes sites, returns score)

- population_size:

  Population size for genetic algorithm

- max_generations:

  Maximum number of generations

- mutation_rate:

  Probability of mutation (0 to 1)

- crossover_rate:

  Probability of crossover (0 to 1)

- elitism_rate:

  Fraction of population to preserve as elite (0 to 1)

## Value

List with optimized site selection and optimization details

## Examples

``` r
set.seed(1)
candidates <- data.frame(x = runif(30, 0, 100), y = runif(30, 0, 100))
result <- genetic_algorithm_optimizer(candidates, n_select = 4,
                                      population_size = 20,
                                      max_generations = 20)
result$selected_sites
#>           x         y
#> 8  66.07978 10.794363
#> 13 68.70228 78.293276
#> 16 49.76992 78.935623
#> 26 38.61141  9.946616
```
