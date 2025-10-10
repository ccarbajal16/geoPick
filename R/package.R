# geoPick Package
# ============================================================================

#' geoPick - Alternative Sites Optimization
#'
#' This package provides advanced algorithms for optimizing alternative site
#' selection in ecological sampling when original sites become inaccessible.
#' It implements environmental similarity metrics, spatial optimization algorithms,
#' and multi-criteria decision making to ensure high-quality replacement sites.
#'
#' @section Main Functions:
#' \itemize{
#'   \item \code{\link{optimize_alternative_sites}}: Main optimization interface
#'   \item \code{\link{create_optimization_config}}: Configuration management
#'   \item \code{\link{create_site_data}}: Site data object creation
#' }
#'
#' @section Similarity Metrics:
#' \itemize{
#'   \item \code{\link{calculate_environmental_similarity}}: Multivariate similarity
#'   \item \code{\link{compute_mahalanobis_distance}}: Mahalanobis distance
#'   \item \code{\link{compute_gower_distance}}: Gower distance for mixed data
#' }
#'
#' @section Spatial Optimization:
#' \itemize{
#'   \item \code{\link{optimize_spatial_selection}}: Spatial optimization interface
#'   \item \code{\link{simulated_annealing_optimizer}}: Simulated annealing algorithm
#'   \item \code{\link{genetic_algorithm_optimizer}}: Genetic algorithm
#' }
#'
#' @section Multi-Criteria Decision Making:
#' \itemize{
#'   \item \code{\link{multi_criteria_selection}}: Multi-criteria selection
#'   \item \code{\link{calculate_composite_scores}}: Composite scoring
#'   \item \code{\link{apply_pareto_optimization}}: Pareto optimization
#' }
#'
#' @section Performance Evaluation:
#' \itemize{
#'   \item \code{\link{evaluate_selection_quality}}: Quality evaluation
#'   \item \code{\link{calculate_similarity_statistics}}: Similarity statistics
#'   \item \code{\link{evaluate_spatial_distribution}}: Spatial evaluation
#' }
#'
#' @docType package
#' @name geoPick
#' @aliases geoPick-package
NULL

# Import required packages
#' @import terra
#' @import sf
#' @importFrom stats runif median sd complete.cases
#' @importFrom utils modifyList str
NULL