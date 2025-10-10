# Contributing to geoPick

We welcome contributions to the geoPick package! This document provides guidelines for contributing.

## Types of Contributions

### Bug Reports
- Use the [GitHub issue tracker](https://github.com/yourusername/geoPick/issues)
- Include a minimal reproducible example
- Describe expected vs actual behavior
- Include session information (`sessionInfo()`)

### Feature Requests
- Open an issue to discuss the feature before implementing
- Explain the use case and benefits
- Consider backward compatibility

### Code Contributions
- Fork the repository and create a feature branch
- Follow the coding style guidelines below
- Add tests for new functionality
- Update documentation as needed

## Development Setup

```r
# Install development dependencies
devtools::install_dev_deps()

# Load the package for development
devtools::load_all()

# Run tests
devtools::test()

# Check package
devtools::check()
```

## Coding Style

### R Code Style
- Follow the [tidyverse style guide](https://style.tidyverse.org/)
- Use meaningful variable and function names
- Maximum line length: 80 characters
- Use `<-` for assignment, not `=`
- Add spaces around operators and after commas

### Function Documentation
- Use roxygen2 for documentation
- Include `@param`, `@return`, `@examples`, and `@export` as appropriate
- Provide clear, concise descriptions
- Include examples that can be run

### Example:
```r
#' Calculate environmental similarity between sites
#'
#' This function calculates multivariate environmental similarity using
#' various distance metrics.
#'
#' @param target_values Environmental values at target site
#' @param candidate_values Environmental values at candidate sites
#' @param method Distance metric ("mahalanobis", "euclidean", "gower")
#' @return Numeric vector of similarity scores (0-1 scale)
#' @export
#' @examples
#' target <- c(temp = 15.5, precip = 800)
#' candidates <- matrix(c(15.2, 790, 16.1, 820), nrow = 2, ncol = 2)
#' similarity <- calculate_environmental_similarity(target, candidates)
calculate_environmental_similarity <- function(target_values, 
                                             candidate_values, 
                                             method = "mahalanobis") {
  # Function implementation
}
```

## Testing

### Test Structure
- Tests are located in `tests/testthat/`
- Use descriptive test names
- Test both expected behavior and edge cases
- Include tests for error conditions

### Example Test:
```r
test_that("calculate_environmental_similarity works correctly", {
  target <- c(1.0, 2.0)
  candidates <- matrix(c(1.1, 2.1, 1.5, 2.5), nrow = 2, ncol = 2)
  
  result <- calculate_environmental_similarity(target, candidates)
  
  expect_type(result, "double")
  expect_length(result, 2)
  expect_true(all(result >= 0 & result <= 1))
})
```

### Running Tests
```r
# Run all tests
devtools::test()

# Run specific test file
devtools::test_file("tests/testthat/test-similarity.R")

# Check test coverage
covr::package_coverage()
```

## Documentation

### Vignettes
- Use R Markdown format
- Include practical examples
- Explain the reasoning behind approaches
- Keep code chunks executable

### README Updates
- Update README.Rmd, not README.md directly
- Include new features in the feature list
- Update examples if API changes

## Pull Request Process

1. **Fork and Branch**
   ```bash
   git fork https://github.com/yourusername/geoPick
   git checkout -b feature/your-feature-name
   ```

2. **Make Changes**
   - Write code following style guidelines
   - Add tests for new functionality
   - Update documentation

3. **Test Your Changes**
   ```r
   devtools::test()
   devtools::check()
   ```

4. **Commit and Push**
   ```bash
   git add .
   git commit -m "Add feature: descriptive commit message"
   git push origin feature/your-feature-name
   ```

5. **Create Pull Request**
   - Use a descriptive title
   - Explain what the PR does and why
   - Reference any related issues
   - Include screenshots for UI changes

## Code Review Process

- All submissions require review
- Reviewers will check:
  - Code quality and style
  - Test coverage
  - Documentation completeness
  - Backward compatibility
  - Performance implications

## Performance Considerations

- Profile code for performance bottlenecks
- Consider memory usage for large datasets
- Use vectorized operations when possible
- Add performance tests for critical functions

## Versioning

We use [Semantic Versioning](https://semver.org/):
- **MAJOR**: Incompatible API changes
- **MINOR**: New functionality (backward compatible)
- **PATCH**: Bug fixes (backward compatible)

## Release Process

1. Update version in DESCRIPTION
2. Update NEWS.md with changes
3. Run full test suite
4. Update documentation
5. Create release on GitHub

## Getting Help

- **Questions**: Open a [GitHub Discussion](https://github.com/yourusername/geoPick/discussions)
- **Bugs**: Use the [Issue Tracker](https://github.com/yourusername/geoPick/issues)
- **Email**: Contact maintainers directly for sensitive issues

## Code of Conduct

This project follows the [Contributor Covenant Code of Conduct](https://contributor-covenant.org/version/2/1/CODE_OF_CONDUCT.html). By participating, you agree to uphold this code.

## Recognition

Contributors will be acknowledged in:
- DESCRIPTION file (Authors@R field)
- NEWS.md for significant contributions
- README.md contributors section

## Development Workflow

### Typical Development Cycle
1. **Issue Creation**: Discuss feature/bug in GitHub issues
2. **Branch Creation**: Create feature branch from main
3. **Development**: Write code, tests, and documentation
4. **Local Testing**: Run tests and checks locally
5. **Pull Request**: Submit PR with clear description
6. **Review**: Address reviewer feedback
7. **Merge**: Maintainer merges approved PR

### Continuous Integration
- GitHub Actions runs R CMD check on multiple platforms
- Test coverage is tracked with codecov
- All PRs must pass CI checks

## Resources

- [R Packages Book](https://r-pkgs.org/)
- [Advanced R](https://adv-r.hadley.nz/)
- [Tidyverse Style Guide](https://style.tidyverse.org/)
- [roxygen2 Documentation](https://roxygen2.r-lib.org/)

Thank you for contributing to geoPick!