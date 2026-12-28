# Create next generation through selection, crossover, and mutation

Create next generation through selection, crossover, and mutation

## Usage

``` r
create_next_generation(
  population,
  fitness_scores,
  population_size,
  mutation_rate,
  crossover_rate,
  elitism_rate,
  n_candidates
)
```

## Arguments

- population:

  Current population

- fitness_scores:

  Fitness scores for current population

- population_size:

  Target population size

- mutation_rate:

  Mutation probability

- crossover_rate:

  Crossover probability

- elitism_rate:

  Elitism rate

- n_candidates:

  Total number of candidate sites

## Value

New population
