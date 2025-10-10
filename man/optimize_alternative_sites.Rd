\name{optimize_alternative_sites}
\alias{optimize_alternative_sites}
\title{Optimize Alternative Site Selection}
\description{
Main function for optimizing alternative site selection with advanced algorithms.
Integrates environmental similarity, spatial optimization, and multi-criteria 
decision making to find high-quality replacement sites for inaccessible locations.
}
\usage{
optimize_alternative_sites(
  inaccessible_sites,
  raster_data,
  config = create_optimization_config(),
  buffer_distance = 250,
  existing_sites = NULL
)
}
\arguments{
\item{inaccessible_sites}{Data frame with x,y coordinates of inaccessible sites.
Must contain columns named 'x' and 'y' with numeric coordinates.}

\item{raster_data}{SpatRaster object containing environmental covariates.
Should have multiple layers representing different environmental variables.}

\item{config}{optimization_config object with algorithm parameters. 
Created using \code{\link{create_optimization_config}}.}

\item{buffer_distance}{Buffer distance in map units around each inaccessible site
where alternative sites will be searched. Default is 250 units.}

\item{existing_sites}{Optional data frame with coordinates of existing accessible 
sites. Used for spatial optimization to maintain good distribution patterns.}
}
\value{
A \code{selection_results} object containing:
\item{alternative_sites}{Data frame with selected alternative sites and their scores}
\item{quality_metrics}{Comprehensive quality assessment metrics}
\item{diagnostics}{Diagnostic information and failure analysis}
\item{processing_info}{Processing time and algorithm information}
}
\details{
This function implements a comprehensive workflow for alternative site selection:

1. \strong{Candidate Extraction}: Identifies potential alternative sites within 
   buffer zones around inaccessible locations
2. \strong{Environmental Similarity}: Calculates similarity between inaccessible 
   and candidate sites using advanced distance metrics
3. \strong{Spatial Optimization}: Optimizes spatial distribution using algorithms 
   like simulated annealing or genetic algorithms
4. \strong{Multi-Criteria Selection}: Combines environmental, spatial, and 
   accessibility criteria for final selection

The function supports multiple similarity methods (Mahalanobis, Euclidean, Gower),
spatial optimization algorithms, and handles both continuous and categorical 
environmental variables.
}
\examples{
\dontrun{
# Basic usage
library(terra)

# Create example data
inaccessible_sites <- data.frame(
  x = c(100, 200, 300),
  y = c(150, 250, 350)
)

# Load environmental raster (replace with your data)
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

# Custom configuration
config <- create_optimization_config()
config$similarity$method <- "mahalanobis"
config$similarity$threshold <- 0.8

results <- optimize_alternative_sites(
  inaccessible_sites = inaccessible_sites,
  raster_data = raster_data,
  config = config,
  buffer_distance = 400
)
}
}
\seealso{
\code{\link{create_optimization_config}} for configuration options,
\code{\link{calculate_environmental_similarity}} for similarity methods,
\code{\link{optimize_spatial_selection}} for spatial optimization,
\code{\link{evaluate_spatial_distribution}} for quality assessment
}
\author{
Your Name
}
\keyword{spatial}
\keyword{optimization}
\keyword{environmental}