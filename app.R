# ==============================================================================
# FINAL PROJECT STARTER SHINY APP (3-TAB TEMPLATE - app.R)
# ==============================================================================
# How to run this app:
#   0. Prerequisites: Make sure R (>= 4.1.0, recommended 4.4.x or 4.5.x) and
#      RStudio Desktop are installed on your computer first, along with the
#      required packages (run once inside the R Console):
#        install.packages(c("shiny", "shinydashboard", "tidyverse", "scales", "broom"))
#   1. Download the BLS CSVs into `data/` (run once in Terminal):
#        Rscript fetch_bls_data.R
#   2. Do NOT rename this file - leave it named `app.R` right next to the `data/`
#      folder so RStudio's green "Run App" button and `shiny::runApp()` find it.
#   3. Launch the app using either method:
#      (a) RStudio (easiest): Open `app.R` and click the green "Run App" button
#          at the top-right of the script editor.
#      (b) R Console (the `>` prompt - NOT bash/Terminal!):
#          - In RStudio: click the "Console" tab (bottom-left pane with the `>`
#            prompt), set your working directory (Session -> Set Working
#            Directory -> To Source File Location), then type:
#              shiny::runApp()
#          - From a system Terminal (macOS / Linux / Windows): first `cd` into
#            your project folder, type `R` and press Enter to open the
#            interactive R Console (`>`), then type:
#              shiny::runApp()
#            (Type `q()` to exit the R Console when finished. Do NOT type
#            `shiny::runApp()` directly into bash/Terminal.)
#      To stop the app, click the red Stop icon in RStudio (or press Ctrl+C).
#   4. Fill in your R code at each clearly marked `# TODO (STEP 1..7)` section.
#
# All responsive CSS (side-by-side KPI cards, smooth right-pane scrolling,
# mobile/narrow sidebar overlay, and auto-resizing plots) is ALREADY built in -
# you do NOT need to write any CSS! (You are welcome to customize the styling
# or design a different dashboard layout if you like, but it is not required.)
# ==============================================================================

library(shiny)
library(shinydashboard)
library(tidyverse)
library(lubridate)
library(scales)
library(broom)

# Shared colorblind-safe ggplot2 theme (feel free to customize)
theme_bls <- function(base_size = 12) {
  theme_minimal(base_size = base_size) +
    theme(
      plot.title       = element_text(face = "bold", size = base_size + 1.5, margin = margin(b = 4)),
      plot.subtitle    = element_text(color = "#4a5568", size = base_size - 0.8, margin = margin(b = 8)),
      plot.caption     = element_text(color = "#718096", size = base_size - 2.5, hjust = 0, margin = margin(t = 8)),
      panel.grid.minor = element_blank(),
      strip.text       = element_text(face = "bold", size = base_size - 0.8),
      legend.position  = "top",
      plot.margin      = margin(10, 18, 10, 10)
    )
}

# Helper placeholder plot so the starter app runs cleanly before you add charts
placeholder_plot <- function(msg) {
  ggplot() +
    annotate("text", x = 0.5, y = 0.5, label = msg, size = 4.5, color = "#718096", fontface = "italic") +
    theme_void()
}

# Ready-to-use lookup table: 2-digit State FIPS -> postal abbreviation & U.S. Census Region
# Use with QCEW via: mutate(state_fips = str_sub(area_fips, 1, 2)) |> left_join(state_lookup, by = "state_fips")
state_lookup <- tibble(
  state_fips = c(
    "01","02","04","05","06","08","09","10","11","12","13","15","16","17","18",
    "19","20","21","22","23","24","25","26","27","28","29","30","31","32","33",
    "34","35","36","37","38","39","40","41","42","44","45","46","47","48","49",
    "50","51","53","54","55","56"
  ),
  state_abbr = c(
    "AL","AK","AZ","AR","CA","CO","CT","DE","DC","FL","GA","HI","ID","IL","IN",
    "IA","KS","KY","LA","ME","MD","MA","MI","MN","MS","MO","MT","NE","NV","NH",
    "NJ","NM","NY","NC","ND","OH","OK","OR","PA","RI","SC","SD","TN","TX","UT",
    "VT","VA","WA","WV","WI","WY"
  ),
  region = c(
    "South","West","West","South","West","West","Northeast","South","South","South","South","West","West","Midwest","Midwest",
    "Midwest","Midwest","South","South","Northeast","South","Northeast","Midwest","Midwest","South","Midwest","West","Midwest","West","Northeast",
    "Northeast","West","Northeast","South","Midwest","Midwest","South","West","Northeast","Northeast","South","Midwest","South","South","West",
    "Northeast","South","West","South","Midwest","West"
  )
)

# ==============================================================================
# TODO (STEP 1): LOAD & CLEAN YOUR BLS DATASETS (AT THE TOP OF app.R)
# ==============================================================================
# Put your data-loading, auditing, cleaning, and feature-engineering R code
# right here in the TOP section of app.R (above `ui <-` and `server <-`).
# No separate .Rmd or extra script is needed! Code up here runs ONCE when the
# app starts, and every object you create is automatically available inside
# `server()` below.
#
# Choose at least 2 BLS datasets from `data/` that match your Task 1 lens.
# IMPORTANT: Never call install.packages() or live BLS APIs inside app.R!
#
# 1a. Uncomment and load the CSVs you plan to use from `data/`:
# --- YOUR CODE HERE (STEP 1a: Load CSVs from data/) --------------------------
qcew_raw <- read_csv(
  "data/bls_qcew_county.csv",
  col_types = cols(area_fips = col_character(), industry_code = col_character(), .default = col_guess()),
  show_col_types = FALSE
)
ts_raw   <- read_csv("data/bls_timeseries.csv", show_col_types = FALSE)
oews_nat <- read_csv(
  "data/bls_oews_national.csv",
  col_types = cols(area = col_character(), occ_code = col_character(), .default = col_guess()),
  show_col_types = FALSE
)
oews_msa <- read_csv(
  "data/bls_oews_msa.csv",
  col_types = cols(area = col_character(), occ_code = col_character(), .default = col_guess()),
  show_col_types = FALSE
)

qcew_benchmark <- read_csv(
  "data/bls_qcew_benchmark.csv",
  col_types = cols(
    area_fips = col_character(),
    industry_code = col_character(),
    .default = col_guess()
  ),
  show_col_types = FALSE
)

# --- END STEP 1a -------------------------------------------------------------

# 1b. TODO (Task 2): Write your data audit, cleaning, and feature-engineering code here!
#   - Audit missing values (e.g., 2025-10-01 time-series gaps, OEWS hourly/top-coded NAs)
#   - Filter non-county rows ending in 000/999 and territories (> "56") in QCEW
#   - Filter to ONE o_group level in OEWS (e.g., "detailed" or "major") because OEWS
#     stacks nested summary levels (total/major/minor/broad/detailed) in one table,
#     so summing without filtering o_group double-counts the same workers up to 5x!
#   - Guard against zero/non-positive values and apply employment floors where needed
#   - Engineer derived features for your chosen focus area (e.g., Real_Wage,
#     quits_to_layoffs, workers_per_estab, spread_ratio, pay_skew, Metro Pay Premium)
# --- YOUR CODE HERE (STEP 1b: Clean, Audit & Engineer Features) --------------

# Audit missing values before cleaning
missing_audit <- function(df, dataset_name) {
  tibble(
    dataset = dataset_name,
    variable = names(df),
    missing = colSums(is.na(df)),
    missing_pct = round(
      100 * colSums(is.na(df)) / nrow(df), 2
    )
  )
}

audit_summary <- bind_rows(
  missing_audit(qcew_raw, "QCEW County"),
  missing_audit(ts_raw, "Time Series"),
  missing_audit(oews_nat, "OEWS National"),
  missing_audit(oews_msa, "OEWS Metro")
)

# Inspect October 2025 gaps and BLS footnotes
october_gaps <- ts_raw |>
  filter(as.Date(date) == as.Date("2025-10-01")) |>
  select(metric, date, value, footnotes)

# Clean county-level employment and wage data
qcew_clean <- qcew_raw |>
  mutate(
    state_fips = str_sub(area_fips, 1, 2),
    qtr = as.character(qtr)
  ) |>
  filter(
    str_detect(area_fips, "^[0-9]{5}$"),
    !str_detect(area_fips, "(000|999)$"),
    state_fips <= "56",
    state_fips %in% state_lookup$state_fips,
    annual_avg_emplvl > 0,
    annual_avg_estabs > 0,
    annual_avg_wkly_wage > 0
  ) |>
  left_join(state_lookup, by = "state_fips") |>
  mutate(
    industry_clean = str_replace_all(
      industry_label, "_", " "
    ),
    workers_per_estab =
      annual_avg_emplvl / annual_avg_estabs,
    log_employment = log(annual_avg_emplvl),
    log_workplace_size = log(workers_per_estab)
  )

# Clean occupational wage data
clean_oews <- function(df) {
  df |>
    filter(o_group == "detailed") |>
    mutate(
      soc_group = str_sub(occ_code, 1, 2),
      occupation_clean = str_remove(
        occ_title, ", All Other$"
      ),
      spread_ratio = if_else(
        a_pct10 > 0 & a_pct90 > 0,
        a_pct90 / a_pct10,
        NA_real_
      ),
      pay_gap = if_else(
        a_pct10 > 0 & a_pct90 > 0,
        a_pct90 - a_pct10,
        NA_real_
      ),
      pay_skew = if_else(
        a_median > 0 & a_mean > 0,
        (a_mean - a_median) / a_median,
        NA_real_
      )
    )
}

oews_nat_clean <- clean_oews(oews_nat)

oews_msa_clean <- clean_oews(oews_msa)

# Minimum employment cutoff for metro analysis
oews_msa_analysis <- oews_msa_clean |>
  filter(tot_emp >= 500)

# Employment cutoff for charts and modeling
qcew_analysis <- qcew_clean |>
  filter(annual_avg_emplvl >= 50)

# Compare metro wages with national occupation wages
national_medians <- oews_nat_clean |>
  filter(a_median > 0) |>
  select(
    occ_code,
    national_median = a_median
  )

metro_pay <- oews_msa_analysis |>
  filter(a_median > 0) |>
  inner_join(national_medians, by = "occ_code") |>
  mutate(
    metro_pay_premium =
      100 * (a_median - national_median) /
      national_median
  )


# Clean monthly time-series data
# Preserve missing observations rather than
# inventing values for October 2025

ts_clean <- ts_raw |>
  mutate(
    date = as.Date(date),
    month_label = factor(
      format(date, "%b"),
      levels = month.abb,
      ordered = TRUE
    )
  ) |>
  arrange(metric, date)

# Match observations to the same month last year
ts_previous <- ts_clean |>
  transmute(
    series_id,
    year = year + 1,
    month,
    previous_value = value
  )

ts_clean <- ts_clean |>
  left_join(
    ts_previous,
    by = c("series_id", "year", "month")
  ) |>
  mutate(
    yoy_pct = if_else(
      previous_value > 0,
      100 * (value / previous_value - 1),
      NA_real_
    )
  )


# Record how many observations remain after cleaning
cleaning_summary <- tibble(
  Dataset = c(
    "QCEW County",
    "QCEW Analysis (50+ employees)",
    "OEWS National",
    "OEWS Metro",
    "OEWS Metro (500+ employees)",
    "Time Series"
  ),
  Original_Rows = c(
    nrow(qcew_raw),
    nrow(qcew_raw),
    nrow(oews_nat),
    nrow(oews_msa),
    nrow(oews_msa),
    nrow(ts_raw)
  ),
  Cleaned_Rows = c(
    nrow(qcew_clean),
    nrow(qcew_analysis),
    nrow(oews_nat_clean),
    nrow(oews_msa_clean),
    nrow(oews_msa_analysis),
    nrow(ts_clean)
  )
) |>
  mutate(
    Removed_Rows = Original_Rows - Cleaned_Rows
  )

#occupation choices for chart 6
occupation_choices <- metro_pay |>
  distinct(occ_code, occupation_clean) |>
  arrange(occupation_clean)
# --- END STEP 1b -------------------------------------------------------------

# TODO: Replace with real dropdown choices from your cleaned dataset (e.g., sort(unique(qcew_clean$industry_clean)))
#moved to line 348 because test_data is defined after this line
#filter_choices <- sort(unique(test_data$industry_clean))

# ==============================================================================
# TODO (STEP 2): RUN YOUR STATISTICAL HYPOTHESIS TEST (Task 5A)
# ==============================================================================
# Run your Module 18 statistical hypothesis test here (t.test, aov, chisq.test,
# or cor.test). Note: Linear regression model building (lm()) goes LAST in
# STEP 7 at the bottom of server(), after your EDA charts!
#
# Pattern:
#   my_test <- aov(your_outcome ~ your_group, data = your_clean_df)  # or t.test / chisq.test / cor.test
#   my_test_summary <- broom::tidy(my_test)
# --- YOUR CODE HERE (STEP 2: Statistical Hypothesis Test) --------------------
# Exclude the aggregate industry category

test_data <- qcew_analysis |>
  filter(
    industry_clean != "Total All Industries",
    !is.na(annual_avg_wkly_wage)
  )

employment_concentration <- test_data |>
  group_by(industry_clean) |>
  summarise(
    pct_employment_above_median = 100 * 
      sum(
        annual_avg_emplvl[
          annual_avg_wkly_wage > 
            median(annual_avg_wkly_wage)
        ]
      ) / sum(annual_avg_emplvl),
    .groups = "drop"
  )

# ANOVA: Compare weekly wages across industries
my_test <- aov(
  annual_avg_wkly_wage ~ industry_clean,
  data = test_data
)

# Create statistical test summary
my_test_summary <- broom::tidy(my_test)
filter_choices <- sort(unique(test_data$industry_clean))

#Since the p-value is smaller than 0.05, we reject the null hypothesis under the standard ANOVA assumptions.
# The ANOVA results suggest that average weekly wages differ significantly across industries. 
# At least one of the six industries has a different mean weekly wage.
# Note that the p-value displayed as 0 is due to numerical precision, not an actual zero probability. 
# We should also acknowledge that observations from the same county may not be independent.

#Task3: verifying county-weighted wages against national BLS totals
national_comparison <- qcew_clean |>
  filter(industry_clean != "Total All Industries") |>
  group_by(industry_code, industry_clean) |>
  summarise(
    county_weighted_wage = weighted.mean(
      annual_avg_wkly_wage,
      annual_avg_emplvl
    ),
    .groups = "drop"
  ) |>
  left_join(
    qcew_benchmark |>
      filter(area_fips == "US000") |>
      select(
        industry_code,
        national_wage = annual_avg_wkly_wage
      ),
    by = "industry_code"
  ) |>
  mutate(
    difference_pct = 100 * 
      (county_weighted_wage - national_wage) /
      national_wage
  )
# --- END STEP 2 --------------------------------------------------------------


# ==============================================================================
# 3. USER INTERFACE (UI) - 3-TAB LAYOUT WITH ALL CSS PRE-BUILT
# ==============================================================================
ui <- dashboardPage(
  skin = "blue",
  
  dashboardHeader(title = "BLS Final Project", titleWidth = 260),
  
  dashboardSidebar(
    width = 260,
    div(class = "sidebar-section-label", "Navigation"),
    sidebarMenu(
      id = "tabs",
      menuItem("Overview & Data Audit",  tabName = "overview", icon = icon("info-circle")),
      menuItem("Data Story & Charts",    tabName = "charts",   icon = icon("chart-bar")),
      menuItem("Test, lm() & Predictor", tabName = "model",    icon = icon("calculator"))
    ),
    
    # --- Sidebar Filters for Tab 2 (Charts) ---
    # TODO (STEP 4A): Customize these inputs to match your chosen focus area & charts
    
    conditionalPanel(
      condition = "input.tabs == 'charts'",
      div(
        class = "sidebar-filter-card",
        div(class = "sidebar-card-title",
            icon("sliders-h"), "County-Level Filters"),
        
        p("Industry selection applies to the KPI cards and
             Charts 3 and 5. Region and minimum employment
             filters also apply to Charts 1 and 4.
             Charts 2 and 6 have independent controls.",
          style = "font-size: 11.5px; color: #64748b;"),
        
        selectInput(
          "selected_industry",
          "Select Industry",
          choices = filter_choices,
          selected = "Manufacturing"
        ),
        
        selectInput(
          "selected_region",
          "Select Geographic Region",
          choices = c("All Regions", "Midwest", 
                      "Northeast", "South", "West"),
          selected = "All Regions"
        ),
        
        sliderInput(
          "min_emp",
          "Minimum County-Industry Employment",
          min = 50,
          max = 5000,
          value = 50,
          step = 50
        )
      )
    ),
    
    # --- Sidebar Note for Tab 3 (Model) ---
    conditionalPanel(
      condition = "input.tabs == 'model'",
      div(
        class = "sidebar-filter-card",
        div(class = "sidebar-card-title", icon("chart-line"), " Task 5 Model Summary"),
        p("Explore the statistical hypothesis test, regression model,
              model diagnostics, and interactive wage predictions to
              understand the factors associated with county weekly wages.",
          style = "font-size: 12px; color: #475569; margin-bottom: 0;")
      )
    ),
    
    div(
      class = "sidebar-footer-note",
      "Source: U.S. Bureau of Labor Statistics (BLS)."
    )
  ),
  
  dashboardBody(
    # --------------------------------------------------------------------------
    # PRE-BUILT RESPONSIVE CSS & JS (OPTIONAL TO EDIT)
    # You are welcome to customize or build a different dashboard layout,
    # but it is not required. Fixes: (1) Side-by-side equal-height KPI cards,
    # (2) Smooth scrolling when sidebar opens, (3) Overlay sidebar on narrow
    # screens so plots never clip, and (4) Auto-resize plots on sidebar toggle.
    # --------------------------------------------------------------------------
    tags$head(
      tags$style(HTML("
        /* Modern clean header & light pill-based sidebar navigation */
        .skin-blue .main-header .logo {
          background-color: #1e3a5f;
          font-weight: 700;
          letter-spacing: -0.01em;
          border-right: 1px solid rgba(255, 255, 255, 0.08);
        }
        .skin-blue .main-header .logo:hover { background-color: #172e4d; }
        .skin-blue .main-header .navbar {
          background-color: #1e3a5f;
          box-shadow: 0 1px 4px rgba(15, 23, 42, 0.12);
        }
        .skin-blue .main-header .navbar .sidebar-toggle:hover { background-color: #172e4d; }

        .skin-blue .main-sidebar,
        .skin-blue .left-side {
          background-color: #ffffff !important;
          border-right: 1px solid #e2e8f0;
          color: #334155;
        }
        .sidebar-section-label {
          padding: 16px 18px 6px 18px;
          font-size: 11px;
          font-weight: 700;
          letter-spacing: 0.08em;
          text-transform: uppercase;
          color: #94a3b8;
        }
        .skin-blue .sidebar-menu { padding: 0 10px; }
        .skin-blue .sidebar-menu > li { margin-bottom: 4px; }
        .skin-blue .sidebar-menu > li > a {
          color: #334155;
          font-size: 13.5px;
          font-weight: 500;
          border-left: none !important;
          border-radius: 8px;
          padding: 10px 12px;
          transition: background-color 0.15s ease, color 0.15s ease;
        }
        .skin-blue .sidebar-menu > li > a .fa,
        .skin-blue .sidebar-menu > li > a .fas,
        .skin-blue .sidebar-menu > li > a .far {
          width: 20px;
          color: #64748b;
          margin-right: 6px;
        }
        .skin-blue .sidebar-menu > li:hover > a {
          background-color: #f1f5f9 !important;
          color: #0f172a !important;
        }
        .skin-blue .sidebar-menu > li.active > a {
          background-color: #eff6ff !important;
          color: #1d4ed8 !important;
          font-weight: 600;
          box-shadow: inset 3px 0 0 #2563eb;
        }
        .skin-blue .sidebar-menu > li.active > a .fa,
        .skin-blue .sidebar-menu > li.active > a .fas,
        .skin-blue .sidebar-menu > li.active > a .far {
          color: #2563eb;
        }
        .sidebar-filter-card {
          background-color: #f8fafc;
          border: 1px solid #e2e8f0;
          border-radius: 10px;
          margin: 14px 12px 10px 12px;
          padding: 12px 12px 6px 12px;
          color: #1e293b;
        }
        .sidebar-card-title {
          font-size: 11.5px;
          font-weight: 700;
          text-transform: uppercase;
          letter-spacing: 0.06em;
          color: #475569;
          margin-bottom: 10px;
          padding-bottom: 6px;
          border-bottom: 1px solid #e2e8f0;
        }
        .sidebar-filter-card .shiny-input-container {
          padding: 0 !important;
          margin-bottom: 12px !important;
          width: 100% !important;
        }
        .sidebar-filter-card label,
        .sidebar-filter-card .control-label {
          color: #334155 !important;
          font-size: 12.5px;
          font-weight: 600;
        }
        .sidebar-filter-card .radio label,
        .sidebar-filter-card .checkbox label {
          font-weight: 400;
          color: #334155 !important;
        }
        .sidebar-footer-note {
          margin: 14px 14px 20px 14px;
          padding-top: 12px;
          border-top: 1px solid #e2e8f0;
          font-size: 11.5px;
          line-height: 1.45;
          color: #64748b;
        }

        .kpi-row {
          display: flex;
          flex-wrap: nowrap;
          gap: 14px;
          margin: 0 0 18px 0;
          align-items: stretch;
        }
        .kpi-row > div {
          flex: 1 1 0;
          min-width: 0;
          width: auto !important;
          float: none !important;
          padding: 0 !important;
          display: flex;
        }
        .kpi-row .shiny-html-output > div {
          width: 100% !important;
          float: none !important;
          padding: 0 !important;
        }
        .kpi-row .small-box {
          width: 100%;
          margin-bottom: 0 !important;
          display: flex;
          flex-direction: column;
          justify-content: space-between;
        }
        .kpi-row .small-box .inner { padding: 12px 14px; }
        .kpi-row .small-box h3 {
          font-size: clamp(18px, 2vw, 28px);
          margin: 0 0 6px 0;
          white-space: nowrap;
          overflow: hidden;
          text-overflow: ellipsis;
        }
        .kpi-row .small-box p { font-size: 13px; margin: 0; line-height: 1.3; }
        @media (max-width: 680px) {
          .kpi-row { flex-wrap: wrap; }
          .kpi-row > div { flex: 1 1 46%; }
        }

        html, body {
          height: auto !important;
          min-height: 100%;
          overflow-y: auto !important;
          overflow-x: hidden;
        }
        .wrapper {
          height: auto !important;
          min-height: 100vh;
          overflow: visible !important;
        }
        .main-header { position: fixed; top: 0; left: 0; right: 0; z-index: 1050; }
        .main-sidebar {
          position: fixed !important;
          top: 0; bottom: 0;
          overflow-y: auto !important;
          z-index: 1040;
        }
        .content-wrapper, .right-side {
          padding-top: 50px;
          min-height: 100vh !important;
          height: auto !important;
          overflow-x: auto !important;
          overflow-y: visible !important;
          box-sizing: border-box;
        }
        @media (min-width: 768px) {
          .content-wrapper, .right-side { margin-left: 260px; }
          .sidebar-collapse .content-wrapper,
          .sidebar-collapse .right-side { margin-left: 0 !important; }
        }
        @media (max-width: 767px) {
          body.sidebar-open { overflow-y: auto !important; }
          .sidebar-open .content-wrapper,
          .sidebar-open .right-side {
            -webkit-transform: none !important;
            transform: none !important;
            margin-left: 0 !important;
          }
          .sidebar-open .main-sidebar { box-shadow: 4px 0 18px rgba(0, 0, 0, 0.35); }
          .content-wrapper, .right-side { padding-top: 100px; }
        }
        
        .box-body {
          overflow-x: auto;
          -webkit-overflow-scrolling: touch;
        }
        .shiny-plot-output {
          width: 100% !important;
          max-width: 100% !important;
          overflow-x: auto !important;
          -webkit-overflow-scrolling: touch;
        }
        .shiny-plot-output img {
          min-width: 480px;
          width: 100%;
          height: auto !important;
          display: block;
        }
      ")),
      tags$script(HTML("
        $(document).on('click', '.sidebar-toggle', function() {
          setTimeout(function() { $(window).trigger('resize'); }, 350);
        });
      "))
    ),
    
    tabItems(
      # =======================================================================
      # TAB 1: OVERVIEW & DATA AUDIT (Task 1 & Task 2)
      # TODO (STEP 3): Replace the title, lens, and research questions below
      # =======================================================================
      tabItem(
        tabName = "overview",
        fluidRow(
          box(
            width = 12, status = "primary",
            h3("Where Work Pays: Industry and Geographic Wage Differences in the United States", style = "margin-top: 0; font-weight: 600;"),
            p("Our project examines how wages vary across industries,
               occupations, and geographic regions in the United States.
               We also explore how wage growth compares with inflation
               to understand changes in workers' purchasing power.
               Our analysis uses QCEW county-level employment and wage
               data, OEWS national and metropolitan occupational wage
               data, and monthly BLS time-series data.",
              style = "color: #4a5568;"),
            tags$ol(
              tags$li("How do average weekly wages differ across industries and geographic regions?"),
              tags$li("How do employment-weighted wages compare with typical county wages across industries?"),
              tags$li("How do occupational wages in metropolitan areas compare with national wages?"),
              tags$li("How has wage growth compared with inflation over time?"),
              tags$li("How are industry and workplace size associated with county-level weekly wages?")
            )
          )
        ),
        
        # Side-by-side KPI cards (always use width = NULL inside .kpi-row)
        div(
          class = "kpi-row",
          valueBoxOutput("kpi_overview_1", width = NULL),
          valueBoxOutput("kpi_overview_2", width = NULL),
          valueBoxOutput("kpi_overview_3", width = NULL)
        ),
        
        fluidRow(
          box(
            title = "Data Cleaning & Audit Summary (Task 2)",
            status = "warning", solidHeader = TRUE, width = 6,
            p("We audited missing values across all four analytical datasets
               before cleaning. Missing October 2025 observations resulted
               from the federal lapse in appropriations and were retained
               rather than replaced with zeros. Year-over-year changes were
               calculated using the same calendar month in the previous year.
               Non-county records, territories, and non-positive employment
               and wage values were removed from QCEW data. OEWS data were
               restricted to detailed occupations to avoid double counting.
               Suppressed and top-coded wage observations were retained as
               missing values and excluded from calculations requiring them.
               Minimum employment thresholds of 50 workers for counties and
               500 workers for metropolitan areas were applied to reduce
               small-area noise."),
            tableOutput("audit_table"),
            tags$hr(),
            h4("Missing Value Audit"),
            tableOutput("missing_audit_table"),
            tags$hr(),
            h4("October 2025 Missing Observations"),
            tableOutput("october_gaps_table")
          ),
          box(
            title = "Engineered Features Summary (Task 2)",
            status = "success", solidHeader = TRUE, width = 6,
            p("Derived features: We created several derived features to support our analysis, 
               including workers per establishment, log employment, log 
               workplace size, occupational wage spread ratios, wage gaps, 
               pay skew, metropolitan pay premiums, and year-over-year 
               percentage changes. These features help us compare wages 
               across industries, occupations, geographic locations, and time."),
            tableOutput("features_table")
          )
        )
      ),
      
      # =======================================================================
      # TAB 2: INTERACTIVE DATA STORY & CHARTS (Task 3 + Task 4: 6+ Chart Types)
      # TODO (STEP 4B): Wire your 6+ distinct ggplot2 charts & written insights
      # =======================================================================
      tabItem(
        tabName = "charts",
        # Task 3 Weighted vs. Unweighted KPIs
        div(
          class = "kpi-row",
          valueBoxOutput("kpi_total_emp", width = NULL),
          valueBoxOutput("kpi_weighted_avg", width = NULL),
          valueBoxOutput("kpi_unweighted_med", width = NULL)
        ),
        
        # Chart 1 + Task 3 Summary Table
        fluidRow(
          box(
            title = "Chart 1: Typical County vs Typical Worker",
            status = "primary", solidHeader = TRUE, width = 7,
            plotOutput("chart_1", height = 400),
            p(tags$b("Insight: "), 
              "Under the default nationwide selection, employment-weighted
              wages exceed median county wages in all six industries. Information
              Tech Media has the largest gap (154.1%), followed by Finance
              Insurance (108.6%). Approximately 93.2% of Information Tech Media
              employment and 94.3% of Finance Insurance employment
              are located in counties with average weekly wages above their
              respective industry county medians. This is evidence that employment
              is concentrated in higher-paying counties. Our national weighted wage
              estimates are within 2.5% of official BLS US000 benchmarks
              across all six industries.",
              style = "margin-top: 8px; color: #4a5568;") 
          ),
          box(
            title = "Task 3 Summary Table (Typical County vs. Typical Worker)",
            status = "info", solidHeader = TRUE, width = 5,
            tableOutput("task3_table"),
            tags$hr(),
            h4("Official BLS National Benchmark"),
            tableOutput("benchmark_table"),
            p(
              "National comparisons use cleaned county data
              without the interactive employment or regional filters. 
              Differences may arise because confidential county-level
              records with disclosure code \"N\" are excluded from the
              county dataset but remain represented in the official
              BLS national aggregates. Differences in geographic 
              coverage and rounding may also contribute."
            )
          )
        ),
        
        # Charts 2 & 3
        fluidRow(
          box(
            title = "Chart 2: Wage Growth vs Inflation",
            status = "primary", solidHeader = TRUE, width = 6,
            sliderInput(
              "year_range",
              "Select Year Range",
              min = 2016,
              max = 2025,
              value = c(2016, 2025),
              step = 1,
              sep = ""
            ),
            plotOutput("chart_2", height = 330),
            p(tags$b("Full-Period Insight (2016–2025): "), 
              "Wage growth was generally higher than inflation before 2020.
              But inflation rose rapidly between 2021-2022, peaking at
              around 9% in 2022 and outpacing wage growth. This suggests a 
               decline in workers' purchasing power during this period. 
               From late 2023 to 2025, wage growth generally exceeded inflation again,
              which suggested an improvement in purchasing power.", 
              style = "margin-top: 8px; color: #4a5568;")
          ),
          box(
            title = "Chart 3: County Weekly Wage Distribution",
            status = "primary", solidHeader = TRUE, width = 6,
            plotOutput("chart_3", height = 330),
            p(tags$b("Default Manufacturing Insight: "), 
              "Manufacturing wages show a right-skewed distribution and most
              counties are concentrated around the median. A small number of
              counties have much higher weekly wages, showing there is 
              geographic variation in pay even within the same industry.", 
              style = "margin-top: 8px; color: #4a5568;")
          )
        ),
        
        # Charts 4 & 5
        fluidRow(
          box(
            title = "Chart 4: Average Weekly Wages by Industry",
            status = "primary", solidHeader = TRUE, width = 6,
            plotOutput("chart_4", height = 330),
            p(tags$b("Insight: "), 
              "Under our first nationwide selection, Information
              Tech Media had the highest employment-weighted weekly
              wage ($3,412), followed by Finance Insurance ($2,820).
              Retail Trade had the lowest weekly wage ($799).
              The highest-paying industry earned more than 4x
              the weighted average wage of the lowest-paying industry,
              showing substantial wage differences across industries.",
              style = "margin-top: 8px; color: #4a5568;")
          ),
          box(
            title = "Chart 5: Workplace Size vs Weekly Wages",
            status = "primary", solidHeader = TRUE, width = 6,
            plotOutput("chart_5", height = 330),
            p(tags$b("Default Manufacturing Insight: "), 
              "Manufacturing shows a modest positive association between
              average workplace size and weekly wages. But considerable wage
              variation exists among counties with similar workplace sizes,
              showing that other factors also contribute to wage differences.
              This relationship demonstrates association rather than causation", 
              style = "margin-top: 8px; color: #4a5568;")
          )
        ),
        
        # Chart 6
        fluidRow(
          box(
            title = "Chart 6: Metropolitan vs National Occupational Pay",
            status = "primary", solidHeader = TRUE, width = 12,
            selectInput(
              "selected_occupation",
              "Select Occupation",
              choices = setNames(
                occupation_choices$occ_code,
                occupation_choices$occupation_clean
              ),
              selected = occupation_choices$occ_code[1]
            ),
            plotOutput("chart_6", height = 500),
            p(tags$b("Default Occupation Insight: "), 
              "For accountants and auditors, San Jose has the highest
              metropolitan pay premium, with median annual wages approximately
              49% above the national occupational median. San Francisco and 
              New York follow with premiums of approximately 29%. These
              differences show geographic variation in wages in the same
              occupation. But, these comparisons don't account for differences
              in local cost of living.", 
              style = "margin-top: 8px; color: #4a5568;")
          )
        )
      ),
      
      # =======================================================================
      # TAB 3: HYPOTHESIS TEST, LINEAR MODEL (lm) & LIVE PREDICTOR (Task 5)
      # TODO (STEP 5): Update labels & prediction inputs to match your lm()
      # =======================================================================
      tabItem(
        tabName = "model",
        # Task 5A: Statistical Hypothesis Test
        fluidRow(
          box(
            title = "Task 5A: Statistical Hypothesis Test (One-Way ANOVA)",
            status = "warning", solidHeader = TRUE, width = 12,
            p("Null Hypothesis (H0): Mean weekly wages are equal across all six industries. 
              Alternative Hypothesis (H1): At least one industry has a different mean weekly wage.
              Since the p-value is smaller than alpha = 0.05, we reject H0. 
              So, weekly wages differ significantly across industries (noting that observations from the same county may not be independent)."),
            tableOutput("hypothesis_test_table")
          )
        ),
        
        # Task 5B: Model Rationale & Goodness-of-Fit KPIs
        fluidRow(
          box(
            width = 12, status = "primary",
            h3("Task 5B: Linear Regression Model (lm) & Live Predictor", style = "margin-top: 0; font-weight: 600;"),
            p("We use Ordinary Least Squares (OLS) because average
               county weekly wage is a continuous numeric outcome.
               Establishment count, average workplace size, and industry
               sector are included to examine how business characteristics
               and industry differences are associated with wages.",
              style = "color: #4a5568;"),
                
                h4("Fitted Regression Equation"),
              
              p("Predicted Weekly Wage = 1448.34
   + 0.02(Establishments)
   + 4.64(Workers per Establishment)
   - 496.60(Healthcare Social Assistance)
   + 9.81(Information Tech Media)
   - 353.10(Manufacturing)
   + 13.33(Professional Scientific Tech Services)
   - 858.32(Retail Trade)"),
              
              p("Finance Insurance is the reference industry.
   Each industry indicator equals 1 when that industry
   is selected and 0 otherwise. Coefficients are rounded
   for presentation."),
              
            p("The adjusted R-squared of 38.1% indicates that the model
   accounts for approximately 38% of the variation in county
   weekly wages after adjusting for model complexity.",
              style = "color: #4a5568;")
          )
        ),
        
        div(
          class = "kpi-row",
          valueBoxOutput("kpi_r2", width = NULL),
          valueBoxOutput("kpi_n", width = NULL),
          valueBoxOutput("kpi_fstat", width = NULL)
        ),
        
        # Live Prediction Inputs + Benchmark Plot
        fluidRow(
          box(
            title = "Enter Values for Live Prediction (predict())",
            status = "primary", solidHeader = TRUE, width = 4,
            # TODO: Replace these controls with the exact predictors in your lm()
            selectInput("pred_industry", "Category / Sector", choices = filter_choices, selected = "Manufacturing"),
            numericInput("pred_estabs", "Number of Establishments", value = 200, min = 1, max = 50000),
            sliderInput("pred_wpe", "Workers per Establishment", min = 2, max = 250, value = 25)
          ),
          box(
            title = "Live Prediction & Benchmark Comparison",
            status = "primary", solidHeader = TRUE, width = 8,
            plotOutput("pred_plot", height = 290),
            tableOutput("pred_table"),
            
            p("The 95% confidence interval estimates the mean weekly
               wage for counties with the selected industry and workplace
               characteristics. It does not represent the expected range
               of wages for an individual county. Predictions outside
               the observed data range should be interpreted cautiously.",
              style = "margin-top: 8px; color: #4a5568;")
          )
        ),
        
        # Coefficient Table + Trend & Residual Diagnostics
        fluidRow(
          box(
            title = "OLS Coefficient Table (broom::tidy)",
            status = "info", solidHeader = TRUE, width = 12,
            tableOutput("lm_coef_table")
          )
        ),
        
        fluidRow(
          box(
            title = "Linear Trend Plot (geom_smooth(method = 'lm'))",
            status = "primary", solidHeader = TRUE, width = 6,
            plotOutput("lm_trend_plot", height = 400),
            p(tags$b("Insight: "),
              "The fitted trend line shows a slight positive association
              between average workplace size and county weekly wages.
              However, the observations are widely dispersed, particularly
              among counties with smaller workplaces, and several counties
              have unusually high wages. This suggests that workplace size
              alone is not a strong predictor of weekly wages. Industry
              and other economic factors may also explain wage differences.",
              style = "margin-top: 8px; color: #4a5568;")
          ),
          box(
            title = "Residual Diagnostic Plot (Residuals vs. Fitted)",
            status = "primary", solidHeader = TRUE, width = 6,
            plotOutput("lm_resid_plot", height = 400),
            p(tags$b("Diagnostics & Limitations: "),
              "The spread of the residuals changes across fitted
              wage values, suggesting heteroscedasticity. Several
              large positive and negative residuals indicate that
              the model underpredicts or overpredicts wages for
              some counties. The model may omit important factors
              such as geographic location, education levels,
              occupational composition, and local cost of living.
              Unequal residual variance and potential dependence
              between observations from the same county may affect
              the reliability of standard errors, p-values, and
              confidence intervals. Therefore, predictions should
              be interpreted cautiously.",
              style = "margin-top: 8px; color: #4a5568;")
          )
        )
      )
    )
  )
)
  
# ==============================================================================
# TODO (STEP 6): FILL IN YOUR SERVER LOGIC (REACTIVES, CHARTS, TABLES, PREDICT)
# ==============================================================================
server <- function(input, output, session) {
  
  # --- TAB 1 OUTPUTS (Overview & Data Audit) ---------------------------------
  output$kpi_overview_1 <- renderValueBox({
    # TODO: Replace with a real dataset count (e.g., comma(nrow(qcew_clean)))
    valueBox(nrow(qcew_clean), "Cleaned QCEW Records", color = "light-blue", width = NULL)
  })
  output$kpi_overview_2 <- renderValueBox({
    # TODO: Replace with a second dataset count (e.g., comma(nrow(ts_wide)))
    valueBox(nrow(oews_msa_analysis), "Metro Records (500+ Employees)", color = "teal", width = NULL)
  })
  output$kpi_overview_3 <- renderValueBox({
    # TODO: Replace with a third high-level KPI (e.g., number of industries, metros, or years)
    valueBox(paste0(min(ts_clean$year), "-", max(ts_clean$year)), "Time Series Span", color = "purple", width = NULL)
  })
  
  output$audit_table <- renderTable({
    # TODO (Task 2): Build a summary tibble of your real audit counts (raw vs. dropped vs. clean)
    cleaning_summary
  }, striped = TRUE, width = "100%")
  
  output$missing_audit_table <- renderTable({
    audit_summary |>
      filter(
        variable %in% c(
          "annual_avg_wkly_wage",
          "annual_avg_emplvl",
          "annual_avg_estabs",
          "tot_emp",
          "h_mean",
          "h_median",
          "a_mean",
          "a_median",
          "a_pct10",
          "a_pct90",
          "value"
        )
      ) |>
      transmute(
        Dataset = dataset,
        Variable = variable,
        Missing = missing,
        'Missing (%)' = missing_pct
      )
  }, striped = TRUE, width = "100%" )
  
  output$october_gaps_table <- renderTable({
    october_gaps |>
      filter(is.na(value)) |>
      transmute(
        Metric = metric,
        Date = as.character(date),
        Status = "Missing"
      )
  }, striped = TRUE, width = "100%")
  
  output$features_table <- renderTable({
    # TODO (Task 2): List the derived features you engineered and what each measures
    tibble(
      Feature = c(
        "workers_per_estab",
        "log_employment & log_workplace_size",
        "spread_ratio & pay_gap",
        "pay_skew",
        "metro_pay_premium",
        "yoy_pct"
      ),
      Meaning = c(
        "Average workplace size (annual_avg_emplvl / annual_avg_estabs) in a county and industry",
        "Natural log of county employment and workplace size to reduce right-skewedness",
        "90th-to-10th percentile pay ratio and dollar gap within an occupation",
        "How far high-end earners pull average annual pay above the median wage",
        "Percentage pay premium or discount in a metro area relative to the U.S. occupational median",
        "Year-over-year percentage change compared to the same calendar month in the previous year"
      )
    )
  }, striped = TRUE, width = "100%")
  
  # --- TAB 2 OUTPUTS (Interactive Explorer, Task 3 & 6+ Charts) --------------
  filtered_data <- reactive({
    df <- test_data |>
      filter(
        annual_avg_emplvl >= input$min_emp
      )
    
    if(input$selected_region != "All Regions") {
      df <- df |>
        filter(region == input$selected_region)
    }
    df
  })
  
  selected_data <- reactive({
    filtered_data() |>
      filter(
        industry_clean == input$selected_industry
      )
  })
  
  weighted_summary <- reactive({
    filtered_data() |>
      group_by(industry_clean) |>
      summarise(
        county_median = median(annual_avg_wkly_wage),
        weighted_wage = weighted.mean(
          annual_avg_wkly_wage,
          annual_avg_emplvl
        ),
        .groups = "drop"
      ) |>
      mutate(
        gap_pct = 100 * (weighted_wage - county_median) /
          county_median
      ) |>
      arrange(desc(gap_pct))
  })
  
  output$kpi_total_emp <- renderValueBox({
    total_emp <- sum(
      selected_data()$annual_avg_emplvl,
      na.rm = TRUE
    )
    
    valueBox(
      comma(total_emp),
      "Total Employment in Selected Industry",
      color = "light-blue",
      width = NULL
    )
  })
  
  output$kpi_weighted_avg <- renderValueBox({
    df <- selected_data()
    
    weighted_wage <- weighted.mean(
      df$annual_avg_wkly_wage,
      df$annual_avg_emplvl,
      na.rm = TRUE
    )
    
    valueBox(
      if (nrow(df) == 0) "N/A" else dollar(weighted_wage),
      "Employment-Weighted Weekly Wage",
      color = "teal", 
      width = NULL
    )
  })
  
  output$kpi_unweighted_med <- renderValueBox({
    # TODO (Task 3): Compute your unweighted geographic median here
    df <- selected_data()
    median_wage <- median(
      df$annual_avg_wkly_wage,
      na.rm = TRUE
    )
    valueBox(
      if(nrow(df) == 0) "N/A" else dollar(median_wage),
      "Median County Weekly Wage",
      color = "purple", 
      width = NULL
    )
  })
  
  output$task3_table <- renderTable({
    weighted_summary() |>
      transmute(
        Industry = industry_clean,
        'County Median' = dollar(county_median),
        'Weighted Wage' = dollar(weighted_wage),
        'Gap (%)' = round(gap_pct, 1)
      )
  }, striped = TRUE, width = "100%")
  
  output$benchmark_table <- renderTable({
    national_comparison |>
      transmute(
        Industry = industry_clean,
        'County Weighted' = dollar(county_weighted_wage),
        'BLS National' = dollar(national_wage),
        'Difference (%)' = round(difference_pct, 2)
      )
  }, striped = TRUE, width = "100%")
  
  # TODO: Replace each placeholder_plot(...) below with your real ggplot2 charts!
  output$chart_1 <- renderPlot({ 
    df <- filtered_data()
    
    validate(
      need(nrow(df) > 0, "No data matches the selected filters.")
    )
    ggplot(
      df,
      aes(
        x = industry_clean,
        y = annual_avg_wkly_wage
      )
    ) + 
      geom_boxplot(
        fill = "#93C5FD",
        alpha = 0.7,
        outlier.alpha = 0.2
      ) +
      geom_point(
        data = weighted_summary(),
        aes(
          y = weighted_wage,
          color = "Employment-weighted mean"
        ),
        size = 3
      ) +
      scale_color_manual(
        values = c("Employment-weighted mean" = "#DC2626"),
        name = NULL
      ) +
      scale_y_continuous(labels = dollar) +
      coord_flip() +
      labs(
        title = "County Weekly Wages by Industry",
        subtitle = "County wage distributions vs. weighted means",
        x = "Industry",
        y = "Average weekly wage ($)",
        caption = "Source: U.S. Bureau of Labor Statistics"
      ) +
      theme_bls()
  }, res = 96)
  
  output$chart_2 <- renderPlot({ 
    df <- ts_clean |>
      filter(
        metric %in% c(
          "CPI_All_Items",
          "Avg_Hourly_Earnings_Private"
        ),
        year >= input$year_range[1],
        year <= input$year_range[2]
      ) |>
      mutate(
        indicator = recode(
          metric,
          "CPI_All_Items" = "Inflation",
          "Avg_Hourly_Earnings_Private" = "Wage Growth"
        )
      ) |>
      arrange(indicator, date)
    ggplot(df, aes(x = date, y = yoy_pct, color = indicator)) +
      geom_line(linewidth = 1) +
      geom_hline(
        yintercept = 0,
        linetype = "dashed",
        color = "gray"
      ) +
      scale_color_manual(
        values = c(
          "Inflation" = "#DC2626",
          "Wage Growth" = "#2563EB"
        ),
        name = NULL
      ) +
      scale_y_continuous(
        labels = label_number(suffix = "%")
      ) +
      labs(
        title = "Wage Growth vs Inflation",
        subtitle = "Year-over-year percentage changes",
        x = "Year",
        y = "Annual Change (%)",
        caption = "Source: U.S. Bureau of Labor Statistics"
      ) +
      theme_bls()
  }, res = 96)
  output$chart_3 <- renderPlot({
    df <- selected_data()
    validate(
      need(nrow(df) > 0, "No data matches the selected filters.")
    )
    ggplot(df, aes(x = annual_avg_wkly_wage)) +
      geom_histogram(
        bins = 30,
        fill = "#60A5FA",
        color = "white"
      ) +
      geom_vline(
        aes(
          xintercept = median(annual_avg_wkly_wage),
          color = "County median"
        ),
        linewidth = 1,
        linetype = "dashed"
      ) +
      scale_color_manual(
        values = c("County median" = "#DC2626"),
        name = NULL
      ) +
      scale_x_continuous(labels = dollar) +
      labs(
        title = "Distribution of County Weekly Wages",
        subtitle = input$selected_industry,
        x = "Average weekly wage ($)",
        y = "Number of counties",
        caption = "Source: U.S. Bureau of Labor Statistics"
      ) +
      theme_bls()
  }, res = 96)
  output$chart_4 <- renderPlot({ 
    df <- weighted_summary()
    validate(
      need(nrow(df) > 0, "No data matches the selected filters.")
    )
    
    ggplot(
      df,
      aes(
        x = reorder(industry_clean, weighted_wage),
        y = weighted_wage
      )
    ) +
      geom_col(fill = "#3B82F6", width = 0.7) +
      geom_text(
        aes(label = dollar(weighted_wage, accuracy = 1)),
        hjust = -0.1,
        size = 3.5
      ) +
      coord_flip() + 
      scale_y_continuous(
        labels = dollar,
        expand = expansion(mult = c(0, 0.25))
      ) +
      labs(
        title = "Weekly Wages by Industry",
        subtitle = "Employment-weighted averages",
        x = "Industry",
        y = "Average weekly wage ($)",
        caption = "Source: U.S. Bureau of Labor Statistics"
      ) + 
      theme_bls()
  }, res = 96)
  output$chart_5 <- renderPlot({ 
    df <- selected_data()
    validate(
      need(nrow(df) > 0, "No data matches the selected filters.")
    )
    ggplot(
      df, aes(x = workers_per_estab, y = annual_avg_wkly_wage)
    ) +
      geom_point(
        color = "#2563EB",
        alpha = 0.35,
        size = 1.8
      ) +
      geom_smooth(
        method = "lm",
        formula = y ~ x,
        color = "#DC2626",
        se = TRUE
      ) +
      scale_x_log10(labels = comma) +
      scale_y_continuous(labels = dollar) +
      labs(
        title = "Workplace Size and Weekly Wages",
        subtitle = input$selected_industry,
        x = "Workers per establishment (log scale)",
        y = "Average weekly wage ($)",
        caption = "Source: U.S. Bureau of Labor Statistics"
      ) +
      theme_bls()
  }, res = 96)
  output$chart_6 <- renderPlot({ 
    df <- metro_pay |>
      filter(
        occ_code == input$selected_occupation
      ) |>
      slice_max(
        order_by = metro_pay_premium,
        n = 15,
        with_ties = FALSE
      )
    validate(
      need(nrow(df) > 0, "No data for this occupation.")
    )
    
    ggplot(
      df,
      aes(
        x = reorder(area_title, metro_pay_premium),
        y = metro_pay_premium
      )
    ) +
      geom_segment(
        aes(
          xend = area_title,
          y = 0,
          yend = metro_pay_premium
        ),
        color = "#94A3B8",
        linewidth = 1
      ) +
      geom_point(
        color = "#2563EB",
        size = 3.5
      ) +
      geom_hline(
        yintercept = 0,
        linetype = "dashed",
        color = "gray"
      ) +
      coord_flip() +
      scale_y_continuous(
        labels = label_number(suffix = "%")
      ) +
      labs(
        title = "Metropolitan Occupational Pay Premiums",
        subtitle = paste(
          "Top 15 metro areas:",
          first(df$occupation_clean)
        ),
        x = "Metropolitan area",
        y = "Pay premium relative to national median (%)",
        caption = "Source: U.S. Bureau of Labor Statistics"
      ) +
      theme_bls()
    
  }, res = 96)
  
  # --- TAB 3A OUTPUT: STATISTICAL HYPOTHESIS TEST (Task 5A) ------------------
  output$hypothesis_test_table <- renderTable({
    # TODO: Replace with your real t.test(), aov(), chisq.test(), or cor.test() results
    tibble(
      Test = paste0("One-Way ANOVA (annual_avg_wkly_wage ~ industry_clean, n = ", nrow(test_data), ")"),
      `H0 vs. H1` = "H0: Mean weekly wages are equal across all six industries. H1: At least one industry has a different mean weekly wage.",
      `Statistic & p-value` = paste0(
        "F = ",
        round(my_test_summary$statistic[1], 2),
        ", p ",
        format.pval(my_test_summary$p.value[1], eps = 2e-16)
      ),
      `Plain-English Conclusion` = "At alpha = 0.05, we reject H0 under standard ANOVA assumptions. Average weekly wages differ significantly
      across the six industries, though observations from the same county may not be independent."
    )
  }, striped = TRUE, width = "100%")
  
  # ============================================================================
  # TODO (STEP 7 - LAST, AFTER EDA): MODEL BUILDING (lm()), DIAGNOSTICS & PREDICT
  # ============================================================================
  # Fit your linear regression model (lm()) right here OUTSIDE any reactive(),
  # so it runs once per session (after your EDA and hypothesis test) rather than
  # refitting on every slider change. Only put predict() inside a reactive().
  #
  # Pattern:
  #   my_lm        <- lm(your_y ~ your_x1 + your_x2, data = your_clean_df)
  #   my_lm_glance <- broom::glance(my_lm)
  #   my_lm_tidy   <- broom::tidy(my_lm)
  #   my_lm_aug    <- broom::augment(my_lm, data = your_clean_df)
  # --- YOUR CODE HERE (STEP 7: Fit lm() Model) --------------------------------
  my_lm <- lm(
    annual_avg_wkly_wage ~ annual_avg_estabs + workers_per_estab + industry_clean,
    data = test_data
  )
  my_lm_glance <- broom::glance(my_lm)
  my_lm_tidy   <- broom::tidy(my_lm)
  my_lm_aug    <- broom::augment(my_lm, data = test_data)
  
  
  # --- END STEP 7 -------------------------------------------------------------
  
  output$kpi_r2    <- renderValueBox({ 
    valueBox(
      percent(my_lm_glance$r.squared, accuracy = 0.1),
      paste0(
        "R² | Adjusted R²: ",
        percent(
          my_lm_glance$adj.r.squared,
          accuracy = 0.1
        )
      ),
      color = "light-blue",
      width = NULL
    )
  })
  output$kpi_n     <- renderValueBox({ valueBox(nobs(my_lm), "Model Sample Size (N)", color = "teal", width = NULL) })
  output$kpi_fstat <- renderValueBox({
    valueBox(
      paste0("F = ", round(my_lm_glance$statistic, 2)),
      paste0("Model p-value: ",
             format.pval(my_lm_glance$p.value, eps = 2e-16)),
      color = "green",
      width = NULL
    )
  })  
  output$lm_coef_table <- renderTable({
    my_lm_tidy |>
      mutate(
        `Plain-English Meaning` = case_when(
          term == "(Intercept)" ~
            "Baseline predicted weekly wage for Finance Insurance when numeric predictors equal zero.",
          
          term == "annual_avg_estabs" ~
            "Each additional establishment is associated with approximately $0.02 higher weekly wages, holding other variables constant.",
          
          term == "workers_per_estab" ~
            "Each additional worker per establishment is associated with $4.64 higher weekly wages, holding other variables constant.",
          
          term == "industry_cleanHealthcare Social Assistance" ~
            "Predicted weekly wages are $496.60 lower than Finance Insurance, holding other variables constant.",
          
          term == "industry_cleanInformation Tech Media" ~
            "Predicted weekly wages are $9.81 higher than Finance Insurance, but the difference is not statistically significant at alpha = 0.05.",
          
          term == "industry_cleanManufacturing" ~
            "Predicted weekly wages are $353.10 lower than Finance Insurance, holding other variables constant.",
          
          term == "industry_cleanProfessional Scientific Tech Services" ~
            "Predicted weekly wages are $13.33 higher than Finance Insurance, but the difference is not statistically significant at alpha = 0.05.",
          
          term == "industry_cleanRetail Trade" ~
            "Predicted weekly wages are $858.32 lower than Finance Insurance, holding other variables constant.",
          
          TRUE ~ ""
        ),
        estimate = round(estimate, 4),
        std.error = round(std.error, 4),
        statistic = round(statistic, 2),
        p.value = format.pval(p.value, digits = 3, eps = 2e-16)
      )
  }, striped = TRUE, width = "100%", digits = 4)
  
  output$pred_table <- renderTable({
    newdata <- tibble(
      annual_avg_estabs = input$pred_estabs,
      workers_per_estab = input$pred_wpe,
      industry_clean    = input$pred_industry
    )
    ci <- predict(my_lm, newdata = newdata, interval = "confidence")
    ind_avg <- mean(
      test_data$annual_avg_wkly_wage[test_data$industry_clean == input$pred_industry],
      na.rm = TRUE
    )
    
    tibble(
      Metric = c("Predicted Wage", "95% Confidence Interval", "Benchmark Comparison"),
      Value  = c(
        dollar(ci[1]),
        paste0(dollar(ci[2]), " to ", dollar(ci[3])),
        paste0("Unweighted County Industry Mean: ", dollar(ind_avg))
      )
    )
  }, striped = TRUE, width = "100%")
  
  output$pred_plot <- renderPlot({
    newdata <- tibble(
      annual_avg_estabs = input$pred_estabs,
      workers_per_estab = input$pred_wpe,
      industry_clean    = input$pred_industry
    )
    ci <- predict(my_lm, newdata = newdata, interval = "confidence")
    df <- test_data |>
      filter(industry_clean == input$pred_industry)
    
    ggplot(df, aes(x = annual_avg_wkly_wage)) +
      geom_histogram() +
      geom_vline(xintercept = ci[1], linetype = "dashed") +
      scale_x_continuous(labels = dollar) +
      labs(
        title = paste("Predicted Wage vs.", input$pred_industry, "Distribution"),
        subtitle = "Dashed line represents the predicted weekly wage",
        x = "Average weekly wage ($)",
        y = "Number of counties",
        caption = "Source: U.S. Bureau of Labor Statistics"
      ) +
      theme_bls()
  }, res = 96)
  
  output$lm_trend_plot <- renderPlot({
      ggplot(test_data, aes(x = workers_per_estab, y = annual_avg_wkly_wage)) +
        geom_point(alpha = 0.25, size = 1.5) +
        geom_smooth(method = "lm") +
        scale_y_continuous(labels = dollar) +
        labs(
          title = "Workplace Size vs. County Weekly Wage",
          subtitle = "Unadjusted relationship across all six industries",
          x = "Workers per establishment",
          y = "Average weekly wage ($)",
          caption = "Source: U.S. Bureau of Labor Statistics"
        ) +
        theme_bls()
    }, res = 96)
  
    output$lm_resid_plot <- renderPlot({
      ggplot(my_lm_aug, aes(x = .fitted, y = .resid)) +
        geom_point(alpha = 0.25, size = 1.5) +
        geom_hline(yintercept = 0, linetype = "dashed") +
        scale_x_continuous(labels = dollar) +
        scale_y_continuous(labels = dollar) +
        labs(
          title = "Residuals vs. Fitted Values",
          subtitle = "Assessing linear regression model assumptions",
          x = "Fitted weekly wage ($)",
          y = "Residual ($)",
          caption = "Source: U.S. Bureau of Labor Statistics"
        ) +
        theme_bls()
    }, res = 96)
}

# ==============================================================================
# 4. LAUNCH THE APP
# ==============================================================================
shinyApp(ui, server)
