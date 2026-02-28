from sklearn.ensemble import IsolationForest
import pandas as pd
import numpy as np
from sklearn.preprocessing import StandardScaler


def preprocess_studentlife_data(input_file, output_file, contamination=0.1, random_state=42, standardize=True):
    """
    Preprocess StudentLife dataset:
    - Remove empty/all-null columns
    - Remove duplicates
    - Handle outliers (Isolation Forest)
    - Standardize numeric features
    
    """
    
    # Load dataset
    df = pd.read_csv(input_file)
    print(f"Loaded dataset: {len(df)} rows, {len(df.columns)} columns")

    ids = df[['user_id', 'date']]

   # Remove user_id and date columns if they exist
    # cols_to_drop = [c for c in ['user_id', 'date'] if c in df.columns]
    # if cols_to_drop:
    #     df = df.drop(columns=cols_to_drop)
    #     print(f"Removed metadata columns: {cols_to_drop}")
    
    # Drop empty/all-null columns
    empty_cols = [col for col in df.columns if df[col].isnull().all() or (df[col] == "").all()]
    df = df.drop(columns=empty_cols)
    print(f"Removed empty columns: {empty_cols}")

    
    numeric_cols = df.select_dtypes(include=[np.number]).columns.tolist()
    numeric_data = df[numeric_cols]

    # Remove duplicates
    initial_rows = len(df)
    df = df.drop_duplicates().reset_index(drop=True)
    print(f"Removed duplicates: {initial_rows - len(df)} rows")
    
    # Handle outliers (Isolation Forest on numeric features)
    # numeric_cols = df.select_dtypes(include=np.number).columns.tolist()
    # if numeric_cols:
    #     iso = IsolationForest(contamination=contamination, random_state=random_state)
    #     outliers = iso.fit_predict(df[numeric_cols])
    #     outlier_count = (outliers == -1).sum()
    #     df = df[outliers == 1].reset_index(drop=True)
    #     print(f"Removed {outlier_count} outlier rows using Isolation Forest")
    
    # # Standardize numeric features
    # if standardize and numeric_cols:
    #     scaler = StandardScaler()
    #     df[numeric_cols] = scaler.fit_transform(df[numeric_cols])
    #     print(f"Standardized numeric features: {numeric_cols}")
    df = remove_outliers(df)
    
    df = feature_engineering(df)
   
    # Save preprocessed data
    scaled = StandardScaler().fit_transform(numeric_data)
    scaled_df = pd.DataFrame(scaled, columns=numeric_data.columns, index=numeric_data.index)

    # Reattach IDs
    # return final_df
    df.to_csv(output_file, index=False)
    print(f"Saved preprocessed dataset: {len(df)} rows, {len(df.columns)} columns → {output_file}")
    
    return df
def remove_outliers(df, threshold=0.1):
    """Robust outlier removal using IQR and IsolationForest"""
    # IQR method
    Q1 = df.quantile(0.25)
    Q3 = df.quantile(0.75)
    IQR = Q3 - Q1
    mask = ((df >= (Q1 - 1.5 * IQR)) & (df <= (Q3 + 1.5 * IQR))).all(axis=1)
    df_clean = df[mask]

    # Isolation Forest
    if len(df_clean) > 50 and threshold > 0:
        iso = IsolationForest(contamination=min(threshold, 0.1), random_state=42)
        labels = iso.fit_predict(df_clean)
        df_clean = df_clean[labels == 1]

    return df_clean


def feature_engineering(df):
    """
    Create engineered features based on PCA insights and behavioral logic.
    Feature contributions to PC1:
                  Feature  PC1_Loading
0           phone_unlocks     0.437831
1   estimated_screen_time     0.437831
3         usage_intensity     0.437831
8       long_lock_periods     0.437831
6         evening_unlocks     0.245143
7           night_unlocks     0.241152
4         morning_unlocks     0.209376
5       afternoon_unlocks     0.197776
13    stationary_duration     0.125998
2       avg_lock_duration    -0.122444

    """

    df = df.copy()

    # -----------------------------
    # Total unlocks (time aggregation)
    # -----------------------------
    unlock_cols = [
        'morning_unlocks',
        'afternoon_unlocks',
        'evening_unlocks',
        'night_unlocks'
    ]

    if all(col in df.columns for col in unlock_cols):
        df['total_unlocks'] = df[unlock_cols].sum(axis=1)

        # df['total_unlocks'] = df['total_unlocks'].replace(0, 1)
        df['total_unlocks'] = df['total_unlocks'].clip(lower=1)

        df['evening_ratio'] = df['evening_unlocks'] / df['total_unlocks']
        df['night_ratio'] = df['night_unlocks'] / df['total_unlocks']
        df['morning_ratio'] = df['morning_unlocks'] / df['total_unlocks']
        df['afternoon_ratio'] = df['afternoon_unlocks'] / df['total_unlocks']

    # -----------------------------
    # Activity balance score
    # -----------------------------
    activity_cols = [
        'walking_duration',
        'running_duration',
        'stationary_duration'
    ]

    if all(col in df.columns for col in activity_cols):
        df['total_activity_duration'] = (
            df['walking_duration'] +
            df['running_duration'] +
            df['stationary_duration']
        )

        # df['total_activity_duration'] = df['total_activity_duration'].replace(0, 1)
        df['total_activity_duration'] = df['total_activity_duration'].clip(lower=1)

        df['active_ratio_calculated'] = (
            (df['walking_duration'] + df['running_duration'])
            / df['total_activity_duration']
        )

        df['sedentary_ratio_calculated'] = (
            df['stationary_duration']
            / df['total_activity_duration']
        )

    # -----------------------------
    #  PCA-based Behavior Score (PC1 approximation)
    # Based on PCA loadings
    # -----------------------------
    required_cols = [
        'phone_unlocks',
        'estimated_screen_time',
        'usage_intensity',
        'long_lock_periods',
        'evening_unlocks',
        'night_unlocks',
        'morning_unlocks',
        'afternoon_unlocks',
        'stationary_duration',
        'avg_lock_duration'
    ]

    if all(col in df.columns for col in required_cols):
        df['behavior_score'] = (
            0.437831 * df['phone_unlocks'] +
            0.437831 * df['estimated_screen_time'] +
            0.437831 * df['usage_intensity'] +
            0.437831 * df['long_lock_periods'] +
            0.245143 * df['evening_unlocks'] +
            0.241152 * df['night_unlocks'] +
            0.209376 * df['morning_unlocks'] +
            0.197776 * df['afternoon_unlocks'] +
            0.125998 * df['stationary_duration'] -
            0.122444 * df['avg_lock_duration']
        )

    if 'behavior_score' in df.columns:
        min_val = df['behavior_score'].min()
        max_val = df['behavior_score'].max()
        df['behavior_score'] = (df['behavior_score'] - min_val) / (max_val - min_val + 1e-8)
        # df['behavior_score_normalized'] = (df['behavior_score'] - min_val) / (max_val - min_val + 1e-8)

        for col in ['total_unlocks', 'estimated_screen_time', 'long_lock_periods']:
            if col in df.columns:
                df[col] = df[col].clip(lower=0)
                df[f'{col}_log'] = np.log1p(df[col])
                # df[f'{col}_log'] = np.log1p(df[col])

    print("Feature engineering completed.")
    return df

if __name__ == "__main__":
    input_file = "studentlife_dataset_cleaned.csv"
    output_file = "studentlife_clean2.csv"

    preprocess_studentlife_data(input_file, output_file)

    # df = pd.read_csv(input_file)

    # # Remove empty columns (optional)
    # empty_cols = [col for col in df.columns if df[col].isnull().all() or (df[col] == "").all()]
    # df = df.drop(columns=empty_cols)

    # # Remove outliers but keep user_id and date
    # df_clean = remove_outliers(df, contamination=0.1, exclude_cols=["user_id", "date"])

    # df_clean.to_csv(output_file, index=False)

    # print(f"Removed empty columns: {empty_cols}")
    # print(f"Cleaned dataset saved to {output_file}. Original rows: {len(df)}, Cleaned rows: {len(df_clean)}")

