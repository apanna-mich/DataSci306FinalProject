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
- Metropolitan pay premiums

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

- Industry
- Geographic region
- Minimum county employment

Planned visualizations:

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

## Project Progress

- [x] Download BLS datasets
- [x] Download national benchmarks
- [x] Step 1A: Load datasets
- [x] Step 1B: Data cleaning and auditing
- [x] Feature engineering
- [x] Step 2: Statistical hypothesis testing
- [x] Step 3: Overview UI
- [x] Step 4A: Interactive sidebar filter UI
- [ ] Step 4B: Visualizations
- [ ] Step 5: Regression and predictor UI
- [ ] Step 6: Server implementation
- [ ] Weighted vs. unweighted wage investigation
- [ ] Step 7: Linear regression and live predictor
- [ ] Written insights and interpretations
- [ ] Final dashboard testing
- [ ] Posit Connect Cloud deployment
- [ ] Video presentation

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

##KHADEJA'S UPDATE
What I completed:
  - Connected the industry, geographic region, and minimum employment filters to reactive datasets.
  - Implemented three dynamic KPI cards: total employment, employment-weighted weekly wage, and median county weekly wage.
  - Completed the weighted vs. unweighted wage investigation, including the percentage gap across industries.
  - Verified our national weighted wage calculations against the official BLS US000 benchmarks. All six industries were within     2.5% of the official values.
- Completed all six interactive visualizations:
- Boxplot — County wage distributions vs. employment-weighted wages.
- Line chart — Wage growth vs. inflation, with an interactive year-range slider.
- Histogram — County weekly wage distribution.
- Bar chart — Employment-weighted weekly wages by industry.
- Scatterplot — Workplace size vs. weekly wages, with a fitted regression line.
- Lollipop chart — Metropolitan occupational pay premiums, with an interactive occupation dropdown.
- Added written insights and interpretations for all six charts.
- Tested all six visualizations and interactive filters successfully.

What still needs to be completed (for Tasni)
- Tab 1 — Overview & Data Audit
- Finalize the project title and introduction.
- Implement the three Overview KPI cards.
- Display the data cleaning and missing-value audit results.
- Complete the engineered features table.
- Most of the underlying calculations for these sections are already in your original code.
- Tab 3 — Hypothesis Testing, Regression & Predictor
  - Display the ANOVA results you already calculated, including the hypotheses, p-value, conclusion, and limitations.
  - Fit a multiple linear regression model using lm(). I suggest predicting average weekly wages using log workplace size, industry, and geographic region.
  - Display the fitted equation, coefficient table, R-squared, adjusted R-squared, and other required model statistics.
  - Create regression diagnostic plots and interpret the results.
  - Implement the interactive wage predictor using predict() with confidence intervals and a benchmark comparison.
  - Add written interpretations and model limitations.


Make sure to pull my latest changes before continuing. I stopped after completing the written insight for Chart 6, so I haven't made any additional changes to Tabs 1 or 3.
