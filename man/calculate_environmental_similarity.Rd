\name{calculate_environmental_similarity}
\alias{calculate_environmental_similarity}
\title{Calculate Environmental Similarity}
\description{
Calculates multivariate environmental similarity between target sites and 
candidate alternative sites using various distance metrics. Supports continuous 
and categorical variables with flexible weighting and normalization options.
}
\usage{
calculate_environmental_similarity(
  target_values,
  candidate_values,
  categorical_vars = NULL,
  weights = NULL,
  method = "mahalanobis",
  normalize = TRUE,
  missing_method = "pairwise"
)
}
\arguments{
\item{target_values}{Environmental values at target site. Can be a vector, 
single-row data.frame, or named vector.}

\item{candidate_values}{Environmental values at candidate sites. Matrix or 
data.frame with sites as rows and variables as columns.}

\item{categorical_vars}{Character vector of categorical variable names. 
Only used with Gower distance.}

\item{weights}{Named vector of variable importance weights. Higher values 
indicate more important variables.}

\item{method}{Distance metric to use:
\itemize{
\item "mahalanobis": Accounts for variable correlations and scaling
\item "euclidean": Simple Euclidean distance with normalization
\item "gower": Handles mixed continuous/categorical data
}}

\item{normalize}{Logical. Whether to normalize variables before distance 
calculation. Recommended for variables with different scales.}

\item{missing_method}{Method for handling missing values:
\itemize{
\item "pairwise": Use available data for each comparison
\item "listwise": Remove cases with any missing values
\item "mean": Impute missing values with variable means
\item "median": Impute missing values with variable medians
}}
}
\value{
Numeric vector of similarity scores between 0 and 1, where 1 indicates 
perfect similarity and 0 indicates maximum dissimilarity. Length equals 
the number of candidate sites.
}
\details{
This function implements three main distance metrics:

\strong{Mahalanobis Distance:} Accounts for variable correlations and different 
scales. Best for continuous variables when correlations are important. 
Automatically handles singular covariance matrices with regularization.

\strong{Euclidean Distance:} Simple geometric distance after normalization. 
Fastest method, good for independent variables or when correlations are not 
important.

\strong{Gower Distance:} Designed for mixed data types (continuous and categorical). 
Handles each variable type appropriately and combines them into a single 
distance measure.

Variable weights allow emphasizing more important environmental factors. 
The function automatically converts distances to similarity scores using 
exponential transformation for intuitive interpretation.
}
\examples{
# Basic similarity calculation
target <- c(temp = 15.5, precip = 800, elev = 1200)
candidates <- matrix(c(
  15.2, 790, 1180,
  16.1, 820, 1250,
  14.8, 780, 1150
), nrow = 3, ncol = 3, byrow = TRUE)
colnames(candidates) <- c("temp", "precip", "elev")

# Euclidean distance
similarity_eucl <- calculate_environmental_similarity(
  target_values = target,
  candidate_values = candidates,
  method = "euclidean"
)

# Mahalanobis distance with variable weights
weights <- c(temp = 2.0, precip = 1.5, elev = 1.0)
similarity_mahal <- calculate_environmental_similarity(
  target_values = target,
  candidate_values = candidates,
  weights = weights,
  method = "mahalanobis"
)

# Mixed data with Gower distance
mixed_data <- data.frame(
  temp = c(15.2, 16.1, 14.8),
  precip = c(790, 820, 780),
  landcover = c("forest", "grassland", "forest"),
  soil = c("clay", "sand", "loam")
)

similarity_gower <- calculate_environmental_similarity(
  target_values = c(temp = 15.5, precip = 800, 
                   landcover = "forest", soil = "clay"),
  candidate_values = mixed_data,
  categorical_vars = c("landcover", "soil"),
  method = "gower"
)
}
\seealso{
\code{\link{normalize_environmental_data}} for data preprocessing,
\code{\link{compute_mahalanobis_distance}}, \code{\link{compute_euclidean_distance}}, 
\code{\link{compute_gower_distance}} for specific distance calculations,
\code{\link{calculate_environmental_similarity_fast}} for optimized version
}
\author{
Carlos Carbajal
}
\keyword{similarity}
\keyword{distance}
\keyword{environmental}