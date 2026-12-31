\name{optimize_spatial_selection}
\alias{optimize_spatial_selection}
\title{Optimize Spatial Distribution of Alternative Sites}
\description{
Optimizes the spatial distribution of alternative sites using advanced algorithms
to ensure good spatial coverage and avoid clustering while respecting distance
constraints and existing site locations.
}
\usage{
optimize_spatial_selection(
  candidate_sites,
  n_select,
  existing_sites = NULL,
  min_distance = NULL,
  optimization_method = "simulated_annealing",
  max_iterations = 1000,
  progress_callback = NULL,
  early_termination = TRUE,
  ...
)
}
\arguments{
\item{candidate_sites}{Data frame with candidate alternative sites. Must contain
'x' and 'y' coordinate columns.}

\item{n_select}{Number of sites to select from the candidates.}

\item{existing_sites}{Optional data frame with coordinates of existing accessible
sites to consider in spatial optimization.}

\item{min_distance}{Minimum distance required between selected sites and between
selected and existing sites.}

\item{optimization_method}{Spatial optimization algorithm:
\itemize{
\item "simulated_annealing": Good for medium to large problems
\item "genetic": Good for small to medium problems  
\item "random": Fastest, provides baseline comparison
\item "auto": Automatically selects based on problem size
}}

\item{max_iterations}{Maximum number of optimization iterations.}

\item{progress_callback}{Optional function to call for progress updates.}

\item{early_termination}{Whether to enable early termination based on convergence.}

\item{...}{Additional parameters passed to specific optimization algorithms.}
}
\value{
A \code{spatial_optimization_result} object containing:
\item{selected_sites}{Data frame with optimally selected sites}
\item{selected_indices}{Indices of selected sites in original candidate set}
\item{spatial_score}{Overall spatial quality score}
\item{spatial_metrics}{Detailed spatial distribution metrics}
\item{optimization_method}{Algorithm used for optimization}
\item{convergence_info}{Information about algorithm convergence}
\item{processing_time}{Time taken for optimization}
\item{parameters}{Optimization parameters used}
}
\details{
This function implements several spatial optimization algorithms:

\strong{Simulated Annealing:} Uses a probabilistic approach that gradually
reduces the acceptance of worse solutions. Good for avoiding local optima
in medium to large problems.

\strong{Genetic Algorithm:} Evolves a population of solutions using selection,
crossover, and mutation. Effective for smaller problems with complex constraints.

\strong{Random Selection:} Provides a baseline for comparison and is the fastest
option when spatial optimization is not critical.

The optimization considers multiple spatial quality criteria including nearest
neighbor distances, clustering indices, and spatial evenness. Distance constraints
ensure selected sites maintain minimum separation from each other and existing sites.
}
\examples{
# Create candidate sites
set.seed(1)
candidate_sites <- data.frame(
  x = runif(50, 0, 100),
  y = runif(50, 0, 100)
)

# Basic spatial optimization
result <- optimize_spatial_selection(
  candidate_sites = candidate_sites,
  n_select = 5,
  optimization_method = "genetic",
  max_iterations = 30
)

print(result)
plot(result$selected_sites[, c("x", "y")])

# With distance constraints and existing sites
existing_sites <- data.frame(
  x = c(20, 80),
  y = c(20, 80)
)

result <- optimize_spatial_selection(
  candidate_sites = candidate_sites,
  n_select = 3,
  existing_sites = existing_sites,
  min_distance = 15,
  optimization_method = "simulated_annealing",
  max_iterations = 200
)
}
\seealso{
\code{\link{calculate_spatial_metrics}} for spatial quality assessment,
\code{\link{simulated_annealing_optimizer}}, \code{\link{genetic_algorithm_optimizer}}
for specific algorithms,
\code{\link{evaluate_spatial_distribution}} for detailed spatial analysis
}
\author{
Carlos Carbajal
}
\keyword{spatial}
\keyword{optimization}