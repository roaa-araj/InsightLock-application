import pandas as pd
import numpy as np
import os
import shutil
from datetime import datetime
import json

class DataPreprocessor:
    def __init__(self, dataset_root):
        """
        Initialize Data Preprocessor for StudentLife dataset
        
        Args:
            dataset_root (str): Path to the root StudentLife dataset directory
        """
        self.dataset_root = dataset_root
        self.backup_root = os.path.join(os.path.dirname(dataset_root), 'dataset_backup')
        self.preprocessing_log = []
        
    def create_backup(self):
        """Create a backup of the original dataset before preprocessing"""
        if os.path.exists(self.backup_root):
            print(f"Backup already exists at: {self.backup_root}")
            return False
        
        print(f"Creating backup of dataset at: {self.backup_root}")
        try:
            shutil.copytree(self.dataset_root, self.backup_root)
            print(" Backup created successfully")
            return True
        except Exception as e:
            print(f" Backup failed: {e}")
            return False
    
    def remove_duplicates(self, df, filename):
        """
        Remove duplicate rows from dataframe
        
        Args:
            df (pd.DataFrame): DataFrame to clean
            filename (str): Name of the file being processed
            
        Returns:
            pd.DataFrame: Cleaned dataframe
        """
        initial_rows = len(df)
        df_clean = df.drop_duplicates()
        duplicates_removed = initial_rows - len(df_clean)
        
        if duplicates_removed > 0:
            self.preprocessing_log.append({
                'file': filename,
                'action': 'remove_duplicates',
                'rows_removed': duplicates_removed,
                'rows_remaining': len(df_clean)
            })
            print(f"  - Removed {duplicates_removed} duplicate rows")
        
        return df_clean
    
    def handle_outliers(self, df, column, filename, method='clip', threshold=3.0):
        """
        Handle outliers in a specific column using IQR or Z-score method
        
        Args:
            df (pd.DataFrame): DataFrame to clean
            column (str): Column name to check for outliers
            filename (str): Name of the file being processed
            method (str): 'clip' to clip outliers, 'remove' to remove rows with outliers
            threshold (float): Z-score threshold for outlier detection
            
        Returns:
            pd.DataFrame: Cleaned dataframe
        """
        if column not in df.columns:
            return df
        
        # Calculate IQR
        Q1 = df[column].quantile(0.25)
        Q3 = df[column].quantile(0.75)
        IQR = Q3 - Q1
        
        # Define outlier bounds
        lower_bound = Q1 - 1.5 * IQR
        upper_bound = Q3 + 1.5 * IQR
        
        outliers_count = ((df[column] < lower_bound) | (df[column] > upper_bound)).sum()
        
        if outliers_count > 0:
            if method == 'clip':
                df[column] = df[column].clip(lower=lower_bound, upper=upper_bound)
                self.preprocessing_log.append({
                    'file': filename,
                    'action': f'clip_outliers_{column}',
                    'outliers_handled': outliers_count,
                    'method': 'IQR clipping'
                })
                print(f"  - Clipped {outliers_count} outliers in column '{column}'")
            elif method == 'remove':
                df_clean = df[(df[column] >= lower_bound) & (df[column] <= upper_bound)]
                rows_removed = len(df) - len(df_clean)
                self.preprocessing_log.append({
                    'file': filename,
                    'action': f'remove_outliers_{column}',
                    'rows_removed': rows_removed,
                    'rows_remaining': len(df_clean)
                })
                print(f"  - Removed {rows_removed} rows with outliers in column '{column}'")
                return df_clean
        
        return df
    
    def validate_timestamps(self, df, filename, timestamp_column=0):
        """
        Validate and clean timestamp column
        
        Args:
            df (pd.DataFrame): DataFrame to validate
            filename (str): Name of the file being processed
            timestamp_column (int or str): Column index or name for timestamps
            
        Returns:
            pd.DataFrame: Cleaned dataframe
        """
        if isinstance(timestamp_column, int):
            col_name = df.columns[timestamp_column]
        else:
            col_name = timestamp_column
        
        # Check if column contains numeric timestamps
        try:
            # Try to convert to numeric if not already
            if df[col_name].dtype == 'object':
                df[col_name] = pd.to_numeric(df[col_name], errors='coerce')
            
            # Remove rows with invalid timestamps (NaN)
            initial_rows = len(df)
            df_clean = df.dropna(subset=[col_name])
            invalid_timestamps = initial_rows - len(df_clean)
            
            if invalid_timestamps > 0:
                self.preprocessing_log.append({
                    'file': filename,
                    'action': 'remove_invalid_timestamps',
                    'rows_removed': invalid_timestamps,
                    'rows_remaining': len(df_clean)
                })
                print(f"  - Removed {invalid_timestamps} rows with invalid timestamps")
            
            return df_clean
        except Exception as e:
            print(f"  - Warning: Could not validate timestamps: {e}")
            return df
    
    def preprocess_app_usage_file(self, filepath):
        """Preprocess app usage CSV file"""
        filename = os.path.basename(filepath)
        print(f"\nPreprocessing: {filename}")
        
        try:
            df = pd.read_csv(filepath)
            initial_rows = len(df)

            # Remove empty column
            df = self.remove_empty_columns(df, filename)
            
            # Remove duplicates
            df = self.remove_duplicates(df, filename)
            
            # Validate timestamps (first column)
            df = self.validate_timestamps(df, filename, 0)
            
            # Handle outliers in numeric columns
            numeric_columns = df.select_dtypes(include=[np.number]).columns
            for col in numeric_columns:
                if 'numActivities' in col or 'numRunning' in col:
                    df = self.handle_outliers(df, col, filename, method='clip')
            
            # Save cleaned data
            df.to_csv(filepath, index=False)
            final_rows = len(df)
            print(f"  Cleaned: {initial_rows} → {final_rows} rows ({initial_rows - final_rows} removed)")
            
            return True
        except Exception as e:
            print(f"  Error processing {filename}: {e}")
            return False
    
    def preprocess_activity_file(self, filepath):
        """Preprocess activity CSV file"""
        filename = os.path.basename(filepath)
        print(f"\nPreprocessing: {filename}")
        
        try:
            df = pd.read_csv(filepath)
            initial_rows = len(df)
            
            # Remove duplicates
            df = self.remove_duplicates(df, filename)
            
            # Handle outliers in activity inference column (usually second column)
            numeric_columns = df.select_dtypes(include=[np.number]).columns
            for col in numeric_columns:
                if 'inference' in col.lower() or col == df.columns[1]:
                    df = self.handle_outliers(df, col, filename, method='clip')
            
            # Save cleaned data
            df.to_csv(filepath, index=False)
            final_rows = len(df)
            print(f"   Cleaned: {initial_rows} → {final_rows} rows ({initial_rows - final_rows} removed)")
            
            return True
        except Exception as e:
            print(f"   Error processing {filename}: {e}")
            return False
    
    def preprocess_phonelock_file(self, filepath):
        """Preprocess phonelock CSV file"""
        filename = os.path.basename(filepath)
        print(f"\nPreprocessing: {filename}")
        
        try:
            df = pd.read_csv(filepath)
            initial_rows = len(df)
            
            # Remove duplicates (though validation shows none)
            df = self.remove_duplicates(df, filename)
            
            # Save cleaned data
            df.to_csv(filepath, index=False)
            final_rows = len(df)
            print(f"   Cleaned: {initial_rows} → {final_rows} rows ({initial_rows - final_rows} removed)")
            
            return True
        except Exception as e:
            print(f"   Error processing {filename}: {e}")
            return False
    
    def preprocess_dataset(self, create_backup=True):
        """
        Preprocess entire dataset based on validation report findings
        
        Args:
            create_backup (bool): Whether to create a backup before preprocessing
        """
        print("=" * 60)
        print("Starting Data Preprocessing")
        print("=" * 60)
        
        if create_backup:
            self.create_backup()
        
        # Define paths
        app_usage_path = os.path.join(self.dataset_root, 'app_usage')
        phonelock_path = os.path.join(self.dataset_root, 'sensing', 'phonelock')
        activity_path = os.path.join(self.dataset_root, 'sensing', 'activity')
        
        # Preprocess app usage files
        print("\n" + "=" * 60)
        print("Preprocessing App Usage Files")
        print("=" * 60)
        if os.path.exists(app_usage_path):
            for filename in os.listdir(app_usage_path):
                if filename.endswith('.csv'):
                    filepath = os.path.join(app_usage_path, filename)
                    self.preprocess_app_usage_file(filepath)
        
        # Preprocess activity files
        print("\n" + "=" * 60)
        print("Preprocessing Activity Files")
        print("=" * 60)
        if os.path.exists(activity_path):
            for filename in os.listdir(activity_path):
                if filename.endswith('.csv'):
                    filepath = os.path.join(activity_path, filename)
                    self.preprocess_activity_file(filepath)
        
        # Preprocess phonelock files (minimal preprocessing needed)
        print("\n" + "=" * 60)
        print("Preprocessing Phone Lock Files")
        print("=" * 60)
        if os.path.exists(phonelock_path):
            for filename in os.listdir(phonelock_path):
                if filename.endswith('.csv'):
                    filepath = os.path.join(phonelock_path, filename)
                    self.preprocess_phonelock_file(filepath)
        
        # Save preprocessing log
        self.save_preprocessing_log()
        
        print("\n" + "=" * 60)
        print("Preprocessing Complete")
        print("=" * 60)
        print(f"Total actions: {len(self.preprocessing_log)}")
        print("Check preprocessing_log.json for detailed information")
    
    def save_preprocessing_log(self):
        """Save preprocessing log to JSON file"""
        log_filepath = os.path.join(
            os.path.dirname(self.dataset_root), 
            'preprocessing_log.json'
        )
        
        log_data = {
            'timestamp': datetime.now().isoformat(),
            'dataset_root': self.dataset_root,
            'actions': self.preprocessing_log,
            'total_actions': len(self.preprocessing_log)
        }
        
        with open(log_filepath, 'w') as f:
            json.dump(log_data, f, indent=2)
        
        print(f"\n Preprocessing log saved to: {log_filepath}")

    def remove_empty_columns(self, df, filename):
        """
        Remove columns where all values are NaN or empty strings.
        
        Args:
            df (pd.DataFrame): DataFrame to clean
            filename (str): Name of the file being processed
            
        Returns:
            pd.DataFrame: Cleaned DataFrame
        """
        empty_cols = [col for col in df.columns if df[col].isnull().all() or (df[col] == "").all()]
        if empty_cols:
            df = df.drop(columns=empty_cols)
            self.preprocessing_log.append({
                'file': filename,
                'action': 'remove_empty_columns',
                'columns_removed': empty_cols,
                'columns_remaining': list(df.columns)
            })
            print(f"  - Removed empty columns: {empty_cols}")
        return df


def main():
    """Main function to run preprocessing standalone"""
    import sys
    
    if len(sys.argv) < 2:
        print("Usage: python preprocessor.py <dataset_root_path>")
        print("Example: python preprocessor.py /path/to/dataset")
        sys.exit(1)
    
    dataset_root = sys.argv[1]
    
    if not os.path.exists(dataset_root):
        print(f"Error: Dataset path does not exist: {dataset_root}")
        sys.exit(1)
    
    preprocessor = DataPreprocessor(dataset_root)
    preprocessor.preprocess_dataset(create_backup=True)


if __name__ == '__main__':
    main()
