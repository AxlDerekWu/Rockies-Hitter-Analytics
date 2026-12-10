# Rockies-Hitter-Analytics
Understanding the Colorado Rockies' home–road performance gap and developing data-driven offensive player acquisition strategies.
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
| Cross-team dashboard comparison | 1993–2026 | (except Arizona Diamondbacks 1998-2026)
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

## Presentation

- Presentation Slides: Coming soon
- Recorded Presentation: Coming soon

## Author

**Ke-Shao (Derek) Wu**

Southern Methodist University

Graduate Student | Data Science and Applied Statistics

Research Interests: Baseball Analytics, Statistical Modeling, Machine Learning, and Baseball Operations.
