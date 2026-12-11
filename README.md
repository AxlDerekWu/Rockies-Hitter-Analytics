# Beyond Coors Field

### Understanding the Rockies' Home–Road Performance Gap and Identifying Offensive Strategies

**Author:** Ke-Shao (Derek) Wu  
**Institution:** Southern Methodist University  
**Course:** STAT 6341 — Final Project  
**Date:** December 2026

## Interactive Shiny Application

[Launch Rockies Hitter Analytics](https://milk1111ee.shinyapps.io/Rockies_Hitter_Analytics/)

## Project Overview

The Colorado Rockies have historically experienced a substantial difference between their offensive performance at Coors Field and on the road.

This project investigates the factors associated with this home–road performance gap, identifies offensive characteristics associated with strong road performance, and develops a data-driven framework for player evaluation and potential acquisitions.

The central research question is:

**Do the Colorado Rockies need a fundamentally different type of hitter to succeed on the road?**

## Research Objectives

- Investigate the Rockies' historical home–road performance gap.
- Identify offensive characteristics associated with road performance.
- Compare offensive profiles across six MLB teams.
- Evaluate historical roster composition.
- Develop a data-driven player screening framework for potential free agent acquisitions.

## Data Sources

- [Baseball Reference](https://www.baseball-reference.com/)
- [FanGraphs](https://www.fangraphs.com/leaders/major-league)
- [FanGraphs RosterResource Free Agent Tracker](https://www.fangraphs.com/roster-resource/free-agent-tracker)

### Data Coverage

| Analysis | Period |
|---|---|
| Rockies historical analysis | 1993–2026 |
| Cross-team dashboard comparison | 1998–2026 | 
| Advanced batting metrics | 2002–2026 |
| Free agent player screening | 2023–2026 |

### Teams Analyzed

- Colorado Rockies (COL)
- Los Angeles Dodgers (LAD)
- San Diego Padres (SDP)
- San Francisco Giants (SFG)
- Arizona Diamondbacks (ARI)
- Texas Rangers (TEX)

## Methodology

### Response Variables

**OPS Gap**

OPS Gap = Away OPS − Home OPS

**Road Quality**

Road Quality = Away OPS − MLB Average Away OPS

### Statistical and Machine Learning Models

- Linear Regression (Baseline)
- Penalized Regression
- Random Forest
- XGBoost
- TabPFN (Tabular Foundation Model)

Two predictor specifications were evaluated: basic batting statistics and feature-engineered batting metrics.

Models were evaluated using expanding-window time-series cross-validation, with RMSE and R-squared as performance metrics.

### Selected Models

| Outcome | Selected Model | RMSE | R-squared |
|---|---|---:|---:|
| OPS Gap | XGBoost — Basic | 0.1578 | 0.145 |
| Road Quality | Penalized Regression — Feature | 0.0830 | 0.608 |

## Key Findings

- Home runs and triples were the two most influential predictors in the selected Rockies OPS Gap model.
- A smaller home–road performance gap does not necessarily indicate better road performance.
- Batting average, slugging percentage, and walk rate were consistently important predictors of Road Quality across all six teams.
- The analysis did not identify a distinct set of road-hitting characteristics specific to the Rockies.
- Recent Rockies roster composition suggests potential opportunities for improvement in offensive production and plate discipline.

## Interactive Dashboard

The Shiny application contains six sections:

| Section | Description |
|---|---|
| Home | Project overview and research objectives |
| Team Analysis | Historical offensive performance and cross-team comparisons |
| Roster Composition | Offensive player profiles based on walk and home run rates |
| Player Evaluation | Actual and model-estimated Rockies hitter performance |
| Player Screening | Benchmark-based evaluation of potential free agent acquisitions |
| Research Explorer | Model comparisons, predictor importance, and advanced metrics analysis |

## Baseball Operations Implications

The findings suggest that the Rockies may not need a fundamentally different type of hitter compared with other MLB teams.

Instead, the organization may benefit from a more consistent and data-driven approach to acquiring and developing hitters who combine offensive production, power, and plate discipline.

## Limitations and Future Work

- Statistical associations do not imply causation.
- The study does not directly examine organizational drafting, signing, or player development decisions.
- The player screening framework is exploratory rather than a validated forecasting model.
- Future research could incorporate environmental and pitch-level data.
- Player evaluation could be extended to high school and college baseball, with further research into performance translation across competition levels.

## Technologies

- R
- Python
- Quarto
- Tidyverse
- Tidymodels
- XGBoost
- GLMnet
- TabPFN
- Shiny
- Bslib
- Plotly
- Reactable

## Installation and Reproducibility

### Requirements

- R (developed and tested using R 4.3.3)
- Quarto
- Python (optional, for regenerating TabPFN predictions)

Install the required R packages:

```r
install.packages(c(
  "tidyverse", "tidymodels", "rvest",
  "ranger", "glmnet", "xgboost",
  "tidytext", "scales", "shiny",
  "bslib", "reactable", "plotly"
))
```

### Run the Shiny Application

Clone or download this repository, set the working directory to the repository root, and run:

```r
shiny::runApp("Rockies_App")
```

The application uses precomputed datasets and fitted models. Model retraining is not required to launch the application.

### Reproduce the Research Analysis

Open `1993-2026 Rockies/Final_Project.qmd` in RStudio.

The Quarto document contains the data preparation, feature engineering, model training, model evaluation, and comparative analyses.

Execute the analysis from the directory containing the Quarto document. Full model training and hyperparameter tuning may require substantial computational time.

Precomputed TabPFN predictions are included in the `TabPFN` directory. Python is required only if these predictions need to be regenerated.

### Reproducibility Verification

The following checks were completed using a fresh GitHub clone and clean R sessions:

- Successful local launch of the Shiny application.
- Successful reconstruction of the Rockies dataset (478 observations and 39 columns) from annual CSV files.
- Successful reconstruction of the MLB benchmark dataset (34 observations and 3 columns).
- Agreement between reconstructed and original processed datasets using `all.equal()`.
- Verification of feature engineering specifications against the original saved R modeling workflows.

Full model retraining and regeneration of TabPFN predictions were not independently verified during the final reproducibility check.

## Presentation

- [Presentation Slides](Final%20Slides.pptx)
- [Recorded Presentation (YouTube)](https://youtu.be/_ZqYLGFf8SQ) — 9:37

## Author

**Ke-Shao (Derek) Wu**

Southern Methodist University

Graduate Student | Data Science and Applied Statistics

Research Interests: Baseball Analytics, Statistical Modeling, Machine Learning, and Baseball Operations.
