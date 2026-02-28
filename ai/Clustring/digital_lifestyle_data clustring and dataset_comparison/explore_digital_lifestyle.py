#!/usr/bin/env python3
"""
Digital Lifestyle Dataset Explorer
Loads and explores the tarekmasryo/digital-lifestyle-benchmark-dataset from Hugging Face
"""

import pandas as pd
import numpy as np
from datasets import load_dataset
import warnings
warnings.filterwarnings('ignore')

def explore_digital_lifestyle_dataset():
    """Explore the digital lifestyle benchmark dataset"""
    
    print("🚀 Digital Lifestyle Dataset Explorer")
    print("=" * 60)
    
    try:
        # Load dataset from Hugging Face
        print("📥 Loading dataset from Hugging Face...")
        print("   Dataset: tarekmasryo/digital-lifestyle-benchmark-dataset")
        
        dataset = load_dataset("tarekmasryo/digital-lifestyle-benchmark-dataset")
        
        print(f"✅ Dataset loaded successfully!")
        print(f"   Available splits: {list(dataset.keys())}")
        
        # Explore each split
        for split_name, split_data in dataset.items():
            print(f"\\n📊 Split: {split_name}")
            print(f"   Number of samples: {len(split_data)}")
            print(f"   Features: {split_data.features}")
            
            # Convert to DataFrame for easier exploration
            df = split_data.to_pandas()
            
            print(f"\\n   DataFrame shape: {df.shape}")
            print(f"   Column names: {list(df.columns)}")
            
            # Display basic info
            print(f"\\n   Data types:")
            for col, dtype in df.dtypes.items():
                print(f"      {col}: {dtype}")
            
            # Show first few rows
            print(f"\\n   First 3 rows:")
            print(df.head(3))
            
            # Basic statistics for numeric columns
            numeric_cols = df.select_dtypes(include=[np.number]).columns
            if len(numeric_cols) > 0:
                print(f"\\n   Numeric columns summary:")
                print(df[numeric_cols].describe())
            
            # Check for missing values
            missing_data = df.isnull().sum()
            if missing_data.sum() > 0:
                print(f"\\n   Missing values:")
                for col, missing_count in missing_data[missing_data > 0].items():
                    print(f"      {col}: {missing_count} ({missing_count/len(df)*100:.2f}%)")
            else:
                print(f"\\n   ✅ No missing values found")
        
        return dataset
        
    except Exception as e:
        print(f"❌ Error loading dataset: {e}")
        print("   Trying alternative loading methods...")
        
        try:
            # Try loading specific configuration if exists
            dataset = load_dataset("tarekmasryo/digital-lifestyle-benchmark-dataset", split="train")
            df = dataset.to_pandas()
            
            print(f"✅ Dataset loaded as single split!")
            print(f"   Shape: {df.shape}")
            print(f"   Columns: {list(df.columns)}")
            print(f"\\n   First few rows:")
            print(df.head())
            
            return {"train": dataset}
            
        except Exception as e2:
            print(f"❌ Failed with alternative method: {e2}")
            return None

def save_dataset_for_clustering(dataset, output_file="digital_lifestyle_data.csv"):
    """Save the dataset in a format suitable for clustering analysis"""
    
    if dataset is None:
        print("❌ No dataset to save")
        return None
    
    try:
        # Get the main split (usually 'train' or the first available)
        if isinstance(dataset, dict):
            main_split = list(dataset.values())[0]
        else:
            main_split = dataset
        
        # Convert to DataFrame
        df = main_split.to_pandas() if hasattr(main_split, 'to_pandas') else pd.DataFrame(main_split)
        
        # Save to CSV
        df.to_csv(output_file, index=False)
        print(f"💾 Dataset saved to: {output_file}")
        print(f"   Shape: {df.shape}")
        
        # Display feature analysis
        print(f"\\n📊 Feature Analysis:")
        
        # Identify feature types
        numeric_features = df.select_dtypes(include=[np.number]).columns.tolist()
        categorical_features = df.select_dtypes(include=['object', 'category']).columns.tolist()
        
        print(f"   Numeric features ({len(numeric_features)}): {numeric_features}")
        print(f"   Categorical features ({len(categorical_features)}): {categorical_features}")
        
        # Check data quality
        print(f"\\n🔍 Data Quality Check:")
        print(f"   Total rows: {len(df)}")
        print(f"   Complete cases: {df.dropna().shape[0]} ({df.dropna().shape[0]/len(df)*100:.1f}%)")
        
        if len(numeric_features) > 0:
            print(f"   Numeric features stats:")
            stats = df[numeric_features].describe()
            print(f"      Mean range: {stats.loc['mean'].min():.2f} to {stats.loc['mean'].max():.2f}")
            print(f"      Std range: {stats.loc['std'].min():.2f} to {stats.loc['std'].max():.2f}")
        
        return df
        
    except Exception as e:
        print(f"❌ Error saving dataset: {e}")
        return None

if __name__ == "__main__":
    # Explore the dataset
    dataset = explore_digital_lifestyle_dataset()
    
    if dataset:
        # Save for clustering analysis
        print("\\n" + "=" * 60)
        print("💾 PREPARING DATASET FOR CLUSTERING")
        print("=" * 60)
        
        df = save_dataset_for_clustering(dataset, "digital_lifestyle_data.csv")
        
        if df is not None:
            print(f"\\n✅ Digital Lifestyle dataset ready for clustering analysis!")
            print(f"   File: digital_lifestyle_data.csv")
            print(f"   Shape: {df.shape}")
            print(f"   Ready to compare with StudentLife dataset results")
        
    else:
        print("\\n❌ Dataset exploration failed. Please check the dataset name or try manual download.")