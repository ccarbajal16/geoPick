# Generate improvement recommendations

Recommendations follow from the recorded failure reasons and the quality
ratings, so a selection without problems receives none.

## Usage

``` r
generate_improvement_recommendations(failure_analysis, quality_assessment)
```

## Arguments

- failure_analysis:

  Failure analysis results

- quality_assessment:

  Quality assessment results

## Value

List with character vectors `high_priority` and `medium_priority`
