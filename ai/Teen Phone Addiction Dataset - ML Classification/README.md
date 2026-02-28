# Teen Phone Addiction Dataset - ML Classification Project

This project provides a complete pipeline for preprocessing and machine learning classification of the teen phone addiction dataset.
Running the Teen Phone Addiction ML Pipeline
Prerequisites
Install dependencies via:
textpip install -r requirements.txt
Step 1: Data Preprocessing
Execute:
textpython preprocessing.py
This loads the dataset (teen_phone_addiction_dataset.csv), handles missing values, encodes categories, creates addiction classes (Low, Medium, High based on percentiles), scales features, generates visualizations, and saves preprocessed_data.csv along with plots in visualizations/.
Step 2: Machine Learning Classification
Execute:
textpython ml_classification.py
This loads the preprocessed data, splits into train/test sets (80/20 stratified), trains and tunes SVM, Decision Tree, Random Forest, and XGBoost via 5-fold GridSearchCV, evaluates with accuracy, precision, recall, F1-score, confusion matrices, and ROC AUC, and saves results in ml_results/ including summaries, comparisons, visualizations, and model files (.pkl).
Ensure preprocessing is run first to avoid file errors. The pipeline uses fixed seeds for reproducibility.