\name{create_optimization_config}
\alias{create_optimization_config}
\title{Create Optimization Configuration}
\description{
Creates a configuration object that controls all aspects of the alternative 
sites optimization process, including similarity metrics, spatial optimization 
algorithms, selection strategies, and performance settings.
}
\usage{
create_optimization_config(
  similarity_config = list(),
  spatial_config = list(),
  selection_config = list(),
  performance_config = list()
)
}
\arguments{
\item{similarity_config}{List with similarity algorithm parameters. See Details.}

\item{spatial_config}{List with spatial optimization parameters. See Details.}

\item{selection_config}{List with selection strategy parameters. See Details.}

\item{performance_config}{List with performance optimization parameters. See Details.}
}
\value{
An \code{optimization_config} object with the following components:
\item{similarity}{Similarity calculation settings}
\item{spatial}{Spatial optimization settings}
\item{selection}{Multi-criteria selection settings}
\item{performance}{Performance and computational settings}
}
\details{
\strong{Similarity Parameters:}
\itemize{
\item \code{method}: Distance metric ("mahalanobis", "euclidean", "gower")
\item \code{threshold}: Minimum similarity threshold (0-1)
\item \code{categorical_vars}: Names of categorical variables
\item \code{variable_weights}: Named vector of variable importance weights
}

\strong{Spatial Parameters:}
\itemize{
\item \code{optimization_method}: Algorithm ("simulated_annealing", "genetic", "random", "auto")
\item \code{min_distance}: Minimum distance from existing sites in projected map units
\item \code{max_iterations}: Maximum optimization iterations
}
The single-replacement workflow scores all eligible candidates directly.
The algorithm and iteration settings apply to spatial optimization of sets.

\strong{Selection Parameters:}
\itemize{
\item \code{criteria_weights}: Three nonnegative weights summing to one, in
similarity, spatial, accessibility order, or named using those three names.
\item \code{selection_strategy}: Method ("weighted_sum", "pareto_optimal")
}

\strong{Performance Parameters:}
\itemize{
\item \code{parallel_processing}: Preference for parallel helpers. The main
site loop runs serially.
\item \code{progress_tracking}: Show progress updates
\item \code{max_memory_gb}: Memory limit for large datasets
\item \code{early_termination}: Enable early algorithm termination
}
}
\examples{
# Default configuration
config <- create_optimization_config()

# Custom similarity settings
config <- create_optimization_config(
  similarity_config = list(
    method = "mahalanobis",
    threshold = 0.8,
    variable_weights = c(temp = 2.0, precip = 1.5, elev = 1.0)
  )
)

# Performance-optimized configuration
config <- create_optimization_config(
  similarity_config = list(method = "euclidean"),
  spatial_config = list(
    optimization_method = "simulated_annealing",
    max_iterations = 500
  ),
  performance_config = list(
    parallel_processing = TRUE,
    progress_tracking = TRUE
  )
)

# Quality-focused configuration
config <- create_optimization_config(
  similarity_config = list(
    method = "mahalanobis",
    threshold = 0.9
  ),
  spatial_config = list(
    optimization_method = "genetic",
    max_iterations = 1000
  ),
  selection_config = list(
    criteria_weights = c(0.8, 0.2, 0.0),
    selection_strategy = "pareto_optimal"
  )
)
}
\seealso{
\code{\link{optimize_alternative_sites}} for main optimization function,
\code{\link{validate_config}} for configuration validation,
\code{\link{implement_performance_optimizations}} for automatic optimization
}
\author{
Carlos Carbajal
}
\keyword{configuration}
\keyword{optimization}