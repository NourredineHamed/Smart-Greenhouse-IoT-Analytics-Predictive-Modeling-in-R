# Smart Greenhouse IoT Analytics & Predictive Modeling

![R](https://img.shields.io/badge/R-4.6.1-276DC3?logo=r&logoColor=white)
![Machine Learning](https://img.shields.io/badge/ML-Random%20Forest-green)
![Factor Analysis](https://img.shields.io/badge/Analysis-PCA%20%7C%20CA%20%7C%20HCPC-blue)
![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)

An end-to-end **R data science and predictive modeling pipeline** for a connected agricultural greenhouse (`iot_serre_agricole.csv`). This personal project covers data quality auditing, univariate/multivariate exploratory analysis, factor analysis (PCA & Correspondence Analysis), unsupervised clustering (K-Means, Ward.D2 Hierarchical Clustering, HCPC), supervised Random Forest modeling, and automated HTML/PDF reporting.

---

## Table of Contents
1. [Problem & Motivation](#problem--motivation)
2. [Main Features](#main-features)
3. [Visualizations](#visualizations)
4. [Technologies & Tools Used](#technologies--tools-used)
5. [Architecture Overview](#architecture-overview)
6. [Project Structure](#project-structure)
7. [Installation & Configuration](#installation--configuration)
8. [Environment Variables](#environment-variables)
9. [How to Run](#how-to-run)
10. [Model Results](#model-results)
11. [Future Improvements](#future-improvements)
12. [Author](#author)

---

## Problem & Motivation
Connected greenhouses generate heterogeneous sensor streams (temperature, air/soil humidity, luminosity in lux, $CO_2$ in ppm, soil pH, energy consumption in kWh) alongside actuator states and fault diagnostics. Without automated statistical auditing and predictive modeling, operators cannot easily distinguish normal microclimatic fluctuations from critical anomalies such as overheating (`Surchauffe_Serre`), water stress (`Stress_Hydrique`), or sensor drift (`Defaut_Capteur`).

---

## Main Features
- **Data Quality Audit & Cleaning:** Automated inspection of 180 raw records across 15 variables, identifying 8 missing values (`temp_air` and `humidite_sol`) and filtering to 172 complete observations to preserve empirical variance.
- **Univariate & Correlation Analysis:** Summary statistics, Pearson correlation matrix (`corrplot`), and multi-panel scatter/density plots (`psych::pairs.panels`).
- **Multi-Dimensional `ggplot2` Visualizations:** 5 targeted plots covering distributions, class imbalance, temperature vs. stress, soil humidity boxplots by fault state, and normalized stacked bars by greenhouse zone.
- **Factor Analysis:**
  - **PCA (`FactoMineR::PCA`):** 66.86% cumulative variance across 4 axes; separates thermal/energy stress (Dim 1) from photosynthesis/sensor anomalies (Dim 2).
  - **Correspondence Analysis (`FactoMineR::CA`):** Cross-tabulates `zone_serre` and `etat_panne` (98.35% inertia across 2 axes).
- **Unsupervised Clustering:** Z-score standardization (`scale()`) followed by K-Means ($k = 4$ via Elbow WSS), Ward.D2 Hierarchical Clustering, and HCPC.
- **Supervised Modeling (`randomForest`):**
  - **Classification (`etat_panne`):** 75/25 train-test split (`set.seed(2026)`), confusion matrix, and per-class recall analysis.
  - **Regression (`score_stress`):** Continuous plant stress prediction evaluated with RMSE, MAE, and $R^2$.

---

## Visualizations

| Correlation Matrix | PCA Correlation Circle | Random Forest Confusion Matrix |
| :---: | :---: | :---: |
| ![Correlation Matrix](plots/01_correlations_corrplot.png) | ![PCA Circle](plots/09_pca_correlation_circle.png) | ![Confusion Matrix](plots/16_randomforest_confusion_matrix.png) |

All 17 generated figures are stored in the [`plots/`](plots/) directory.

---

## Technologies & Tools Used
- **Language:** R (tested on R 4.6.1)
- **Data Manipulation & Visualization:** `ggplot2`, `corrplot`, `psych`, `scales`
- **Factor Analysis & Clustering:** `FactoMineR`, `factoextra`
- **Machine Learning:** `randomForest`
- **Reporting:** HTML5/CSS3 + Headless Microsoft Edge (`Compte_Rendu_TP_Serre_Agricole.pdf`)

---

## Architecture Overview
```text
iot_serre_agricole.csv (180 rows, 15 cols)
        │
        ▼
[1. Audit & Cleaning] ──► na.omit() ──► 172 complete observations
        │
        ├──► [2. EDA & Correlations] ──► corrplot, pairs.panels, 5 ggplot2 charts
        ├──► [3. Factor Analysis]    ──► PCA (4 axes) & CA (zone × fault)
        ├──► [4. Clustering]         ──► scale() ──► K-Means (k=4), Ward.D2, HCPC
        └──► [5. Supervised ML]      ──► 75/25 split ──► Random Forest (Clf & Reg)
                                                │
                                                ▼
                                     plots/*.png (17 figures)
```

---

## Project Structure
```text
TP_Serre_Agricole/
├── generate_all_plots.R               # Main reproducible R pipeline (generates all 17 plots)
├── iot_serre_agricole.csv             # Raw IoT greenhouse dataset (180 rows, 15 columns)
├── plots/                             # 17 exported PNG visualizations
├── compte_rendu.html                  # Self-contained HTML report
├── Compte_Rendu_TP_Serre_Agricole.pdf # Compiled A4 PDF report
├── CONTRIBUTING.md                    # Contribution guidelines
├── LICENSE                            # MIT License
├── .gitignore                         # Git ignore rules
└── README.md                          # Project documentation
```

---

## Installation & Configuration

1. **Clone the repository:**
   ```bash
   git clone https://github.com/<your-username>/TP_Serre_Agricole.git
   cd TP_Serre_Agricole
   ```

2. **Install required R packages:**
   Open R or RStudio and run:
   ```r
   install.packages(c(
     "ggplot2", "FactoMineR", "factoextra",
     "randomForest", "psych", "corrplot", "scales"
   ))
   ```

---

## Environment Variables
This project does **not** require any `.env` file or API keys. All data is local (`iot_serre_agricole.csv`).

---

## How to Run
Run the main R script from the repository root:
```bash
Rscript generate_all_plots.R
```
This will clean the dataset, train the models, and regenerate all 17 PNG figures inside `plots/`.

---

## Model Results
- **Random Forest Classification (`etat_panne`, $N_{\text{test}} = 43$):**
  - **Overall Accuracy:** 81.4% (35/43)
  - **Per-class Recall:** `Surchauffe_Serre` (100%), `Defaut_Capteur` (88.9%), `Normal` (88.9%), `Stress_Hydrique` (50.0%), `Sur_Irrigation` (50.0%)
- **Random Forest Regression (`score_stress`, $N_{\text{test}} = 43$):**
  - **RMSE:** 11.85 | **MAE:** 9.42 | **$R^2$:** 0.395

---

## Future Improvements
- Expose the trained Random Forest models via a REST API (e.g., R `plumber`).
- Connect the pipeline to a real-time IoT streaming dashboard (e.g., Angular frontend + .NET backend).

---

## Author
**[Your Name]**  
- GitHub: [@your-username](https://github.com/your-username)
- LinkedIn: [Your LinkedIn Profile](https://linkedin.com/in/your-profile)
