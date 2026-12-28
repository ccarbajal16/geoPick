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
Use one or more layers in the same projected coordinate system as the sites.}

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
3. \strong{Separation}: Excludes candidates closer than \code{min_distance}
   to an existing site. For nearest existing distance d and search radius r,
   the spatial score is d/(d+r), or 0.5 if no existing sites are supplied.
4. \strong{Scoring}: Returns the highest weighted score among eligible points,
   optionally restricting the choice to the Pareto frontier. Ties go to
   the first sampled point. The default accessibility score is 1;
   verify access separately before fieldwork.

Each original site is processed independently. Use
\code{\link{optimize_spatial_selection}} for joint selection of multiple sites.
}
\examples{
sites <- data.frame(x = c(100, 200, 300), y = c(100, 200, 300))
r <- terra::rast(nrows = 20, ncols = 20, xmin = 0, xmax = 400,
                 ymin = 0, ymax = 400, crs = "EPSG:32618")
r <- terra::setValues(r, seq_len(terra::ncell(r)))
config <- create_optimization_config(
  performance_config = list(parallel_processing = FALSE)
)
set.seed(42)
results <- optimize_alternative_sites(sites, r, config, buffer_distance = 50)
results$alternative_sites
results$diagnostics$failed_sites
}
\seealso{
\code{\link{create_optimization_config}} for configuration options,
\code{\link{calculate_environmental_similarity}} for similarity methods,
\code{\link{optimize_spatial_selection}} for spatial optimization,
\code{\link{evaluate_spatial_distribution}} for quality assessment
}
\author{
Carlos Carbajal
}
\keyword{spatial}
\keyword{optimization}
\keyword{environmental}