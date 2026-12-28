# Low Birth Weight Prediction Using Logistic Regression in R

## Introduction

This project investigates maternal factors associated with low birth weight using logistic regression.
The analysis compares a full versus reduced regression model and evaluates predictive performance using a test dataset. I also explore changing the classification threshold to balance sensitivity and specificity, which is vital in medical contexts such as this.

## R Libraries

| Library | Purpose |
|---|---|
| `MASS` | Accessing the birth weight dataset |
| `caret` | Data splitting, modelling and classification evaluation |
| `pROC` | ROC curves and AUC |
| `car` | Generalised variance inflation factors |

## Data

Using the `birthwt` dataset from the `MASS` package in R.

The dataset contains **189 observations and 10 variables**.

The outcome variable is `low`:

- **0:** Normal birth weight (≥2,500 g)
- **1:** Low birth weight (<2,500 g)

Predictors include maternal age, weight, race, smoking status, previous premature labours, hypertension, uterine irritability and first-trimester physician visits.

The variable `bwt`, representing actual birth weight in grams, was excluded from modelling because it directly determines the outcome (i.e. small bwt = low).

### Descriptive Statistics

| Characteristic | Result |
|---|---:|
| Mean maternal age | 23.24 years |
| Median maternal weight | 121 pounds |
| Low-birth-weight cases | 31.22% |

## Data Preparation

Categorical variables were converted into factors to ensure they were appropriately represented in regression models.

These included:

- Low birth weight
- Race
- Smoking status
- Previous premature labours
- Hypertension
- Uterine irritability
- First-trimester physician visits

### Previous Premature Labour

The original `ptl` variable recorded the number of previous premature labours.

Because some categories contained very few observations, a binary variable called `ptl_any` was created:

- **FALSE:** No previous premature labour
- **TRUE:** At least one previous premature labour


### Training and Test Data

A stratified 80/20 training/test split was created (and seeded).
Both regression models were fitted using the training dataset only.

## Statistical Modelling

### Full Regression Model

Training AIC: 182.23


### Reduced Regression Model

The reduced model included:

- Maternal weight
- Race
- Previous premature labour (`ptl_any`)
- Hypertension

Training AIC: 179.41

The reduced model had a slightly lower AIC than the full model.


### Odds Ratios

The reduced model produced the following estimates:

| Predictor | Odds ratio | 95% confidence interval |
|---|---:|---|
| Maternal weight | 0.986 | 0.971–1.000 |
| Race category 2 vs 1 | 2.685 | 0.926–7.832 |
| Race category 3 vs 1 | 1.274 | 0.547–2.935 |
| Any previous premature labour | 4.599 | 1.785–12.430 |
| Hypertension | 6.958 | 1.599–37.416 |

Maternal weight was associated with slightly lower estimated odds of low birth weight per additional pound.

Previous premature labour and hypertension were associated with higher estimated odds.

However, several confidence intervals were wide, which suggests a considerable degree of uncertainty (particularly race)

These findings describe associations and should not be interpreted as causal effects - for example, any relationship with race is likely to reflect systemic or socioeconomic factors rather than any direct medical effect.


## Multicollinearity

| Predictor | Adjusted GVIF |
|---|---:|
| Race | 1.020 |
| Previous premature labour | 1.007 |
| Hypertension | 1.025 |
| Maternal weight | 1.058 |

The values were close to 1, suggesting no substantial multicollinearity among the predictors.


## Model Evaluation

The reduced logistic regression model was evaluated using the test dataset.

Predicted probabilities were generated using `caret`, and ROC-AUC was calculated using `pROC`.

### Classification Threshold: 0.50

| Metric | Result |
|---|---:|
| Accuracy | 72.97% |
| Sensitivity | 36.36% |
| Specificity | 88.46% |
| Balanced accuracy | 62.41% |
| ROC-AUC | 0.7657 |

At the default threshold of 0.50, the model correctly identified **4 of the 11 low-birth-weight cases** in the test dataset.

Although specificity was relatively high, sensitivity was low.


### ROC-AUC

The model achieved a test ROC-AUC of **0.7657**.
This suggests some ability to distinguish between low-birth-weight and normal-birth-weight cases.

## Classification Threshold Analysis

Because sensitivity was low at the default threshold, I investigated a lower threshold at 0.3.

| Metric | Threshold 0.50 | Threshold 0.30 |
|---|---:|---:|
| Accuracy | 72.97% | 70.27% |
| Sensitivity | 36.36% | 63.64% |
| Specificity | 88.46% | 73.08% |
| Balanced accuracy | 62.41% | 68.36% |
| True positives | 4 | 7 |
| False negatives | 7 | 4 |
| False positives | 3 | 7 |
| True negatives | 23 | 19 |

Lowering the threshold increased sensitivity from **36.36% to 63.64%**.
The model identified three additional low-birth-weight cases, but also produced four additional false positives.
Overall accuracy decreased slightly.

If this were for a screening procedure, higher sensitivity may be more desirable because failing to identify a true positive may have more serious consequences than an extra unnecessary medical assessment.

## Limitations

### Sparse Categories

Some categories contained very few observations.
The full model produced extreme coefficient estimates and unreliable confidence intervals for certain first-trimester physician visit categories. 
This was less of an issue for the reduced model.

### Classification Threshold Selection

The threshold of 0.3 was explored using test-set results. Thus, it is more explanatory than anything. In future, exploring thresholds usin training data is more ideal.

### Historical Data
The dataset was collected in 1986 and likely does not reflect modern maternal populations or healthcare practices; this project is purely for educational intent.
