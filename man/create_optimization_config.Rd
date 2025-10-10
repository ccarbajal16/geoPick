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
  similarity = NULL,
  spatial = NULL,
  selection = NULL,
  performance = NULL
)
}
\arguments{
\item{similarity}{List with similarity algorithm parameters. See Details.}

\item{spatial}{List with spatial optimization parameters. See Details.}

\item{selection}{List with selection strategy parameters. See Details.}

\item{performance}{List with performance optimization parameters. See Details.}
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
\item \code{normalize}: Whether to normalize variables before calculation
\item \code{missing_method}: How to handle missing values
}

\strong{Spatial Parameters:}
\itemize{
\item \code{optimization_method}: Algorithm ("simulated_annealing", "genetic", "random", "auto")
\item \code{min_distance}: Minimum distance between selected sites
\item \code{max_iterations}: Maximum optimization iterations
\item \code{early_termination}: Enable early stopping based on convergence
}

\strong{Selection Parameters:}
\itemize{
\item \code{criteria_weights}: Weights for [similarity, spatial, accessibility]
\item \code{selection_strategy}: Method ("weighted_sum", "pareto_optimal")
\item \code{tie_breaking}: How to handle tied scores
}

\strong{Performance Parameters:}
\itemize{
\item \code{parallel_processing}: Enable multi-core processing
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
  similarity = list(
    method = "mahalanobis",
    threshold = 0.8,
    variable_weights = c(temp = 2.0, precip = 1.5, elev = 1.0)
  )
)

# Performance-optimized configuration
config <- create_optimization_config(
  similarity = list(method = "euclidean"),
  spatial = list(
    optimization_method = "simulated_annealing",
    max_iterations = 500
  ),
  performance = list(
    parallel_processing = TRUE,
    progress_tracking = TRUE
  )
)

# Quality-focused configuration
config <- create_optimization_config(
  similarity = list(
    method = "mahalanobis",
    threshold = 0.9
  ),
  spatial = list(
    optimization_method = "genetic",
    max_iterations = 1000
  ),
  selection = list(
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
Your Name
}
\keyword{configuration}
\keyword{optimization}