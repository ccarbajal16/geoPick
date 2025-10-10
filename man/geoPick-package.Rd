\name{geoPick-package}
\alias{geoPick-package}
\alias{geoPick}
\docType{package}
\title{
\packageTitle{geoPick}
}
\description{
\packageDescription{geoPick}
}
\details{
The \code{geoPick} package provides advanced algorithms for optimizing 
alternative sampling site selection when original locations become inaccessible. 
This is a common problem in environmental monitoring, ecological research, and 
field studies where sites may become unavailable due to access restrictions, 
environmental changes, or logistical constraints.

\strong{Key Features:}
\itemize{
\item \strong{Advanced Environmental Similarity}: Multiple distance metrics 
  (Mahalanobis, Euclidean, Gower) with support for mixed data types
\item \strong{Spatial Optimization}: Sophisticated algorithms (simulated annealing, 
  genetic algorithms) for optimal spatial distribution
\item \strong{Multi-Criteria Decision Making}: Flexible weighting of environmental 
  similarity, spatial quality, and accessibility constraints
\item \strong{Performance Optimization}: Parallel processing, memory management, 
  and adaptive algorithms for large datasets
\item \strong{Comprehensive Validation}: Built-in quality assessment, diagnostic 
  tools, and performance benchmarking
}

\strong{Main Functions:}
\itemize{
\item \code{\link{optimize_alternative_sites}}: Main optimization function
\item \code{\link{create_optimization_config}}: Configuration management
\item \code{\link{calculate_environmental_similarity}}: Similarity calculations
\item \code{\link{optimize_spatial_selection}}: Spatial optimization
\item \code{\link{evaluate_spatial_distribution}}: Quality assessment
}

\strong{Typical Workflow:}
\enumerate{
\item Prepare inaccessible sites data and environmental raster layers
\item Configure optimization parameters using \code{create_optimization_config()}
\item Run optimization with \code{optimize_alternative_sites()}
\item Evaluate results using built-in quality metrics
\item Export and visualize selected alternative sites
}

The package is designed to handle datasets of various sizes efficiently while 
providing detailed quality metrics and diagnostic information to ensure the 
selected alternative sites maintain the statistical and environmental properties 
of the original sampling design.
}
\author{
\packageAuthor{geoPick}

Maintainer: \packageMaintainer{geoPick}
}
\references{
For methodological background on spatial optimization and environmental 
similarity metrics, see the package vignettes and documentation.
}
\keyword{package}
\keyword{spatial}
\keyword{optimization}
\keyword{environmental}
\seealso{
Useful links:
\itemize{
\item \url{https://github.com/yourusername/geoPick}
\item Report bugs at \url{https://github.com/yourusername/geoPick/issues}
}
}
\examples{
\dontrun{
# Quick start example
library(geoPick)
library(terra)

# Load your data
inaccessible_sites <- data.frame(
  x = c(100, 200, 300),
  y = c(150, 250, 350)
)

# Load environmental raster
raster_data <- rast("environmental_layers.tif")

# Run optimization
results <- optimize_alternative_sites(
  inaccessible_sites = inaccessible_sites,
  raster_data = raster_data,
  buffer_distance = 500
)

# View results
print(results)
summary(results$alternative_sites)

# For more examples, see:
# vignette("geoPick-introduction")
# vignette("advanced-optimization")
}
}