"""
Preprocessing Script for Teen Phone Addiction Dataset
This script handles data loading, cleaning, preprocessing, and visualization.
"""

import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.preprocessing import StandardScaler, LabelEncoder
from sklearn.decomposition import PCA
import os
import warnings
warnings.filterwarnings('ignore')

# Set style for better visualizations
sns.set_style("whitegrid")
plt.rcParams['figure.figsize'] = (12, 8)

class DataPreprocessor:
   
    def __init__(self, data_path, output_dir='visualizations'):
        """
        Initialize the preprocessor.
        
        Parameters:
        -----------
        data_path : str
            Path to the CSV file
        output_dir : str
            Directory to save visualizations
        """
        self.data_path = data_path
        self.output_dir = output_dir
        self.original_data = None
        self.processed_data = None
        self.scaler = StandardScaler()
        self.label_encoders = {}
        
        # Create output directory if it doesn't exist
        if not os.path.exists(output_dir):
            os.makedirs(output_dir)
    
    def load_data(self):
        """Load the dataset from CSV file."""
        print("Loading dataset...")
        self.original_data = pd.read_csv(self.data_path)
        print(f"Dataset loaded successfully! Shape: {self.original_data.shape}")
        print(f"\nColumns: {list(self.original_data.columns)}")
        return self
    
    def explore_data(self):
        """Perform initial data exploration."""
        print("\n" + "="*80)
        print("DATA EXPLORATION")
        print("="*80)
        
        print("\nFirst few rows:")
        print(self.original_data.head())
        
        print("\nDataset Info:")
        print(self.original_data.info())
        
        print("\nBasic Statistics:")
        print(self.original_data.describe())
        
        print("\nMissing Values:")
        missing = self.original_data.isnull().sum()
        if missing.sum() > 0:
            print(missing[missing > 0])
        else:
            print("No missing values found!")
        
        print("\nTarget Variable Distribution (Addiction_Level):")
        print(self.original_data['Addiction_Level'].describe())
        print(f"\nUnique values count: {self.original_data['Addiction_Level'].nunique()}")
        
        return self
    
    def visualize_before_preprocessing(self):
        """Generate visualizations before preprocessing."""
        print("\n" + "="*80)
        print("GENERATING VISUALIZATIONS - BEFORE PREPROCESSING")
        print("="*80)
        
        # 1. Distribution of numerical features (Histograms)
        print("\n1. Creating histograms for numerical features...")
        numerical_cols = self.original_data.select_dtypes(include=[np.number]).columns.tolist()
        # Remove ID from numerical columns
        numerical_cols = [col for col in numerical_cols if col != 'ID']
        
        n_cols = 4
        n_rows = (len(numerical_cols) + n_cols - 1) // n_cols
        
        fig, axes = plt.subplots(n_rows, n_cols, figsize=(20, n_rows * 4))
        axes = axes.flatten() if n_rows > 1 else [axes] if n_cols == 1 else axes
        
        for idx, col in enumerate(numerical_cols):
            axes[idx].hist(self.original_data[col].dropna(), bins=30, edgecolor='black', alpha=0.7)
            axes[idx].set_title(f'Distribution of {col}', fontsize=10)
            axes[idx].set_xlabel(col, fontsize=9)
            axes[idx].set_ylabel('Frequency', fontsize=9)
        
        # Hide extra subplots
        for idx in range(len(numerical_cols), len(axes)):
            axes[idx].axis('off')
        
        plt.tight_layout()
        plt.savefig(os.path.join(self.output_dir, 'before_histograms.png'), dpi=300, bbox_inches='tight')
        plt.close()
        print(f"   Saved: {os.path.join(self.output_dir, 'before_histograms.png')}")
        
        # 2. Boxplots to detect outliers
        print("\n2. Creating boxplots for outlier detection...")
        fig, axes = plt.subplots(n_rows, n_cols, figsize=(20, n_rows * 4))
        axes = axes.flatten() if n_rows > 1 else [axes] if n_cols == 1 else axes
        
        for idx, col in enumerate(numerical_cols):
            axes[idx].boxplot(self.original_data[col].dropna(), vert=True)
            axes[idx].set_title(f'Boxplot of {col}', fontsize=10)
            axes[idx].set_ylabel(col, fontsize=9)
        
        # Hide extra subplots
        for idx in range(len(numerical_cols), len(axes)):
            axes[idx].axis('off')
        
        plt.tight_layout()
        plt.savefig(os.path.join(self.output_dir, 'before_boxplots.png'), dpi=300, bbox_inches='tight')
        plt.close()
        print(f"   Saved: {os.path.join(self.output_dir, 'before_boxplots.png')}")
        
        # 3. Correlation heatmap
        print("\n3. Creating correlation heatmap...")
        correlation_matrix = self.original_data[numerical_cols].corr()
        
        plt.figure(figsize=(16, 14))
        sns.heatmap(correlation_matrix, annot=True, fmt='.2f', cmap='coolwarm', 
                    center=0, square=True, linewidths=1, cbar_kws={"shrink": 0.8})
        plt.title('Correlation Heatmap - Before Preprocessing', fontsize=16, pad=20)
        plt.tight_layout()
        plt.savefig(os.path.join(self.output_dir, 'before_correlation_heatmap.png'), dpi=300, bbox_inches='tight')
        plt.close()
        print(f"   Saved: {os.path.join(self.output_dir, 'before_correlation_heatmap.png')}")
        
        # 4. Target variable distribution
        print("\n4. Creating target variable distribution plot...")
        fig, axes = plt.subplots(1, 2, figsize=(14, 5))
        
        # Histogram
        axes[0].hist(self.original_data['Addiction_Level'], bins=30, edgecolor='black', alpha=0.7, color='steelblue')
        axes[0].set_title('Addiction Level Distribution', fontsize=12)
        axes[0].set_xlabel('Addiction Level', fontsize=10)
        axes[0].set_ylabel('Frequency', fontsize=10)
        
        # Box plot
        axes[1].boxplot(self.original_data['Addiction_Level'], vert=True)
        axes[1].set_title('Addiction Level Boxplot', fontsize=12)
        axes[1].set_ylabel('Addiction Level', fontsize=10)
        
        plt.tight_layout()
        plt.savefig(os.path.join(self.output_dir, 'before_target_distribution.png'), dpi=300, bbox_inches='tight')
        plt.close()
        print(f"   Saved: {os.path.join(self.output_dir, 'before_target_distribution.png')}")
        
        return self
    
    def handle_missing_values(self):
        """Handle missing values in the dataset."""
        print("\n" + "="*80)
        print("HANDLING MISSING VALUES")
        print("="*80)
        
        # Create a copy for processing
        self.processed_data = self.original_data.copy()
        
        # Check for missing values
        missing_counts = self.processed_data.isnull().sum()
        missing_percentage = (missing_counts / len(self.processed_data)) * 100
        
        if missing_counts.sum() > 0:
            print("\nMissing values found:")
            for col in missing_counts[missing_counts > 0].index:
                print(f"  {col}: {missing_counts[col]} ({missing_percentage[col]:.2f}%)")
            
            # Handle numerical missing values with median
            numerical_cols = self.processed_data.select_dtypes(include=[np.number]).columns
            for col in numerical_cols:
                if self.processed_data[col].isnull().sum() > 0:
                    median_value = self.processed_data[col].median()
                    self.processed_data[col].fillna(median_value, inplace=True)
                    print(f"  Filled {col} with median: {median_value:.2f}")
            
            # Handle categorical missing values with mode
            categorical_cols = self.processed_data.select_dtypes(include=['object']).columns
            for col in categorical_cols:
                if self.processed_data[col].isnull().sum() > 0:
                    mode_value = self.processed_data[col].mode()[0]
                    self.processed_data[col].fillna(mode_value, inplace=True)
                    print(f"  Filled {col} with mode: {mode_value}")
        else:
            print("No missing values to handle!")
        
        return self
    
    def encode_categorical_features(self):
        """Encode categorical features using Label Encoding."""
        print("\n" + "="*80)
        print("ENCODING CATEGORICAL FEATURES")
        print("="*80)
        
        # Drop ID and Name columns as they are not useful for prediction
        if 'ID' in self.processed_data.columns:
            self.processed_data.drop('ID', axis=1, inplace=True)
            print("Dropped 'ID' column")
        
        if 'Name' in self.processed_data.columns:
            self.processed_data.drop('Name', axis=1, inplace=True)
            print("Dropped 'Name' column")
        
        # Identify categorical columns
        categorical_cols = self.processed_data.select_dtypes(include=['object']).columns.tolist()
        
        print(f"\nCategorical columns to encode: {categorical_cols}")
        
        # Encode each categorical column
        for col in categorical_cols:
            le = LabelEncoder()
            self.processed_data[col] = le.fit_transform(self.processed_data[col].astype(str))
            self.label_encoders[col] = le
            print(f"  Encoded '{col}': {len(le.classes_)} unique categories")
        
        return self
    
    def create_addiction_classes(self):
        """
        Create classification labels from Addiction_Level.
        We'll create 3 classes: Low, Medium, High addiction.
        """
        print("\n" + "="*80)
        print("CREATING ADDICTION CLASSES")
        print("="*80)
        
        # Check if Addiction_Level is already categorical or continuous
        addiction_values = self.processed_data['Addiction_Level'].unique()
        print(f"Unique Addiction_Level values: {len(addiction_values)}")
        print(f"Range: [{self.processed_data['Addiction_Level'].min()}, {self.processed_data['Addiction_Level'].max()}]")
        
        # Create binned classes based on percentiles
        # Low: 0-33rd percentile, Medium: 33-66th, High: 66-100th
        low_threshold = self.processed_data['Addiction_Level'].quantile(0.33)
        medium_threshold = self.processed_data['Addiction_Level'].quantile(0.66)
        
        def classify_addiction(value):
            if value <= low_threshold:
                return 0  # Low
            elif value <= medium_threshold:
                return 1  # Medium
            else:
                return 2  # High
        
        self.processed_data['Addiction_Class'] = self.processed_data['Addiction_Level'].apply(classify_addiction)
        
        print(f"\nAddiction classes created:")
        print(f"  Low (0): Addiction_Level <= {low_threshold:.2f}")
        print(f"  Medium (1): {low_threshold:.2f} < Addiction_Level <= {medium_threshold:.2f}")
        print(f"  High (2): Addiction_Level > {medium_threshold:.2f}")
        
        print(f"\nClass distribution:")
        print(self.processed_data['Addiction_Class'].value_counts().sort_index())
        
        return self
    
    def scale_features(self):
        """Scale numerical features using StandardScaler."""
        print("\n" + "="*80)
        print("SCALING FEATURES")
        print("="*80)
        
        # Separate features and target
        # Keep the original Addiction_Level and the new Addiction_Class
        target_cols = ['Addiction_Level', 'Addiction_Class']
        feature_cols = [col for col in self.processed_data.columns if col not in target_cols]
        
        # Scale features
        self.processed_data[feature_cols] = self.scaler.fit_transform(self.processed_data[feature_cols])
        
        print(f"Scaled {len(feature_cols)} features using StandardScaler")
        print(f"Features: {feature_cols[:5]}... (and {len(feature_cols)-5} more)")
        
        return self
    
    def visualize_after_preprocessing(self):
        """Generate visualizations after preprocessing."""
        print("\n" + "="*80)
        print("GENERATING VISUALIZATIONS - AFTER PREPROCESSING")
        print("="*80)
        
        # Get feature columns (excluding target)
        target_cols = ['Addiction_Level', 'Addiction_Class']
        feature_cols = [col for col in self.processed_data.columns if col not in target_cols]
        
        # 1. Distribution of scaled features (Histograms)
        print("\n1. Creating histograms for scaled features...")
        n_cols = 4
        n_rows = (len(feature_cols) + n_cols - 1) // n_cols
        
        fig, axes = plt.subplots(n_rows, n_cols, figsize=(20, n_rows * 4))
        axes = axes.flatten() if n_rows > 1 else [axes] if n_cols == 1 else axes
        
        for idx, col in enumerate(feature_cols):
            axes[idx].hist(self.processed_data[col], bins=30, edgecolor='black', alpha=0.7)
            axes[idx].set_title(f'Distribution of {col} (Scaled)', fontsize=10)
            axes[idx].set_xlabel(col, fontsize=9)
            axes[idx].set_ylabel('Frequency', fontsize=9)
        
        # Hide extra subplots
        for idx in range(len(feature_cols), len(axes)):
            axes[idx].axis('off')
        
        plt.tight_layout()
        plt.savefig(os.path.join(self.output_dir, 'after_histograms.png'), dpi=300, bbox_inches='tight')
        plt.close()
        print(f"   Saved: {os.path.join(self.output_dir, 'after_histograms.png')}")
        
        # 2. Boxplots after scaling
        print("\n2. Creating boxplots for scaled features...")
        fig, axes = plt.subplots(n_rows, n_cols, figsize=(20, n_rows * 4))
        axes = axes.flatten() if n_rows > 1 else [axes] if n_cols == 1 else axes
        
        for idx, col in enumerate(feature_cols):
            axes[idx].boxplot(self.processed_data[col], vert=True)
            axes[idx].set_title(f'Boxplot of {col} (Scaled)', fontsize=10)
            axes[idx].set_ylabel(col, fontsize=9)
        
        # Hide extra subplots
        for idx in range(len(feature_cols), len(axes)):
            axes[idx].axis('off')
        
        plt.tight_layout()
        plt.savefig(os.path.join(self.output_dir, 'after_boxplots.png'), dpi=300, bbox_inches='tight')
        plt.close()
        print(f"   Saved: {os.path.join(self.output_dir, 'after_boxplots.png')}")
        
        # 3. Correlation heatmap after preprocessing
        print("\n3. Creating correlation heatmap...")
        correlation_matrix = self.processed_data[feature_cols].corr()
        
        plt.figure(figsize=(16, 14))
        sns.heatmap(correlation_matrix, annot=True, fmt='.2f', cmap='coolwarm', 
                    center=0, square=True, linewidths=1, cbar_kws={"shrink": 0.8})
        plt.title('Correlation Heatmap - After Preprocessing', fontsize=16, pad=20)
        plt.tight_layout()
        plt.savefig(os.path.join(self.output_dir, 'after_correlation_heatmap.png'), dpi=300, bbox_inches='tight')
        plt.close()
        print(f"   Saved: {os.path.join(self.output_dir, 'after_correlation_heatmap.png')}")
        
        # 4. PCA Projection
        print("\n4. Creating PCA projection...")
        pca_2d = PCA(n_components=2)
        pca_3d = PCA(n_components=3)
        
        # 2D PCA
        X_pca_2d = pca_2d.fit_transform(self.processed_data[feature_cols])
        
        # 3D PCA
        X_pca_3d = pca_3d.fit_transform(self.processed_data[feature_cols])
        
        # Plot 2D and 3D PCA
        fig = plt.figure(figsize=(18, 6))
        
        # 2D PCA scatter plot
        ax1 = fig.add_subplot(131)
        scatter1 = ax1.scatter(X_pca_2d[:, 0], X_pca_2d[:, 1], 
                              c=self.processed_data['Addiction_Class'], 
                              cmap='viridis', alpha=0.6, edgecolors='k', linewidth=0.5)
        ax1.set_xlabel(f'PC1 ({pca_2d.explained_variance_ratio_[0]*100:.1f}%)')
        ax1.set_ylabel(f'PC2 ({pca_2d.explained_variance_ratio_[1]*100:.1f}%)')
        ax1.set_title('PCA Projection (2D)')
        plt.colorbar(scatter1, ax=ax1, label='Addiction Class')
        
        # 3D PCA scatter plot
        ax2 = fig.add_subplot(132, projection='3d')
        scatter2 = ax2.scatter(X_pca_3d[:, 0], X_pca_3d[:, 1], X_pca_3d[:, 2],
                              c=self.processed_data['Addiction_Class'], 
                              cmap='viridis', alpha=0.6, edgecolors='k', linewidth=0.5)
        ax2.set_xlabel(f'PC1 ({pca_3d.explained_variance_ratio_[0]*100:.1f}%)')
        ax2.set_ylabel(f'PC2 ({pca_3d.explained_variance_ratio_[1]*100:.1f}%)')
        ax2.set_zlabel(f'PC3 ({pca_3d.explained_variance_ratio_[2]*100:.1f}%)')
        ax2.set_title('PCA Projection (3D)')
        plt.colorbar(scatter2, ax=ax2, label='Addiction Class')
        
        # Explained variance plot
        ax3 = fig.add_subplot(133)
        pca_full = PCA()
        pca_full.fit(self.processed_data[feature_cols])
        cumsum_variance = np.cumsum(pca_full.explained_variance_ratio_)
        
        ax3.plot(range(1, len(cumsum_variance) + 1), cumsum_variance, 'bo-', linewidth=2)
        ax3.axhline(y=0.95, color='r', linestyle='--', label='95% Variance')
        ax3.set_xlabel('Number of Components')
        ax3.set_ylabel('Cumulative Explained Variance')
        ax3.set_title('PCA - Explained Variance')
        ax3.grid(True, alpha=0.3)
        ax3.legend()
        
        plt.tight_layout()
        plt.savefig(os.path.join(self.output_dir, 'pca_projection.png'), dpi=300, bbox_inches='tight')
        plt.close()
        print(f"   Saved: {os.path.join(self.output_dir, 'pca_projection.png')}")
        
        # 5. Class distribution visualization
        print("\n5. Creating class distribution plot...")
        fig, axes = plt.subplots(1, 2, figsize=(14, 5))
        
        # Count plot
        class_counts = self.processed_data['Addiction_Class'].value_counts().sort_index()
        
        # Create dynamic colors and labels based on actual classes present
        class_names = {0: 'Low (0)', 1: 'Medium (1)', 2: 'High (2)'}
        class_colors = {0: 'green', 1: 'orange', 2: 'red'}
        
        present_labels = [class_names[idx] for idx in class_counts.index]
        present_colors = [class_colors[idx] for idx in class_counts.index]
        
        axes[0].bar(class_counts.index, class_counts.values, color=present_colors, alpha=0.7, edgecolor='black')
        axes[0].set_xlabel('Addiction Class')
        axes[0].set_ylabel('Count')
        axes[0].set_title('Class Distribution')
        axes[0].set_xticks(class_counts.index)
        axes[0].set_xticklabels(present_labels)
        
        # Add count labels on bars
        for i, (idx, v) in enumerate(zip(class_counts.index, class_counts.values)):
            axes[0].text(idx, v + 10, str(v), ha='center', va='bottom', fontweight='bold')
        
        # Pie chart
        axes[1].pie(class_counts.values, labels=present_labels, 
                   autopct='%1.1f%%', colors=present_colors, startangle=90)
        axes[1].set_title('Class Distribution (Percentage)')
        
        plt.tight_layout()
        plt.savefig(os.path.join(self.output_dir, 'class_distribution.png'), dpi=300, bbox_inches='tight')
        plt.close()
        print(f"   Saved: {os.path.join(self.output_dir, 'class_distribution.png')}")
        
        return self
    
    def save_preprocessed_data(self, output_path='preprocessed_data.csv'):
        """Save the preprocessed data to a CSV file."""
        print("\n" + "="*80)
        print("SAVING PREPROCESSED DATA")
        print("="*80)
        
        self.processed_data.to_csv(output_path, index=False)
        print(f"Preprocessed data saved to: {output_path}")
        print(f"Shape: {self.processed_data.shape}")
        print(f"Columns: {list(self.processed_data.columns)}")
        
        return self
    
    def run_pipeline(self, output_path='preprocessed_data.csv'):
        """
        Run the complete preprocessing pipeline.
        
        Parameters:
        -----------
        output_path : str
            Path to save the preprocessed data
        """
        print("\n" + "="*80)
        print("STARTING PREPROCESSING PIPELINE")
        print("="*80)
        
        (self.load_data()
             .explore_data()
             .visualize_before_preprocessing()
             .handle_missing_values()
             .encode_categorical_features()
             .create_addiction_classes()
             .scale_features()
             .visualize_after_preprocessing()
             .save_preprocessed_data(output_path))
        
        print("\n" + "="*80)
        print("PREPROCESSING PIPELINE COMPLETED SUCCESSFULLY!")
        print("="*80)
        print(f"\nPreprocessed data saved to: {output_path}")
        print(f"Visualizations saved to: {self.output_dir}/")
        
        return self


def main():
    """Main function to run the preprocessing script."""
    # Configuration
    DATA_PATH = 'teen_phone_addiction_dataset.csv'
    OUTPUT_DATA_PATH = 'preprocessed_data.csv'
    VISUALIZATION_DIR = 'visualizations'
    
    # Run preprocessing pipeline
    preprocessor = DataPreprocessor(
        data_path=DATA_PATH,
        output_dir=VISUALIZATION_DIR
    )
    
    preprocessor.run_pipeline(output_path=OUTPUT_DATA_PATH)
    
    print("\nPreprocessing complete!")
    print(f" Next step: Run 'python ml_classification.py' to train models")


if __name__ == "__main__":
    main()
