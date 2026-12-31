# Spatial Optimization Module
# ============================================================================

# Main Spatial Optimization Interface
# ============================================================================

#' Optimize spatial distribution of alternative sites
#'
#' @param candidate_sites Pool of candidate alternative sites (data.frame)
#' @param n_select Number of sites to select
#' @param existing_sites Currently accessible sites (optional)
#' @param min_distance Minimum distance between sites (optional)
#' @param optimization_method Algorithm ("simulated_annealing", "genetic", "random")
#' @param max_iterations Maximum number of iterations
#' @param progress_callback Function to call for progress updates (optional)
#' @param early_termination Enable early termination based on convergence
#' @param ... Additional parameters passed to specific optimizers
#'
#' @return List with optimized site selection and spatial scores
#' @export
optimize_spatial_selection <- function(candidate_sites,
                                     n_select,
                                     existing_sites = NULL,
                                     min_distance = NULL,
                                     optimization_method = "simulated_annealing",
                                     max_iterations = 1000,
                                     progress_callback = NULL,
                                     early_termination = TRUE,
                                     ...) {
  
  # Validate inputs
  validate_spatial_inputs(candidate_sites, n_select, existing_sites, 
                         min_distance, optimization_method)
  
  # Apply minimum distance constraints if specified
  candidate_indices <- seq_len(nrow(candidate_sites))
  if (!is.null(min_distance) && min_distance > 0) {
    valid_candidates <- enforce_minimum_distance(candidate_sites, 
                                               existing_sites, 
                                               min_distance)
    candidate_indices <- candidate_indices[valid_candidates]
    candidate_sites <- candidate_sites[valid_candidates, ]
    
    if (nrow(candidate_sites) < n_select) {
      stop("Insufficient candidate sites after applying distance constraints")
    }
  }
  
  # Select optimization algorithm based on problem characteristics
  if (optimization_method == "auto") {
    optimization_method <- select_optimization_algorithm(candidate_sites, 
                                                       n_select, 
                                                       max_iterations)
  }
  
  # Create objective function that incorporates existing sites
  objective_function <- create_spatial_objective_function(existing_sites, 
                                                        min_distance)
  
  # Track optimization progress
  start_time <- Sys.time()
  
  # Run selected optimization algorithm
  result <- switch(optimization_method,
    "simulated_annealing" = {
      simulated_annealing_optimizer(
        candidate_sites = candidate_sites,
        n_select = n_select,
        objective_function = objective_function,
        max_iterations = max_iterations,
        ...
      )
    },
    "genetic" = {
      genetic_algorithm_optimizer(
        candidate_sites = candidate_sites,
        n_select = n_select,
        objective_function = objective_function,
        max_generations = max_iterations,
        ...
      )
    },
    "random" = {
      random_spatial_selection(candidate_sites, n_select, objective_function)
    },
    stop("Unknown optimization method: ", optimization_method)
  )
  
  # Calculate final spatial metrics
  final_metrics <- calculate_spatial_metrics(result$selected_sites, 
                                           existing_sites)
  
  # Prepare comprehensive results
  optimization_result <- list(
    selected_sites = result$selected_sites,
    selected_indices = candidate_indices[result$selected_indices],
    spatial_score = result$best_score,
    spatial_metrics = final_metrics,
    optimization_method = optimization_method,
    convergence_info = result$convergence,
    processing_time = as.numeric(difftime(Sys.time(), start_time, 
                                        units = "secs")),
    parameters = list(
      n_candidates = nrow(candidate_sites),
      n_selected = n_select,
      min_distance = min_distance,
      max_iterations = max_iterations,
      early_termination = early_termination
    )
  )
  
  class(optimization_result) <- "spatial_optimization_result"
  optimization_result
}

#' Validate inputs for spatial optimization
#'
#' @param candidate_sites Candidate sites data.frame
#' @param n_select Number of sites to select
#' @param existing_sites Existing sites (optional)
#' @param min_distance Minimum distance constraint
#' @param optimization_method Optimization method
#' @return No return value, called to stop on invalid inputs
validate_spatial_inputs <- function(candidate_sites, n_select, existing_sites,
                                  min_distance, optimization_method) {
  # Check candidate sites
  if (!is.data.frame(candidate_sites) || 
      !all(c("x", "y") %in% names(candidate_sites))) {
    stop("candidate_sites must be a data.frame with 'x' and 'y' columns")
  }
  
  if (nrow(candidate_sites) == 0) {
    stop("candidate_sites cannot be empty")
  }
  
  # Check selection count
  if (!is.numeric(n_select) || n_select <= 0 || n_select != round(n_select)) {
    stop("n_select must be a positive integer")
  }
  
  if (n_select > nrow(candidate_sites)) {
    stop("n_select cannot exceed number of candidate sites")
  }
  
  # Check existing sites format
  if (!is.null(existing_sites)) {
    if (!is.data.frame(existing_sites) || 
        !all(c("x", "y") %in% names(existing_sites))) {
      stop("existing_sites must be a data.frame with 'x' and 'y' columns")
    }
  }
  
  # Check minimum distance
  if (!is.null(min_distance) && (!is.numeric(min_distance) || min_distance < 0)) {
    stop("min_distance must be a non-negative number")
  }
  
  # Check optimization method
  valid_methods <- c("simulated_annealing", "genetic", "random", "auto")
  if (!optimization_method %in% valid_methods) {
    stop("optimization_method must be one of: ", 
         paste(valid_methods, collapse = ", "))
  }
}

#' Select optimization algorithm based on problem characteristics
#'
#' @param candidate_sites Candidate sites data.frame
#' @param n_select Number of sites to select
#' @param max_iterations Maximum iterations available
#'
#' @return Selected optimization method
select_optimization_algorithm <- function(candidate_sites, n_select, 
                                        max_iterations) {
  n_candidates <- nrow(candidate_sites)
  problem_size <- choose(n_candidates, n_select)
  
  # For small problems, use genetic algorithm
  if (problem_size < 1000 || n_candidates < 50) {
    return("genetic")
  }
  
  # For large problems with many iterations, use simulated annealing
  if (max_iterations > 500) {
    return("simulated_annealing")
  }
  
  # Default to simulated annealing
  "simulated_annealing"
}

#' Create spatial objective function incorporating existing sites
#'
#' @param existing_sites Existing accessible sites (optional)
#' @param min_distance Minimum distance constraint (optional)
#'
#' @return Objective function for optimization
create_spatial_objective_function <- function(existing_sites = NULL, 
                                            min_distance = NULL) {
  function(sites) {
    # Base spatial fitness
    fitness <- calculate_spatial_fitness(sites, existing_sites)
    
    # Apply distance penalty if constraints are violated
    if (!is.null(min_distance) && min_distance > 0) {
      distance_penalty <- calculate_distance_penalty(sites, existing_sites, 
                                                   min_distance)
      fitness <- fitness * (1 - distance_penalty)
    }
    
    fitness
  }
}

#' Calculate penalty for distance constraint violations
#'
#' @param sites Selected sites
#' @param existing_sites Existing sites (optional)
#' @param min_distance Minimum distance requirement
#'
#' @return Penalty value (0 = no penalty, 1 = maximum penalty)
calculate_distance_penalty <- function(sites, existing_sites, min_distance) {
  penalty <- 0
  
  # Check distances between selected sites
  if (nrow(sites) > 1) {
    for (i in seq_len(nrow(sites) - 1)) {
      for (j in (i + 1):nrow(sites)) {
        distance <- sqrt((sites$x[i] - sites$x[j])^2 + 
                        (sites$y[i] - sites$y[j])^2)
        if (distance < min_distance) {
          penalty <- penalty + (min_distance - distance) / min_distance
        }
      }
    }
  }
  
  # Check distances to existing sites
  if (!is.null(existing_sites) && nrow(existing_sites) > 0) {
    for (i in seq_len(nrow(sites))) {
      distances <- sqrt((sites$x[i] - existing_sites$x)^2 + 
                       (sites$y[i] - existing_sites$y)^2)
      violations <- distances < min_distance
      if (any(violations)) {
        penalty <- penalty + sum((min_distance - distances[violations]) / 
                               min_distance)
      }
    }
  }
  
  # Normalize penalty to 0-1 range
  pmin(1, penalty / nrow(sites))
}

#' Random spatial selection for baseline comparison
#'
#' @param candidate_sites Candidate sites data.frame
#' @param n_select Number of sites to select
#' @param objective_function Objective function for scoring
#'
#' @return Random selection result
random_spatial_selection <- function(candidate_sites, n_select, 
                                   objective_function) {
  selected_indices <- sample(seq_len(nrow(candidate_sites)), n_select)
  selected_sites <- candidate_sites[selected_indices, ]
  score <- objective_function(selected_sites)
  
  list(
    selected_sites = selected_sites,
    selected_indices = selected_indices,
    best_score = score,
    convergence = list(
      iterations = 1,
      method = "random"
    )
  )
}

#' Print method for spatial optimization results
#'
#' @param x spatial_optimization_result object
#' @param ... Additional arguments
#'
#' @return No return value, called to print a summary
#' @export
print.spatial_optimization_result <- function(x, ...) {
  cat("Spatial Optimization Results\n")
  cat("============================\n")
  cat("Method:", x$optimization_method, "\n")
  cat("Sites selected:", nrow(x$selected_sites), "\n")
  cat("Spatial score:", round(x$spatial_score, 4), "\n")
  cat("Processing time:", round(x$processing_time, 2), "seconds\n")
  
  if (!is.null(x$convergence_info$iterations)) {
    cat("Iterations:", x$convergence_info$iterations, "\n")
  }
  
  cat("\nSpatial Metrics:\n")
  cat("  Mean nearest neighbor:", 
      round(x$spatial_metrics$mean_nearest_neighbor, 2), "\n")
  cat("  Clustering index:", 
      round(x$spatial_metrics$clustering_index, 3), "\n")
  cat("  Spatial evenness:", 
      round(x$spatial_metrics$spatial_evenness, 3), "\n")
}

# Simulated Annealing Optimizer
# ============================================================================

#' Simulated annealing optimizer for spatial site selection
#'
#' @param candidate_sites Pool of candidate sites (data.frame with x, y)
#' @param n_select Number of sites to select
#' @param objective_function Function to optimize (takes sites, returns score)
#' @param max_iterations Maximum iterations
#' @param initial_temp Initial temperature
#' @param cooling_rate Cooling rate (0 < rate < 1)
#' @param min_temp Minimum temperature threshold
#'
#' @return List with optimized site selection and optimization details
#' @examples
#' set.seed(1)
#' candidates <- data.frame(x = runif(30, 0, 100), y = runif(30, 0, 100))
#' result <- simulated_annealing_optimizer(candidates, n_select = 4,
#'                                         max_iterations = 100)
#' result$selected_sites
#' @export
simulated_annealing_optimizer <- function(candidate_sites, n_select,
                                        objective_function = NULL,
                                        max_iterations = 1000, 
                                        initial_temp = 100,
                                        cooling_rate = 0.95,
                                        min_temp = 0.01) {
  
  if (nrow(candidate_sites) < n_select) {
    stop("Not enough candidate sites for selection")
  }
  
  # Use default spatial fitness function if none provided
  if (is.null(objective_function)) {
    objective_function <- function(sites) {
      calculate_spatial_fitness(sites)
    }
  }
  
  # Initialize with random selection
  current_selection <- sample(seq_len(nrow(candidate_sites)), n_select)
  current_sites <- candidate_sites[current_selection, ]
  current_score <- objective_function(current_sites)
  
  # Track best solution
  best_selection <- current_selection
  best_sites <- current_sites
  best_score <- current_score
  
  # Optimization tracking
  temperature <- initial_temp
  iteration <- 0
  scores_history <- numeric(max_iterations)
  temperatures_history <- numeric(max_iterations)
  acceptance_history <- logical(max_iterations)
  
  # Simulated annealing loop
  while (iteration < max_iterations && temperature > min_temp) {
    iteration <- iteration + 1
    
    # Generate neighbor solution by swapping one site
    neighbor_selection <- generate_neighbor_solution(current_selection, 
                                                   nrow(candidate_sites))
    neighbor_sites <- candidate_sites[neighbor_selection, ]
    neighbor_score <- objective_function(neighbor_sites)
    
    # Calculate acceptance probability
    accept_prob <- calculate_acceptance_probability(current_score, 
                                                  neighbor_score, 
                                                  temperature)
    
    # Accept or reject the neighbor solution
    accept <- runif(1) < accept_prob
    
    if (accept) {
      current_selection <- neighbor_selection
      current_sites <- neighbor_sites
      current_score <- neighbor_score
      
      # Update best solution if improved
      if (current_score > best_score) {
        best_selection <- current_selection
        best_sites <- current_sites
        best_score <- current_score
      }
    }
    
    # Record iteration data
    scores_history[iteration] <- current_score
    temperatures_history[iteration] <- temperature
    acceptance_history[iteration] <- accept
    
    # Cool down temperature
    temperature <- apply_cooling_schedule(temperature, cooling_rate, iteration)
  }
  
  # Prepare results
  list(
    selected_sites = best_sites,
    selected_indices = best_selection,
    best_score = best_score,
    final_score = current_score,
    convergence = list(
      iterations = iteration,
      final_temperature = temperature,
      scores_history = scores_history[seq_len(iteration)],
      temperatures_history = temperatures_history[seq_len(iteration)],
      acceptance_history = acceptance_history[seq_len(iteration)],
      acceptance_rate = mean(acceptance_history[seq_len(iteration)])
    )
  )
}

#' Generate neighbor solution by swapping one site
#'
#' @param current_selection Current site indices
#' @param n_candidates Total number of candidate sites
#'
#' @return New selection with one site swapped
generate_neighbor_solution <- function(current_selection, n_candidates) {
  # Choose random site to replace
  replace_idx <- sample(length(current_selection), 1)
  
  # Choose random replacement from remaining candidates
  available_sites <- setdiff(seq_len(n_candidates), current_selection)
  if (length(available_sites) == 0) {
    return(current_selection)  # No alternatives available
  }
  
  new_site <- sample(available_sites, 1)
  
  # Create new selection
  neighbor_selection <- current_selection
  neighbor_selection[replace_idx] <- new_site
  
  neighbor_selection
}

#' Calculate acceptance probability for simulated annealing
#'
#' @param current_score Current solution score
#' @param neighbor_score Neighbor solution score
#' @param temperature Current temperature
#'
#' @return Acceptance probability (0 to 1)
calculate_acceptance_probability <- function(current_score, neighbor_score, 
                                           temperature) {
  if (neighbor_score > current_score) {
    return(1.0)  # Always accept improvements
  } else {
    # Accept worse solutions with probability based on temperature
    delta <- neighbor_score - current_score
    return(exp(delta / temperature))
  }
}

#' Apply cooling schedule to reduce temperature
#'
#' @param temperature Current temperature
#' @param cooling_rate Cooling rate (0 < rate < 1)
#' @param iteration Current iteration number
#'
#' @return New temperature
apply_cooling_schedule <- function(temperature, cooling_rate, iteration) {
  # Exponential cooling schedule
  temperature * cooling_rate
}

#' Check convergence criteria for simulated annealing
#'
#' @param scores_history Vector of recent scores
#' @param temperature Current temperature
#' @param min_temp Minimum temperature threshold
#' @param convergence_window Number of iterations to check for improvement
#'
#' @return TRUE if converged, FALSE otherwise
check_sa_convergence <- function(scores_history, temperature, min_temp, 
                               convergence_window = 100) {
  # Temperature-based convergence
  if (temperature <= min_temp) {
    return(TRUE)
  }
  
  # Score-based convergence (no improvement in recent iterations)
  if (length(scores_history) >= convergence_window) {
    recent_scores <- tail(scores_history, convergence_window)
    score_improvement <- max(recent_scores) - min(recent_scores)
    if (score_improvement < 1e-6) {
      return(TRUE)
    }
  }
  
  FALSE
}

# Genetic Algorithm Optimizer
# ============================================================================

#' Genetic algorithm optimizer for spatial site selection
#'
#' @param candidate_sites Pool of candidate sites (data.frame with x, y)
#' @param n_select Number of sites to select
#' @param objective_function Function to optimize (takes sites, returns score)
#' @param population_size Population size for genetic algorithm
#' @param max_generations Maximum number of generations
#' @param mutation_rate Probability of mutation (0 to 1)
#' @param crossover_rate Probability of crossover (0 to 1)
#' @param elitism_rate Fraction of population to preserve as elite (0 to 1)
#'
#' @return List with optimized site selection and optimization details
#' @examples
#' set.seed(1)
#' candidates <- data.frame(x = runif(30, 0, 100), y = runif(30, 0, 100))
#' result <- genetic_algorithm_optimizer(candidates, n_select = 4,
#'                                       population_size = 20,
#'                                       max_generations = 20)
#' result$selected_sites
#' @export
genetic_algorithm_optimizer <- function(candidate_sites, n_select,
                                      objective_function = NULL,
                                      population_size = 50, 
                                      max_generations = 100,
                                      mutation_rate = 0.1,
                                      crossover_rate = 0.8,
                                      elitism_rate = 0.1) {
  
  if (nrow(candidate_sites) < n_select) {
    stop("Not enough candidate sites for selection")
  }
  
  # Use default spatial fitness function if none provided
  if (is.null(objective_function)) {
    objective_function <- function(sites) {
      calculate_spatial_fitness(sites)
    }
  }
  
  # Initialize population
  population <- initialize_ga_population(nrow(candidate_sites), n_select, 
                                       population_size)
  
  # Track best solution
  best_individual <- NULL
  best_score <- -Inf
  fitness_history <- numeric(max_generations)
  diversity_history <- numeric(max_generations)
  
  # Genetic algorithm loop
  for (generation in seq_len(max_generations)) {
    # Evaluate fitness for all individuals
    fitness_scores <- evaluate_population_fitness(population, candidate_sites, 
                                                objective_function)
    
    # Track best individual
    current_best_idx <- which.max(fitness_scores)
    current_best_score <- fitness_scores[current_best_idx]
    
    if (current_best_score > best_score) {
      best_individual <- population[[current_best_idx]]
      best_score <- current_best_score
    }
    
    # Record generation statistics
    fitness_history[generation] <- mean(fitness_scores)
    diversity_history[generation] <- calculate_population_diversity(population)
    
    # Check for convergence
    if (check_ga_convergence(fitness_history, generation)) {
      break
    }
    
    # Create next generation
    population <- create_next_generation(population, fitness_scores,
                                       population_size, mutation_rate,
                                       crossover_rate, elitism_rate,
                                       nrow(candidate_sites))
  }
  
  # Prepare results
  best_sites <- candidate_sites[best_individual, ]
  
  list(
    selected_sites = best_sites,
    selected_indices = best_individual,
    best_score = best_score,
    convergence = list(
      generations = generation,
      fitness_history = fitness_history[seq_len(generation)],
      diversity_history = diversity_history[seq_len(generation)],
      final_population_size = length(population)
    )
  )
}

#' Initialize genetic algorithm population
#'
#' @param n_candidates Total number of candidate sites
#' @param n_select Number of sites to select per individual
#' @param population_size Size of the population
#'
#' @return List of individuals (each individual is a vector of site indices)
initialize_ga_population <- function(n_candidates, n_select, population_size) {
  population <- vector("list", population_size)
  
  for (i in seq_len(population_size)) {
    population[[i]] <- sort(sample(seq_len(n_candidates), n_select))
  }
  
  population
}

#' Evaluate fitness for entire population
#'
#' @param population List of individuals
#' @param candidate_sites Data.frame of candidate sites
#' @param objective_function Fitness function
#'
#' @return Vector of fitness scores
evaluate_population_fitness <- function(population, candidate_sites, 
                                      objective_function) {
  fitness_scores <- numeric(length(population))
  
  for (i in seq_along(population)) {
    sites <- candidate_sites[population[[i]], ]
    fitness_scores[i] <- objective_function(sites)
  }
  
  fitness_scores
}

#' Create next generation through selection, crossover, and mutation
#'
#' @param population Current population
#' @param fitness_scores Fitness scores for current population
#' @param population_size Target population size
#' @param mutation_rate Mutation probability
#' @param crossover_rate Crossover probability
#' @param elitism_rate Elitism rate
#' @param n_candidates Total number of candidate sites
#'
#' @return New population
create_next_generation <- function(population, fitness_scores, population_size,
                                 mutation_rate, crossover_rate, elitism_rate,
                                 n_candidates) {
  new_population <- vector("list", population_size)
  
  # Elitism: preserve best individuals
  n_elite <- floor(population_size * elitism_rate)
  if (n_elite > 0) {
    elite_indices <- order(fitness_scores, decreasing = TRUE)[seq_len(n_elite)]
    new_population[seq_len(n_elite)] <- population[elite_indices]
  }
  
  # Fill remaining population through selection and reproduction
  for (i in (n_elite + 1):population_size) {
    # Tournament selection for parents
    parent1 <- tournament_selection(population, fitness_scores)
    parent2 <- tournament_selection(population, fitness_scores)
    
    # Crossover
    if (runif(1) < crossover_rate) {
      offspring <- crossover_individuals(parent1, parent2, n_candidates)
    } else {
      offspring <- if (runif(1) < 0.5) parent1 else parent2
    }
    
    # Mutation
    if (runif(1) < mutation_rate) {
      offspring <- mutate_individual(offspring, n_candidates)
    }
    
    new_population[[i]] <- offspring
  }
  
  new_population
}

#' Tournament selection for genetic algorithm
#'
#' @param population Current population
#' @param fitness_scores Fitness scores
#' @param tournament_size Size of tournament (default 3)
#'
#' @return Selected individual
tournament_selection <- function(population, fitness_scores, tournament_size = 3) {
  # Select random individuals for tournament
  tournament_indices <- sample(length(population), 
                             min(tournament_size, length(population)))
  tournament_fitness <- fitness_scores[tournament_indices]
  
  # Return best individual from tournament
  winner_idx <- tournament_indices[which.max(tournament_fitness)]
  population[[winner_idx]]
}

#' Crossover two individuals to create offspring
#'
#' @param parent1 First parent individual
#' @param parent2 Second parent individual
#' @param n_candidates Total number of candidate sites
#'
#' @return Offspring individual
crossover_individuals <- function(parent1, parent2, n_candidates) {
  # Order crossover (OX) for maintaining valid selections
  n_select <- length(parent1)
  
  # Choose crossover points
  crossover_points <- sort(sample(seq_len(n_select), 2))
  start_point <- crossover_points[1]
  end_point <- crossover_points[2]
  
  # Initialize offspring with segment from parent1
  offspring <- rep(NA, n_select)
  offspring[start_point:end_point] <- parent1[start_point:end_point]
  
  # Fill remaining positions with sites from parent2 (in order)
  remaining_sites <- setdiff(parent2, offspring[start_point:end_point])
  
  # Fill positions before crossover segment
  if (start_point > 1) {
    n_before <- start_point - 1
    offspring[seq_len(n_before)] <- remaining_sites[seq_len(n_before)]
    remaining_sites <- remaining_sites[-(seq_len(n_before))]
  }
  
  # Fill positions after crossover segment
  if (end_point < n_select) {
    n_after <- n_select - end_point
    offspring[(end_point + 1):n_select] <- remaining_sites[seq_len(n_after)]
  }
  
  sort(offspring)
}

#' Mutate an individual by swapping sites
#'
#' @param individual Individual to mutate
#' @param n_candidates Total number of candidate sites
#'
#' @return Mutated individual
mutate_individual <- function(individual, n_candidates) {
  # Swap mutation: replace one site with a random alternative
  mutation_point <- sample(length(individual), 1)
  available_sites <- setdiff(seq_len(n_candidates), individual)
  
  if (length(available_sites) > 0) {
    new_site <- sample(available_sites, 1)
    individual[mutation_point] <- new_site
  }
  
  sort(individual)
}

#' Calculate population diversity
#'
#' @param population List of individuals
#'
#' @return Diversity measure (0 to 1, higher is more diverse)
calculate_population_diversity <- function(population) {
  if (length(population) <= 1) return(0)
  
  # Mark the sites each individual selects, so that shared sites are counted
  # for all pairs at once
  sites <- sort(unique(unlist(population)))
  membership <- vapply(population, function(individual) {
    as.numeric(sites %in% individual)
  }, numeric(length(sites)))
  membership <- matrix(membership, nrow = length(sites))
  
  shared <- crossprod(membership)
  size <- diag(shared)
  pairs <- upper.tri(shared)
  union_size <- outer(size, size, "+") - shared
  
  # Jaccard distance = 1 - (intersection / union)
  mean(1 - shared[pairs] / union_size[pairs])
}

#' Check convergence criteria for genetic algorithm
#'
#' @param fitness_history Vector of mean fitness scores by generation
#' @param generation Current generation number
#' @param convergence_window Number of generations to check for improvement
#'
#' @return TRUE if converged, FALSE otherwise
check_ga_convergence <- function(fitness_history, generation, 
                               convergence_window = 20) {
  if (generation < convergence_window) {
    return(FALSE)
  }
  
  # Check for lack of improvement in recent generations
  recent_fitness <- tail(fitness_history[seq_len(generation)], convergence_window)
  fitness_improvement <- max(recent_fitness) - min(recent_fitness)
  
  # Converged if very little improvement
  fitness_improvement < 1e-6
}

# Spatial Metrics and Constraint Functions
# ============================================================================

#' Calculate spatial distribution quality metrics
#'
#' @param sites Spatial coordinates of sites (data.frame with x, y columns)
#' @param existing_sites Existing accessible sites (optional)
#'
#' @return List of spatial quality metrics
#' @examples
#' sites <- data.frame(x = c(10, 40, 80, 60, 20), y = c(15, 70, 30, 90, 50))
#' calculate_spatial_metrics(sites)
#' @export
calculate_spatial_metrics <- function(sites, existing_sites = NULL) {
  if (!is.data.frame(sites) || !all(c("x", "y") %in% names(sites))) {
    stop("sites must be a data.frame with 'x' and 'y' columns")
  }
  
  if (nrow(sites) < 2) {
    return(list(
      mean_nearest_neighbor = NA,
      clustering_index = NA,
      spatial_evenness = NA,
      mean_distance_to_existing = NA
    ))
  }
  
  # Calculate nearest neighbor distances
  nn_distances <- calculate_nearest_neighbor_distances(sites)
  mean_nn_distance <- mean(nn_distances, na.rm = TRUE)
  
  # Calculate clustering index (Clark-Evans index)
  clustering_index <- calculate_clustering_index(sites, nn_distances)
  
  # Calculate spatial evenness (coefficient of variation of NN distances)
  spatial_evenness <- sd(nn_distances, na.rm = TRUE) / mean_nn_distance
  
  # Calculate mean distance to existing sites if provided
  mean_dist_existing <- NA
  if (!is.null(existing_sites) && nrow(existing_sites) > 0) {
    mean_dist_existing <- calculate_mean_distance_to_existing(sites, 
                                                            existing_sites)
  }
  
  list(
    mean_nearest_neighbor = mean_nn_distance,
    clustering_index = clustering_index,
    spatial_evenness = spatial_evenness,
    mean_distance_to_existing = mean_dist_existing,
    n_sites = nrow(sites)
  )
}

#' Calculate nearest neighbor distances for a set of sites
#'
#' @param sites Data.frame with x, y coordinates
#'
#' @return Vector of nearest neighbor distances
calculate_nearest_neighbor_distances <- function(sites) {
  n_sites <- nrow(sites)
  nn_distances <- numeric(n_sites)
  
  for (i in seq_len(n_sites)) {
    # Calculate distances to all other sites
    distances <- sqrt((sites$x[i] - sites$x[-i])^2 + 
                     (sites$y[i] - sites$y[-i])^2)
    nn_distances[i] <- min(distances)
  }
  
  nn_distances
}

#' Calculate Clark-Evans clustering index
#'
#' @param sites Data.frame with x, y coordinates
#' @param nn_distances Vector of nearest neighbor distances
#'
#' @return Clark-Evans clustering index (1 = random, <1 = clustered, >1 = regular)
calculate_clustering_index <- function(sites, nn_distances) {
  # Observed mean nearest neighbor distance
  observed_mean <- mean(nn_distances, na.rm = TRUE)
  
  # Expected mean nearest neighbor distance for random distribution
  n_sites <- nrow(sites)
  area <- calculate_study_area(sites)
  density <- n_sites / area
  expected_mean <- 1 / (2 * sqrt(density))
  
  # Clark-Evans index
  observed_mean / expected_mean
}

#' Calculate study area from site coordinates
#'
#' @param sites Data.frame with x, y coordinates
#'
#' @return Study area (convex hull area)
calculate_study_area <- function(sites) {
  if (nrow(sites) < 3) {
    # For less than 3 points, use bounding box area
    x_range <- diff(range(sites$x))
    y_range <- diff(range(sites$y))
    return(x_range * y_range)
  }
  
  # Calculate convex hull area
  hull_indices <- chull(sites$x, sites$y)
  hull_coords <- sites[hull_indices, ]
  
  # Shoelace formula for polygon area
  n <- nrow(hull_coords)
  area <- 0
  for (i in seq_len(n)) {
    j <- if (i == n) 1 else i + 1
    area <- area + (hull_coords$x[i] * hull_coords$y[j] - 
                   hull_coords$x[j] * hull_coords$y[i])
  }
  abs(area) / 2
}

#' Calculate mean distance from sites to existing sites
#'
#' @param sites Data.frame with x, y coordinates of new sites
#' @param existing_sites Data.frame with x, y coordinates of existing sites
#'
#' @return Mean distance to nearest existing site
calculate_mean_distance_to_existing <- function(sites, existing_sites) {
  mean(nearest_existing_distances(sites, existing_sites))
}

nearest_existing_distances <- function(sites, existing_sites) {
  if (is.null(existing_sites) || !nrow(existing_sites)) {
    return(rep(Inf, nrow(sites)))
  }
  vapply(seq_len(nrow(sites)), function(i) {
    dx <- sites$x[i] - existing_sites$x
    dy <- sites$y[i] - existing_sites$y
    sqrt(min(dx^2 + dy^2))
  }, numeric(1))
}

#' Enforce minimum distance constraints between sites
#'
#' @param candidate_sites Data.frame with candidate site coordinates
#' @param selected_sites Data.frame with already selected sites
#' @param min_distance Minimum allowed distance between sites
#'
#' @return Logical vector indicating which candidates satisfy constraints
#' @examples
#' sites <- data.frame(x = c(10, 40, 80, 60, 20), y = c(15, 70, 30, 90, 50))
#' selected <- data.frame(x = 15, y = 20)
#' enforce_minimum_distance(sites, selected, min_distance = 30)
#' @export
enforce_minimum_distance <- function(candidate_sites, selected_sites = NULL, 
                                   min_distance) {
  if (min_distance <= 0) {
    return(rep(TRUE, nrow(candidate_sites)))
  }
  
  nearest_existing_distances(candidate_sites, selected_sites) >= min_distance
}

#' Detect and prevent spatial overlap between site selections
#'
#' @param sites_list List of site coordinate data.frames
#' @param buffer_distance Buffer distance around each site
#'
#' @return List indicating overlap conflicts between site groups
#' @export
detect_spatial_overlap <- function(sites_list, buffer_distance = 0) {
  n_groups <- length(sites_list)
  overlap_matrix <- matrix(FALSE, n_groups, n_groups)
  
  for (i in seq_len(n_groups - 1)) {
    for (j in (i + 1):n_groups) {
      sites_i <- sites_list[[i]]
      sites_j <- sites_list[[j]]
      
      # Check all pairwise distances between groups
      for (si in seq_len(nrow(sites_i))) {
        for (sj in seq_len(nrow(sites_j))) {
          distance <- sqrt((sites_i$x[si] - sites_j$x[sj])^2 + 
                          (sites_i$y[si] - sites_j$y[sj])^2)
          if (distance < buffer_distance * 2) {
            overlap_matrix[i, j] <- TRUE
            overlap_matrix[j, i] <- TRUE
            break
          }
        }
        if (overlap_matrix[i, j]) break
      }
    }
  }
  
  list(
    overlap_matrix = overlap_matrix,
    has_overlaps = any(overlap_matrix)
  )
}

#' Calculate spatial fitness score for optimization
#'
#' @param sites Data.frame with x, y coordinates
#' @param existing_sites Existing accessible sites (optional)
#' @param weights Named vector of metric weights
#'
#' @return Spatial fitness score (higher is better)
#' @export
calculate_spatial_fitness <- function(sites, existing_sites = NULL, 
                                    weights = c(clustering = 0.4, 
                                              evenness = 0.3, 
                                              existing_distance = 0.3)) {
  metrics <- calculate_spatial_metrics(sites, existing_sites)
  
  # Normalize metrics to 0-1 scale (higher is better)
  # Clustering index: closer to 1 (random) is better than clustered (<1)
  clustering_score <- if (is.na(metrics$clustering_index)) {
    0.5
  } else {
    pmin(1, pmax(0, 2 - abs(metrics$clustering_index - 1)))
  }
  
  # Spatial evenness: lower coefficient of variation is better (more even)
  evenness_score <- if (is.na(metrics$spatial_evenness)) {
    0.5
  } else {
    pmax(0, 1 - pmin(1, metrics$spatial_evenness))
  }
  
  # Distance to existing: moderate distance is preferred
  existing_score <- 0.5  # Default neutral score
  if (!is.na(metrics$mean_distance_to_existing)) {
    # Normalize assuming reasonable distance range
    normalized_dist <- pmin(1, metrics$mean_distance_to_existing / 1000)
    existing_score <- 1 - abs(normalized_dist - 0.5) * 2
  }
  
  # Calculate weighted fitness score
  fitness <- (clustering_score * weights["clustering"] + 
             evenness_score * weights["evenness"] + 
             existing_score * weights["existing_distance"])
  
  fitness
}

# Performance-Optimized Spatial Functions
# ============================================================================

#' Fast spatial optimization for large candidate sets
#'
#' @param candidate_sites Candidate sites data.frame
#' @param n_select Number of sites to select
#' @param optimization_method Optimization method
#' @param max_iterations Maximum iterations (will be reduced for large sets)
#' @param ... Additional parameters
#'
#' @return Optimized selection results
#' @export
optimize_spatial_selection_fast <- function(candidate_sites,
                                           n_select,
                                           optimization_method = "auto",
                                           max_iterations = 1000,
                                           ...) {
  
  n_candidates <- nrow(candidate_sites)
  
  # Adaptive algorithm selection based on problem size
  if (optimization_method == "auto") {
    if (n_candidates > 1000) {
      optimization_method <- "random"
      inform("Large candidate set detected, using random selection\n")
    } else if (n_candidates > 500) {
      optimization_method <- "simulated_annealing"
      max_iterations <- min(max_iterations, 200)
      inform("Medium candidate set, using fast simulated annealing\n")
    } else {
      optimization_method <- "genetic"
      inform("Small candidate set, using genetic algorithm\n")
    }
  }
  
  # Use standard optimization with adjusted parameters
  optimize_spatial_selection(
    candidate_sites = candidate_sites,
    n_select = n_select,
    optimization_method = optimization_method,
    max_iterations = max_iterations,
    ...
  )
}

#' Fast spatial metrics calculation using vectorized operations
#'
#' @param sites Site coordinates data.frame
#' @param existing_sites Existing sites (optional)
#'
#' @return Spatial metrics
#' @export
calculate_spatial_metrics_fast <- function(sites, existing_sites = NULL) {
  
  if (nrow(sites) < 2) {
    return(list(
      mean_nearest_neighbor = NA,
      clustering_index = NA,
      spatial_evenness = NA
    ))
  }
  
  # Fast nearest neighbor calculation using vectorized operations
  coords_matrix <- as.matrix(sites[, c("x", "y")])
  
  # Calculate distance matrix efficiently
  nn_distances <- calculate_nn_distances_vectorized(coords_matrix)
  
  # Calculate metrics
  mean_nn_distance <- mean(nn_distances)
  
  # Fast clustering index approximation
  n_sites <- nrow(sites)
  area <- calculate_convex_hull_area_fast(coords_matrix)
  
  if (area > 0) {
    density <- n_sites / area
    expected_nn <- 1 / (2 * sqrt(density))
    clustering_index <- mean_nn_distance / expected_nn
  } else {
    clustering_index <- NA
  }
  
  # Spatial evenness
  spatial_evenness <- sd(nn_distances) / mean_nn_distance
  
  list(
    mean_nearest_neighbor = mean_nn_distance,
    clustering_index = clustering_index,
    spatial_evenness = spatial_evenness,
    n_sites = n_sites
  )
}

#' Vectorized nearest neighbor distance calculation
#'
#' @param coords_matrix Matrix of coordinates (n x 2)
#'
#' @return Vector of nearest neighbor distances
calculate_nn_distances_vectorized <- function(coords_matrix) {
  
  n <- nrow(coords_matrix)
  nn_distances <- numeric(n)
  
  for (i in seq_len(n)) {
    # Calculate distances to all other points
    dx <- coords_matrix[i, 1] - coords_matrix[-i, 1]
    dy <- coords_matrix[i, 2] - coords_matrix[-i, 2]
    distances <- sqrt(dx^2 + dy^2)
    nn_distances[i] <- min(distances)
  }
  
  nn_distances
}

#' Fast convex hull area calculation
#'
#' @param coords_matrix Matrix of coordinates
#'
#' @return Convex hull area
calculate_convex_hull_area_fast <- function(coords_matrix) {
  
  if (nrow(coords_matrix) < 3) return(0)
  
  # Use bounding box as approximation for speed
  x_range <- diff(range(coords_matrix[, 1]))
  y_range <- diff(range(coords_matrix[, 2]))
  
  # Approximate area as 70% of bounding box (typical for scattered points)
  approximate_area <- x_range * y_range * 0.7
  
  approximate_area
}

#' Fast simulated annealing with reduced iterations
#'
#' @param candidate_sites Candidate sites
#' @param n_select Number to select
#' @param objective_function Objective function
#' @param max_iterations Maximum iterations (reduced automatically)
#' @param ... Additional parameters
#'
#' @return Optimization results
simulated_annealing_optimizer_fast <- function(candidate_sites, n_select,
                                              objective_function = NULL,
                                              max_iterations = 200,
                                              ...) {
  
  # Reduce iterations for large problems
  n_candidates <- nrow(candidate_sites)
  if (n_candidates > 500) {
    max_iterations <- min(max_iterations, 100)
  }
  
  # Use faster cooling schedule
  cooling_rate <- 0.9  # Faster cooling
  
  # Call standard simulated annealing with optimized parameters
  simulated_annealing_optimizer(
    candidate_sites = candidate_sites,
    n_select = n_select,
    objective_function = objective_function,
    max_iterations = max_iterations,
    cooling_rate = cooling_rate,
    ...
  )
}

#' Memory-efficient candidate sampling for large datasets
#'
#' @param candidate_sites Large candidate sites data.frame
#' @param max_candidates Maximum candidates to consider
#' @param sampling_method Sampling method ("random", "spatial", "stratified")
#'
#' @return Sampled candidate sites
#' @export
sample_candidates_efficiently <- function(candidate_sites, 
                                         max_candidates = 1000,
                                         sampling_method = "spatial") {
  
  n_candidates <- nrow(candidate_sites)
  
  if (n_candidates <= max_candidates) {
    return(candidate_sites)
  }
  
  inform("Sampling", max_candidates, "from", n_candidates, "candidates using", 
         sampling_method, "method\n")
  
  if (sampling_method == "random") {
    # Simple random sampling
    sample_indices <- sample(n_candidates, max_candidates)
    return(candidate_sites[sample_indices, ])
    
  } else if (sampling_method == "spatial") {
    # Spatial sampling to maintain distribution
    return(spatial_sampling(candidate_sites, max_candidates))
    
  } else if (sampling_method == "stratified") {
    # Stratified sampling by environmental values
    return(stratified_sampling(candidate_sites, max_candidates))
  }
  
  # Default to random
  sample_indices <- sample(n_candidates, max_candidates)
  candidate_sites[sample_indices, ]
}

#' Spatial sampling to maintain spatial distribution
#'
#' @param candidate_sites Candidate sites
#' @param n_sample Number to sample
#'
#' @return Spatially sampled sites
spatial_sampling <- function(candidate_sites, n_sample) {
  
  # Create spatial grid for sampling
  x_range <- range(candidate_sites$x)
  y_range <- range(candidate_sites$y)
  
  # Determine grid size
  grid_size <- ceiling(sqrt(n_sample))
  
  x_breaks <- seq(x_range[1], x_range[2], length.out = grid_size + 1)
  y_breaks <- seq(y_range[1], y_range[2], length.out = grid_size + 1)
  
  # Assign sites to grid cells
  x_bins <- cut(candidate_sites$x, breaks = x_breaks, include.lowest = TRUE)
  y_bins <- cut(candidate_sites$y, breaks = y_breaks, include.lowest = TRUE)
  
  # Sample from each cell
  sampled_indices <- c()
  sites_per_cell <- ceiling(n_sample / (grid_size^2))
  
  for (i in seq_along(levels(x_bins))) {
    for (j in seq_along(levels(y_bins))) {
      cell_indices <- which(x_bins == levels(x_bins)[i] & 
                           y_bins == levels(y_bins)[j])
      
      if (length(cell_indices) > 0) {
        n_from_cell <- min(sites_per_cell, length(cell_indices))
        sampled_from_cell <- sample(cell_indices, n_from_cell)
        sampled_indices <- c(sampled_indices, sampled_from_cell)
      }
    }
  }
  
  # Trim to exact number needed
  if (length(sampled_indices) > n_sample) {
    sampled_indices <- sample(sampled_indices, n_sample)
  }
  
  candidate_sites[sampled_indices, ]
}

#' Stratified sampling by environmental values
#'
#' @param candidate_sites Candidate sites with environmental values
#' @param n_sample Number to sample
#'
#' @return Stratified sampled sites
stratified_sampling <- function(candidate_sites, n_sample) {
  
  # Use first environmental variable for stratification
  env_cols <- setdiff(names(candidate_sites), c("x", "y"))
  
  if (length(env_cols) == 0) {
    # No environmental data, fall back to random sampling
    return(candidate_sites[sample(nrow(candidate_sites), n_sample), ])
  }
  
  # Stratify by first environmental variable
  env_var <- candidate_sites[[env_cols[1]]]
  
  # Create quantile-based strata
  n_strata <- min(10, ceiling(n_sample / 10))
  quantiles <- quantile(env_var, probs = seq(0, 1, length.out = n_strata + 1), 
                       na.rm = TRUE)
  
  strata <- cut(env_var, breaks = quantiles, include.lowest = TRUE)
  
  # Sample from each stratum
  sampled_indices <- c()
  sites_per_stratum <- ceiling(n_sample / n_strata)
  
  for (stratum in levels(strata)) {
    stratum_indices <- which(strata == stratum)
    
    if (length(stratum_indices) > 0) {
      n_from_stratum <- min(sites_per_stratum, length(stratum_indices))
      sampled_from_stratum <- sample(stratum_indices, n_from_stratum)
      sampled_indices <- c(sampled_indices, sampled_from_stratum)
    }
  }
  
  # Trim to exact number needed
  if (length(sampled_indices) > n_sample) {
    sampled_indices <- sample(sampled_indices, n_sample)
  }
  
  candidate_sites[sampled_indices, ]
}