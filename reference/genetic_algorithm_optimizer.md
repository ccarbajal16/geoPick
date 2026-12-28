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
