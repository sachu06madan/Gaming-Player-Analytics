$${\LARGE \textbf{Gaming Player Analytics: End-to-End}}$$

An analysis of 40,034 online game players covering engagement behaviour, SQL analysis, a simulated A/B test of a new reward system, churn-risk prediction with machine learning, and an interactive dashboard.

## Objectives

- Understand how players differ across engagement levels, genres and purchasing behaviour.
- Test whether a new reward system could improve 30-day retention (simulated experiment).
- Identify at-risk players using machine learning.

## Project workflow

Data cleaning comes first (missing values, duplicates, text formatting, play-time outliers and the `Churn_Risk_Status` field). The analysis then follows five stages:

1. **Engagement analysis:** compare Low, Medium and High engagement players.
2. **SQL analysis:** query player behaviour in PostgreSQL.
3. **Dashboard:** explore the player data visually.
4. **A/B testing:** test a simulated reward system with a two-proportion z-test.
5. **ML churn prediction:** compare models and assign each player a risk band.

## Repository structure

| File | Description |
|---|---|
| `Gaming_analytics_end-to-end.ipynb` | Main notebook: cleaning, database load, A/B test, modelling |
| `Gaming_Analysis.sql` | PostgreSQL analysis queries |
| `Dashboard_Engagement_Analysis_.html` | Interactive dashboard |
| `online_gaming_behavior_dataset.csv` | Raw dataset |
| `cleaned_gaming_dataset.csv` | Cleaned dataset with churn label |
| `churn_model_comparison.csv` | Model evaluation metrics |
| `player_churn_predictions.csv` | Churn probability and risk band per player |
| `churn_confusion_matrices.png` | Confusion matrices |
| `ab_test_retention.png` | A/B test chart |

## Dataset

40,034 rows, with no missing values or duplicate rows.

| Column | Description |
|---|---|
| `PlayerID` | Unique player identifier |
| `Age`, `Gender`, `Location` | Demographics (ages 15 to 49) |
| `GameGenre` | Action, RPG, Simulation, Sports or Strategy |
| `GameDifficulty` | Easy, Medium or Hard |
| `PlayTimeHours` | Play time in hours |
| `SessionsPerWeek` | Weekly sessions (0 to 19) |
| `AvgSessionDurationMinutes` | Average session length |
| `PlayerLevel` | Player level |
| `AchievementsUnlocked` | Achievements earned |
| `InGamePurchases` | 1 = has purchased, 0 = has not |
| `EngagementLevel` | Low, Medium or High |
| `Churn_Risk_Status` | Added field: `At Risk` if engagement is Low, otherwise `Active` |

## Engagement analysis

| Engagement | Players | Sessions per week | Session length (min) | Play time (hours) | Purchasers |
|---|---|---|---|---|---|
| High | 10,336 | 14.25 | 131.9 | 12.07 | 20.6% |
| Medium | 19,374 | 9.55 | 89.9 | 11.96 | 20.0% |
| Low | 10,324 | 4.53 | 66.9 | 12.10 | 19.7% |

- Session frequency and session length differ sharply between engagement levels.
- Total play time and purchase rate are nearly the same across levels.
- The five genres are evenly represented (about 8,000 players each).

## SQL analysis

`Gaming_Analysis.sql` covers genre distribution, behaviour by genre and engagement level, purchase participation, play-time segments, engagement by difficulty, high-playtime but low-engagement players, and a summary by engagement level.

## Dashboard

`Dashboard_Engagement_Analysis_.html` is not limited to engagement, despite its name. It also covers player demographics, gaming behaviour and purchasing. Open it in a web browser.

KPI cards at the top summarise players, age, play time, sessions, session length, player level, achievements, high engagement share, purchasing and high-playtime but low-engagement players.

| Section | What it shows |
|---|---|
| Executive Overview | Players by gender, genre, engagement level and location |
| Gaming Behaviour | Play time and session length by genre, sessions per week, difficulty, player level and play-time segments |
| Engagement Intelligence | Play time, sessions and achievements by engagement level; engagement by genre, age group and difficulty |
| Purchasing Intelligence | Purchasing vs non-purchasing players, and purchasing by genre, engagement, gender and location |

Filters for gender, location, genre and engagement update the dashboard. The A/B test and churn prediction results are not part of it; they are in the notebook and output files.

## A/B test (simulated)

> **Note:** the group sizes and retention counts are assumed values, not data from a real experiment.

**Question:** does the new reward system retain more players than the existing one after 30 days?

- **Null hypothesis (H0):** the new system does not improve retention.
- **Alternative hypothesis (H1):** retention is higher with the new system.

| Group | Reward system | Retained | 30-day retention |
|---|---|---|---|
| A (control) | Existing | 650 / 1,000 | 65.0% |
| B (treatment) | New | 720 / 1,000 | 72.0% |

A one-sided two-proportion z-test (α = 0.05) gives z = -3.37 and p = 0.0004, so the null hypothesis is rejected. The lift is 7 percentage points (10.8% relative). This demonstrates the method and is not evidence that a real reward system works.

The 95% confidence interval for the lift is about 2.9 to 11.1 percentage points. In a real test, players would be randomly assigned to the groups, with the sample size and success metric fixed before starting.

The dataset's share of `Active` players is 74.21%. It is a proxy and not a measured 30-day retention rate.

## Churn prediction

The goal is to flag players with low engagement from their profile and activity, so that retention offers can be targeted at them.

- **Target:** `At Risk` (25.8% of players).
- **Leakage control:** `PlayerID` and `EngagementLevel` are excluded from the features.
- **Split:** stratified 80/20 (8,007 test players), with 5-fold cross-validation on the training set.
- **Preprocessing:** scaled numeric features and one-hot encoded categorical features.

| Model | Accuracy | Precision | Recall | F1 | ROC-AUC | CV ROC-AUC |
|---|---|---|---|---|---|---|
| Random Forest | 0.9445 | 0.9159 | 0.8644 | 0.8894 | **0.9377** | **0.9429** |
| XGBoost | **0.9477** | **0.9173** | **0.8760** | **0.8962** | 0.9372 | 0.9419 |
| Decision Tree | 0.9368 | 0.9008 | 0.8484 | 0.8738 | 0.9098 | 0.9005 |
| Logistic Regression | 0.8740 | 0.8038 | 0.6765 | 0.7347 | 0.9047 | 0.9069 |
| Baseline (always Active) | 0.7421 | 0.0000 | 0.0000 | 0.0000 | 0.5000 | 0.5000 |

Random Forest is used for the predictions because it has the highest ROC-AUC. XGBoost is very close and scores higher on accuracy, precision, recall and F1.

On the test set, Random Forest correctly identified 1,785 of 2,065 at-risk players. It missed 280 and wrongly flagged 164 active players.

### Risk bands

| Band | Churn probability | Players |
|---|---|---|
| Low | up to 0.30 | 29,492 |
| Medium | above 0.30, up to 0.70 | 1,842 |
| High | above 0.70 | 8,700 |

These predictions cover all players, including those used for training, so they look more accurate than they would on new players. Use the test-set metrics to judge performance.

## Output

### A/B test result

![A/B test retention](ab_test_retention.png)

### Confusion matrices

![Confusion matrices](churn_confusion_matrices.png)

### Model comparison

The full metrics are in [`churn_model_comparison.csv`](churn_model_comparison.csv) and summarised in the table under Churn prediction.

### Player churn predictions (first 10 rows)

| PlayerID | Churn probability | Predicted risk | Actual status |
|---|---|---|---|
| 9000 | 0.0428 | Low | Active |
| 9001 | 0.0680 | Low | Active |
| 9002 | 0.0260 | Low | Active |
| 9003 | 0.0404 | Low | Active |
| 9004 | 0.1398 | Low | Active |
| 9005 | 0.8978 | High | At Risk |
| 9006 | 0.9505 | High | At Risk |
| 9007 | 0.0572 | Low | Active |
| 9008 | 0.0308 | Low | Active |
| 9009 | 0.0896 | Low | Active |

All 40,034 predictions are in [`player_churn_predictions.csv`](player_churn_predictions.csv).

## Tech stack

Python (pandas, NumPy, Matplotlib, scikit-learn, XGBoost, statsmodels, SQLAlchemy), PostgreSQL, Jupyter Notebook, HTML and JavaScript.

## How to run

1. Install the dependencies:

   ```bash
   pip install pandas numpy matplotlib seaborn scikit-learn xgboost statsmodels sqlalchemy psycopg2-binary jupyter
   ```

2. In the notebook's first code cell, replace the local Windows path with:

   ```python
   df = pd.read_csv("online_gaming_behavior_dataset.csv")
   ```

3. For the SQL part, create a PostgreSQL database and update the connection settings in the notebook. The notebook writes the data to a table named `gaming_players`, replacing any existing table of that name.
4. Run `jupyter notebook Gaming_analytics_end-to-end.ipynb` and execute the cells in order. Without PostgreSQL, skip the database cells.
5. Run the queries in `Gaming_Analysis.sql` using pgAdmin or `psql`.

## Limitations

- Churn risk is defined from the engagement label, not from observed players leaving.
- The data has no dates, so trends and actual retention over time cannot be measured.
- Purchases are recorded as yes or no, so revenue cannot be analysed.
- The A/B test is simulated.

$${\LARGE \textbf{Gaming Player Analytics: End-to-End}}$$

An analysis of 40,034 online game players covering engagement behaviour, SQL analysis, a simulated A/B test of a new reward system, churn-risk prediction with machine learning, and an interactive dashboard.

## Objectives

- Understand how players differ across engagement levels, genres and purchasing behaviour.
- Test whether a new reward system could improve 30-day retention (simulated experiment).
- Identify at-risk players using machine learning.

## Project workflow

Data cleaning comes first (missing values, duplicates, text formatting, play-time outliers and the `Churn_Risk_Status` field). The analysis then follows five stages:

1. **Engagement analysis:** compare Low, Medium and High engagement players.
2. **SQL analysis:** query player behaviour in PostgreSQL.
3. **Dashboard:** explore the player data visually.
4. **A/B testing:** test a simulated reward system with a two-proportion z-test.
5. **ML churn prediction:** compare models and assign each player a risk band.

## Repository structure

| File | Description |
|---|---|
| `Gaming_analytics_end-to-end.ipynb` | Main notebook: cleaning, database load, A/B test, modelling |
| `Gaming_Analysis.sql` | PostgreSQL analysis queries |
| `Dashboard_Engagement_Analysis_.html` | Interactive dashboard |
| `online_gaming_behavior_dataset.csv` | Raw dataset |
| `cleaned_gaming_dataset.csv` | Cleaned dataset with churn label |
| `churn_model_comparison.csv` | Model evaluation metrics |
| `player_churn_predictions.csv` | Churn probability and risk band per player |
| `churn_confusion_matrices.png` | Confusion matrices |
| `ab_test_retention.png` | A/B test chart |

## Dataset

40,034 rows, with no missing values or duplicate rows.

| Column | Description |
|---|---|
| `PlayerID` | Unique player identifier |
| `Age`, `Gender`, `Location` | Demographics (ages 15 to 49) |
| `GameGenre` | Action, RPG, Simulation, Sports or Strategy |
| `GameDifficulty` | Easy, Medium or Hard |
| `PlayTimeHours` | Play time in hours |
| `SessionsPerWeek` | Weekly sessions (0 to 19) |
| `AvgSessionDurationMinutes` | Average session length |
| `PlayerLevel` | Player level |
| `AchievementsUnlocked` | Achievements earned |
| `InGamePurchases` | 1 = has purchased, 0 = has not |
| `EngagementLevel` | Low, Medium or High |
| `Churn_Risk_Status` | Added field: `At Risk` if engagement is Low, otherwise `Active` |

## Engagement analysis

| Engagement | Players | Sessions per week | Session length (min) | Play time (hours) | Purchasers |
|---|---|---|---|---|---|
| High | 10,336 | 14.25 | 131.9 | 12.07 | 20.6% |
| Medium | 19,374 | 9.55 | 89.9 | 11.96 | 20.0% |
| Low | 10,324 | 4.53 | 66.9 | 12.10 | 19.7% |

- Session frequency and session length differ sharply between engagement levels.
- Total play time and purchase rate are nearly the same across levels.
- The five genres are evenly represented (about 8,000 players each).

## SQL analysis

`Gaming_Analysis.sql` covers genre distribution, behaviour by genre and engagement level, purchase participation, play-time segments, engagement by difficulty, high-playtime but low-engagement players, and a summary by engagement level.

## Dashboard

`Dashboard_Engagement_Analysis_.html` is not limited to engagement, despite its name. It also covers player demographics, gaming behaviour and purchasing. Open it in a web browser.

KPI cards at the top summarise players, age, play time, sessions, session length, player level, achievements, high engagement share, purchasing and high-playtime but low-engagement players.

| Section | What it shows |
|---|---|
| Executive Overview | Players by gender, genre, engagement level and location |
| Gaming Behaviour | Play time and session length by genre, sessions per week, difficulty, player level and play-time segments |
| Engagement Intelligence | Play time, sessions and achievements by engagement level; engagement by genre, age group and difficulty |
| Purchasing Intelligence | Purchasing vs non-purchasing players, and purchasing by genre, engagement, gender and location |

Filters for gender, location, genre and engagement update the dashboard. The A/B test and churn prediction results are not part of it; they are in the notebook and output files.

## A/B test (simulated)

> **Note:** the group sizes and retention counts are assumed values, not data from a real experiment.

**Question:** does the new reward system retain more players than the existing one after 30 days?

- **Null hypothesis (H0):** the new system does not improve retention.
- **Alternative hypothesis (H1):** retention is higher with the new system.

| Group | Reward system | Retained | 30-day retention |
|---|---|---|---|
| A (control) | Existing | 650 / 1,000 | 65.0% |
| B (treatment) | New | 720 / 1,000 | 72.0% |

A one-sided two-proportion z-test (α = 0.05) gives z = -3.37 and p = 0.0004, so the null hypothesis is rejected. The lift is 7 percentage points (10.8% relative). This demonstrates the method and is not evidence that a real reward system works.

The 95% confidence interval for the lift is about 2.9 to 11.1 percentage points. In a real test, players would be randomly assigned to the groups, with the sample size and success metric fixed before starting.

The dataset's share of `Active` players is 74.21%. It is a proxy and not a measured 30-day retention rate.

## Churn prediction

The goal is to flag players with low engagement from their profile and activity, so that retention offers can be targeted at them.

- **Target:** `At Risk` (25.8% of players).
- **Leakage control:** `PlayerID` and `EngagementLevel` are excluded from the features.
- **Split:** stratified 80/20 (8,007 test players), with 5-fold cross-validation on the training set.
- **Preprocessing:** scaled numeric features and one-hot encoded categorical features.

| Model | Accuracy | Precision | Recall | F1 | ROC-AUC | CV ROC-AUC |
|---|---|---|---|---|---|---|
| Random Forest | 0.9445 | 0.9159 | 0.8644 | 0.8894 | **0.9377** | **0.9429** |
| XGBoost | **0.9477** | **0.9173** | **0.8760** | **0.8962** | 0.9372 | 0.9419 |
| Decision Tree | 0.9368 | 0.9008 | 0.8484 | 0.8738 | 0.9098 | 0.9005 |
| Logistic Regression | 0.8740 | 0.8038 | 0.6765 | 0.7347 | 0.9047 | 0.9069 |
| Baseline (always Active) | 0.7421 | 0.0000 | 0.0000 | 0.0000 | 0.5000 | 0.5000 |

Random Forest is used for the predictions because it has the highest ROC-AUC. XGBoost is very close and scores higher on accuracy, precision, recall and F1.

On the test set, Random Forest correctly identified 1,785 of 2,065 at-risk players. It missed 280 and wrongly flagged 164 active players.

### Risk bands

| Band | Churn probability | Players |
|---|---|---|
| Low | up to 0.30 | 29,492 |
| Medium | above 0.30, up to 0.70 | 1,842 |
| High | above 0.70 | 8,700 |

These predictions cover all players, including those used for training, so they look more accurate than they would on new players. Use the test-set metrics to judge performance.

## Output

### A/B test result

![A/B test retention](ab_test_retention.png)

### Confusion matrices

![Confusion matrices](churn_confusion_matrices.png)

### Model comparison

The full metrics are in [`churn_model_comparison.csv`](churn_model_comparison.csv) and summarised in the table under Churn prediction.

### Player churn predictions (first 10 rows)

| PlayerID | Churn probability | Predicted risk | Actual status |
|---|---|---|---|
| 9000 | 0.0428 | Low | Active |
| 9001 | 0.0680 | Low | Active |
| 9002 | 0.0260 | Low | Active |
| 9003 | 0.0404 | Low | Active |
| 9004 | 0.1398 | Low | Active |
| 9005 | 0.8978 | High | At Risk |
| 9006 | 0.9505 | High | At Risk |
| 9007 | 0.0572 | Low | Active |
| 9008 | 0.0308 | Low | Active |
| 9009 | 0.0896 | Low | Active |

All 40,034 predictions are in [`player_churn_predictions.csv`](player_churn_predictions.csv).

## Tech stack

Python (pandas, NumPy, Matplotlib, scikit-learn, XGBoost, statsmodels, SQLAlchemy), PostgreSQL, Jupyter Notebook, HTML and JavaScript.

## How to run

1. Install the dependencies:

   ```bash
   pip install pandas numpy matplotlib seaborn scikit-learn xgboost statsmodels sqlalchemy psycopg2-binary jupyter
   ```

2. In the notebook's first code cell, replace the local Windows path with:

   ```python
   df = pd.read_csv("online_gaming_behavior_dataset.csv")
   ```

3. For the SQL part, create a PostgreSQL database and update the connection settings in the notebook. The notebook writes the data to a table named `gaming_players`, replacing any existing table of that name.
4. Run `jupyter notebook Gaming_analytics_end-to-end.ipynb` and execute the cells in order. Without PostgreSQL, skip the database cells.
5. Run the queries in `Gaming_Analysis.sql` using pgAdmin or `psql`.

## Limitations

- Churn risk is defined from the engagement label, not from observed players leaving.
- The data has no dates, so trends and actual retention over time cannot be measured.
- Purchases are recorded as yes or no, so revenue cannot be analysed.
- The A/B test is simulated.

## Conclusion

This project shows how player data can be taken from cleaning through to prediction. Engaged players stand out by how often and how long they play in each session, while total play time and purchase rate are nearly the same across engagement levels.

The machine learning models identify low-engagement players well, with Random Forest reaching a ROC-AUC of 0.938 on test data. The simulated A/B test shows how a new reward system could be evaluated before rolling it out.

A sensible next step is to target at-risk players with offers that encourage more frequent sessions, and to test them in a real A/B experiment. Tracking actual player activity over time would also allow churn to be measured directly.
