# Lending Club Loan Default Analysis

- Source data: `M:\Abhay\Downlodes\Lending_Club_Datasets_new\loan_data.csv`
- Target: `not.fully.paid`
- Dropped highly correlated feature(s): `fico`
- Strong correlation pairs:
  - `int.rate` and `fico` = 0.7148

## Class Balance
- Fully paid: 8045
- Not fully paid: 1533

## Model
- Architecture: 2 hidden layers (32, 16) with ReLU and sigmoid output
- Decision threshold selected on validation set: 0.54

## Test Metrics
- ROC AUC: 0.6662
- Accuracy @ 0.50: 0.6331
- F1 @ 0.50: 0.3424
- Accuracy @ best threshold: 0.6915
- Precision @ best threshold: 0.2552
- Recall @ best threshold: 0.4821
- F1 @ best threshold: 0.3337

## Training Trace
- Epochs trained: 34
- Final train loss: 0.5836
- Final val loss: 0.6549

## Prediction Snapshot
- Row 1: prob_default=0.4454, actual=0
- Row 2: prob_default=0.3947, actual=0
- Row 3: prob_default=0.4461, actual=0
- Row 4: prob_default=0.3910, actual=0
- Row 5: prob_default=0.3243, actual=0
- Row 6: prob_default=0.3398, actual=0
- Row 7: prob_default=0.5043, actual=0
- Row 8: prob_default=0.8172, actual=0
- Row 9: prob_default=0.3919, actual=0
- Row 10: prob_default=0.3161, actual=0