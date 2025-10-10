# Example Datasets for geoPick Package

This folder contains example datasets that demonstrate the functionality of the `geoPick` package. These datasets provide realistic examples for learning, testing, and exploring alternative site optimization techniques.

## Available Datasets

### 1. Inaccessible Sites (`inaccessible_sites`)

**Description**: Environmental monitoring sites that have become inaccessible for various reasons.

**Structure**: 18 sites across 3 ecosystem types
- **Forest sites** (8): Higher elevation forested areas
- **Grassland sites** (6): Moderate elevation grassland ecosystems  
- **Wetland sites** (4): Lower elevation wetland areas

**Variables**:
- `site_id`: Unique identifier (e.g., "FOR_001", "GRA_001", "WET_001")
- `x`, `y`: Spatial coordinates
- `ecosystem`: Ecosystem type ("forest", "grassland", "wetland")
- `elevation`: Elevation in meters above sea level
- `established`: Date when site was originally established
- `priority`: Site priority level ("high", "medium", "low")
- `reason_inaccessible`: Why the site became inaccessible

**Common inaccessibility reasons**:
- Landowner denial
- Road closures
- Safety concerns
- Budget cuts
- Land use changes
- Flooding
- Access restrictions

### 2. Accessible Sites (`accessible_sites`)

**Description**: Environmental monitoring sites that remain accessible and can provide spatial context for optimization.

**Structure**: 12 sites distributed across the study area

**Variables**:
- `site_id`: Unique identifier ("ACC_001" to "ACC_012")
- `x`, `y`: Spatial coordinates
- `ecosystem`: Ecosystem type
- `elevation`: Elevation in meters
- `established`: Establishment date
- `status`: All marked as "accessible"

**Purpose**: Used as existing sites in spatial optimization to:
- Maintain good spatial distribution
- Avoid clustering in accessible areas
- Ensure minimum distance requirements
- Preserve sampling design integrity

### 3. Environmental Data (`environmental_data`)

**Description**: Comprehensive environmental variables across a 120×120 grid covering the study area.

**Structure**: 14,400 grid points with 6 environmental variables

**Continuous Variables**:
- `temperature`: Mean annual temperature (°C)
- `precipitation`: Annual precipitation (mm)
- `elevation`: Elevation above sea level (m)
- `slope`: Terrain slope (degrees)
- `soil_ph`: Soil pH (0-14 scale)

**Categorical Variable**:
- `landcover`: Land cover type ("wetland", "grassland", "forest")

**Spatial Coordinates**:
- `x`, `y`: Grid point coordinates

**Spatial Patterns**:
- Temperature varies with latitude and elevation
- Precipitation shows topographic effects
- Elevation creates realistic terrain variation
- Land cover is elevation and moisture dependent
- All variables show realistic spatial autocorrelation

### 4. Test Sites (`test_sites`)

**Description**: Subset of 5 inaccessible sites for quick testing and examples.

**Structure**: 5 sites selected from different ecosystems

**Purpose**:
- Learning package functionality
- Quick testing of configurations
- Vignette examples
- Performance benchmarking

### 5. Test Environmental Data (`test_environmental_data`)

**Description**: Simplified environmental dataset for quick testing.

**Structure**: 2,500 grid points (50×50) with 3 variables

**Variables**:
- `temperature`: Simplified temperature data
- `precipitation`: Simplified precipitation data
- `elevation`: Simplified elevation data
- `x`, `y`: Grid coordinates

**Purpose**:
- Fast processing for examples
- Learning and testing
- Development and debugging

### 6. Example Configuration (`example_config`)

**Description**: Pre-configured optimization setup demonstrating best practices.

**Configuration**:
- **Similarity**: Mahalanobis distance with variable weights
- **Spatial**: Simulated annealing with 500 iterations
- **Selection**: Weighted sum with 60% similarity, 30% spatial, 10% accessibility
- **Performance**: Optimized for moderate-sized problems

## Loading Datasets

### Method 1: Individual Creation Functions

```r
library(geoPick)

# Create individual datasets
inaccessible_sites <- create_inaccessible_sites_data()
accessible_sites <- create_accessible_sites_data()
environmental_data <- create_environmental_data()
test_sites <- create_test_sites_data()
test_environmental_data <- create_test_environmental_data()
```

### Method 2: Load All at Once

```r
library(geoPick)

# Load all example datasets
load_example_datasets()

# All datasets are now available in your environment
head(inaccessible_sites)
str(environmental_data)
```

## Usage Examples

### Basic Optimization

```r
library(geoPick)
load_example_datasets()

# Run basic optimization
results <- optimize_alternative_sites(
  inaccessible_sites = test_sites,
  raster_data = test_environmental_data,
  buffer_distance = 75
)

print(results)
```

### Advanced Configuration

```r
# Use the example configuration
results <- optimize_alternative_sites(
  inaccessible_sites = inaccessible_sites,
  raster_data = environmental_data,
  config = example_config,
  buffer_distance = 100,
  existing_sites = accessible_sites
)
```

### Data Exploration

```r
# Explore the datasets
table(inaccessible_sites$ecosystem)
summary(environmental_data$temperature)
plot(inaccessible_sites$x, inaccessible_sites$y, 
     col = as.factor(inaccessible_sites$ecosystem))
```

## Data Quality

All datasets have been designed with:
- **Realistic spatial patterns** and autocorrelation
- **No missing values** in critical variables
- **Consistent coordinate systems** across all datasets
- **Appropriate variable ranges** and distributions
- **Logical relationships** between variables (e.g., elevation and land cover)

## Use Cases

These datasets are suitable for:

1. **Learning**: Understanding package functionality
2. **Testing**: Validating configurations and methods
3. **Benchmarking**: Comparing algorithm performance
4. **Development**: Testing new features and modifications
5. **Teaching**: Demonstrating spatial optimization concepts
6. **Research**: Exploring alternative site selection methods

## Data Sources

All datasets are **simulated** but based on realistic patterns commonly found in:
- Environmental monitoring networks
- Ecological sampling designs
- Landscape-scale environmental gradients
- Typical field study constraints and challenges

The data generation process ensures:
- Spatial realism through appropriate correlation structures
- Environmental realism through known ecological relationships
- Practical realism through common field study challenges

## File Formats

Datasets are created dynamically using R functions rather than stored as static files. This approach:
- Reduces package size
- Allows customization (e.g., different random seeds)
- Ensures reproducibility
- Facilitates updates and modifications

For static data files, the creation functions can be used to generate and save datasets in any desired format (CSV, RDS, etc.).

## Contributing

If you have suggestions for improving these datasets or would like to contribute additional example datasets, please:

1. Open an issue on GitHub
2. Describe the proposed dataset and its use case
3. Provide example code or data structure
4. Explain how it would benefit users

## Citation

When using these datasets in publications or presentations, please cite the geoPick package and acknowledge that the data are simulated examples designed for demonstration purposes.