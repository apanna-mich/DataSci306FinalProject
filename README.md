# DataSci306FinalProject

# Where Work Pays: Industry and Geographic Wage Differences

## Project Overview

This project explores how wages vary across industries, occupations,
and geographic locations in the United States using data from the
U.S. Bureau of Labor Statistics (BLS).

Our goal is to understand how industry, location, workplace size,
and economic trends are associated with wage differences through
an interactive R Shiny dashboard.

## Datasets

We selected all four BLS datasets to provide a comprehensive view
of the U.S. labor market.

- **QCEW County (Primary Dataset):** County-level employment,
  weekly wages, industry information, and establishment counts.
- **OEWS National:** National occupational employment and wage data.
- **OEWS Metro:** Occupational employment and wage data across
  metropolitan areas.
- **BLS Time Series:** Historical economic indicators, including
  wages, inflation, unemployment, and job turnover.

QCEW County serves as our primary dataset, while the remaining
datasets support additional comparisons and economic context.

## Research Questions

1. How do average weekly wages differ across industries and
   geographic regions?
2. How do employment-weighted wages compare with typical county
   wages across industries?
3. How do occupational wages in metropolitan areas compare
   with national wages?
4. How has wage growth compared with inflation over time?
5. How are industry and workplace size associated with
   county-level weekly wages?

## Data Cleaning and Preparation

- Downloaded and loaded all four BLS datasets.
- Downloaded national QCEW benchmarks for wage comparisons.
- Audited missing values across all datasets.
- Retained missing October 2025 time-series observations.
- Removed non-county records and territories from QCEW data.
- Standardized industry names.
- Assigned counties to geographic regions.
- Filtered OEWS data to detailed occupations.
- Applied a minimum employment threshold of 50 workers
  for county analysis.
- Applied a minimum employment threshold of 500 workers
  for metropolitan analysis.

## Feature Engineering

The following derived features were created:

- Workers per establishment
- Log employment
- Log workplace size
- Geographic regions
- Occupational wage spread ratios
- Occupational wage gaps
- Occupational pay skew
- Metropolitan pay premiums
- Year-over-year percentage changes

## Statistical Hypothesis Testing

We conducted a one-way ANOVA to investigate whether average
weekly wages differ across six industries.

**Null Hypothesis (H0):** Mean weekly wages are equal across
all six industries.

**Alternative Hypothesis (H1):** At least one industry has
a different mean weekly wage.

### Results

- Sample size: 13,094 observations
- F-statistic: approximately 1,447
- P-value: < 2e-16
- Significance level: 0.05

We reject the null hypothesis under standard ANOVA assumptions.
The results suggest that at least one industry has a significantly
different mean weekly wage.

One limitation is that observations from the same county
may not be independent.

## Dashboard Structure

### Tab 1: Overview and Data Audit

- Project introduction
- Research questions
- Summary statistics
- Data cleaning and audit summary
- Engineered features

### Tab 2: Interactive Data Story and Charts

Interactive filters:
- Year range for wage growth and inflation
- Occupation selection for metropolitan wage comparisons
- Industry
- Geographic region
- Minimum county employment

Implemented visualizations:

1. Boxplot: County wage distribution and weighted wages
2. Line chart: Wage growth vs. inflation over time
3. Histogram: Distribution of county weekly wages
4. Bar chart: Average weekly wages by industry
5. Scatterplot: Workplace size vs. weekly wages
6. Lollipop chart: Metropolitan vs. national occupational pay

### Tab 3: Hypothesis Testing and Regression

- ANOVA hypothesis test
- Linear regression model
- Model diagnostics
- Interactive wage predictor

## Tools and Technologies

- R
- RStudio
- Tidyverse
- ggplot2
- Shiny
- shinydashboard
- broom
- Git and GitHub

## Data Source

U.S. Bureau of Labor Statistics (BLS)
https://www.bls.gov/

## How to Run the Dashboard

Install the required R packages:

```r
install.packages(c(
  "shiny", "shinydashboard", "tidyverse",
  "lubridate", "scales", "broom",
  "httr2", "readxl"
))
```

Open the project in RStudio. The required CSV files are included in the `data/` folder. If the datasets need to be downloaded again, run `Rscript fetch_bls_data.R` from the project directory in the Terminal.

To launch the dashboard, run:

```r
shiny::runApp()
```

## Key Findings

- Under the default nationwide selection, employment-weighted
  weekly wages exceed median county wages across all six industries.
- Information Tech Media has the largest weighted-versus-unweighted
  wage gap at 154.1%.
- Approximately 93.2% of Information Tech Media employment and
  94.3% of Finance Insurance employment are concentrated in counties
  with wages above their respective industry county medians.
- County-weighted national wage estimates are within 2.5% of
  official BLS national benchmarks.
- Inflation outpaced wage growth during much of 2021–2022,
  while wage growth generally exceeded inflation again from
  late 2023 through 2025.
- One-way ANOVA indicates significant differences in mean weekly
  wages across industries under standard ANOVA assumptions.
- The multiple linear regression model has an adjusted R-squared
  of approximately 38.1%.
## Model Limitations

The regression model identifies associations rather than causal relationships. Heteroscedasticity, potential dependence between observations from the same county, omitted variables, and geographic cost-of-living differences limit the interpretation of the results.



## Project Submission Links

- **GitHub Repository:** https://github.com/apanna-mich/DataSci306FinalProject.git
- **Video Presentation:** https://drive.google.com/file/d/1T_wpYzeoWXXVuXkeZCtkqG4X2TUTPlJB/view?usp=sharing
- **Posit Connect Cloud Deployment (Extra Credit):** https://01a26255-eb30-c45c-6157-c440d8850e3d.share.connect.posit.cloud/

## Reproducibility

The project includes the original data acquisition script,
all required CSV datasets, and an `renv.lock` file documenting
the R package dependencies used to develop the dashboard.

To restore the recorded package environment, run:

    install.packages("renv")
    renv::restore()
