# Generate explanation text for site selection

Generate explanation text for site selection

## Usage

``` r
explain_site_selection(
  breakdown_df,
  site_id,
  criteria_names = NULL,
  weights = NULL
)
```

## Arguments

- breakdown_df:

  Scoring breakdown data frame from create_scoring_breakdown

- site_id:

  Site ID to explain

- criteria_names:

  Names of criteria

- weights:

  Criteria weights

## Value

Character string explaining the selection
