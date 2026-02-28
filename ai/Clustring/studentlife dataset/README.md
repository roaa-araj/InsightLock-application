# StudentLife Dataset 
# Running the Dataset Builder
To construct the processed dataset from raw StudentLife data, execute the following:
Command-Line Interface
Bashpython main.py /path/to/dataset_root -o studentlife_dataset.csv
Programmatic Interface
Pythonfrom main import StudentLifeDatasetBuilder

builder = StudentLifeDatasetBuilder('/path/to/dataset_root')
df = builder.build_dataset('studentlife_dataset.csv')
This generates a consolidated CSV file with engineered features, aligned by user and date, suitable for subsequent analytical procedures.

# Executing Final Preprocessing
To apply advanced preprocessing to the StudentLife dataset, encompassing feature scaling, missing value imputation, outlier detection, and engineering, execute the following:
python run_preprocessing.py

# Executing Enhanced Clustering Optimizer
python enhanced_clustering_optimizer.py