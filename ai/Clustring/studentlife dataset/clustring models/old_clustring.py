#!/usr/bin/env python3

import os
import sys
import json
import numpy as np
import pandas as pd
from datetime import datetime
from collections import Counter

from sklearn.cluster import KMeans, AgglomerativeClustering, DBSCAN
from sklearn.mixture import GaussianMixture
from sklearn.metrics import (
    silhouette_score,
    davies_bouldin_score,
    calinski_harabasz_score
)

class ClusteringClass:

    def __init__(self, data_path, results_dir="clustering_results"):
        self.data_path = data_path
        self.results_dir = results_dir
        self.data = None

        os.makedirs(self.results_dir, exist_ok=True)

    # def load_data(self):
    #     print("Loading dataset...")
    #     self.data = pd.read_csv(self.data_path)

    #     # Remove non-numeric columns
    #     self.data = self.data.select_dtypes(include=[np.number])

    #     print(f"Data shape: {self.data.shape}")
    #     return self.data

    def run_kmeans(self, n_clusters=3):
        print("\nRunning KMeans...")
        model = KMeans(n_clusters=n_clusters, random_state=42, n_init=20)
        labels = model.fit_predict(self.data)

        return self.evaluate("KMeans", labels)

    def run_hierarchical(self, n_clusters=3):
        print("\nRunning Agglomerative Clustering...")
        model = AgglomerativeClustering(n_clusters=n_clusters)
        labels = model.fit_predict(self.data)

        return self.evaluate("Hierarchical", labels)

    def run_dbscan(self, eps=0.5, min_samples=5):
        print("\nRunning DBSCAN...")
        model = DBSCAN(eps=eps, min_samples=min_samples)
        labels = model.fit_predict(self.data)

        return self.evaluate("DBSCAN", labels)

    def run_gmm(self, n_clusters=3):
        print("\nRunning Gaussian Mixture...")
        model = GaussianMixture(n_components=n_clusters, random_state=42)
        labels = model.fit_predict(self.data)

        return self.evaluate("GaussianMixture", labels)

    def evaluate(self, model_name, labels):

        unique_labels = set(labels)

        # Remove noise for DBSCAN
        if -1 in unique_labels:
            mask = labels != -1
            clean_data = self.data[mask]
            clean_labels = labels[mask]
        else:
            clean_data = self.data
            clean_labels = labels

        if len(set(clean_labels)) < 2:
            print("Invalid clustering result.")
            return None

        silhouette = silhouette_score(clean_data, clean_labels)
        davies = davies_bouldin_score(clean_data, clean_labels)
        calinski = calinski_harabasz_score(clean_data, clean_labels)

        cluster_counts = Counter(clean_labels)


        # Convert numpy int keys to Python int
        cluster_sizes = {int(k): int(v) for k, v in cluster_counts.items()}


        result = {
            "model": model_name,
            "silhouette": float(silhouette),
            "davies_bouldin": float(davies),
            "calinski_harabasz": float(calinski),
            "n_clusters": len(cluster_counts),
            "cluster_sizes": cluster_sizes
        }

        print("\n=== Result ===")
        print(json.dumps(result, indent=4))

        self.save_result(result)

        return result

    def save_result(self, result):
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        file_path = f"{self.results_dir}/{result['model']}_{timestamp}.json"

        with open(file_path, "w") as f:
            json.dump(result, f, indent=4)

        print(f"Results saved to {file_path}")

    def load_data(self):
        print("Loading dataset...")
        self.data = pd.read_csv(self.data_path)

        # Keep only numeric columns
        self.data = self.data.select_dtypes(include=[np.number])

        print(f"Data shape: {self.data.shape}")

        # 🔎 Check for missing values
        print("\nChecking for missing values...\n")

        total_nan = self.data.isna().sum().sum()
        total_null = self.data.isnull().sum().sum()
        total_inf = np.isinf(self.data).sum().sum()

        print("Total NaN values:", total_nan)
        print("Total NULL values:", total_null)
        print("Total Infinite values:", total_inf)

        print("\nNaN count per column:")
        print(self.data.isna().sum())

        self.data.replace([np.inf, -np.inf], np.nan, inplace=True)

        # Fill NaN values (optional: can use median instead of 0)
        self.data.fillna(0, inplace=True)

        # Safe log transformation for specific columns
        for col in ['total_unlocks', 'estimated_screen_time', 'long_lock_periods']:
            if col in self.data.columns:
                # Clip negative values to 0 to avoid NaN in log1p
                safe_col = self.data[col].clip(lower=0)
                self.data[f'{col}_log'] = np.log1p(safe_col)

        # ✅ Verify no NaN remains after preprocessing
        print("\nPost-processing NaN count per column:")
        print(self.data.isna().sum())


        return self.data


def main():

    if not os.path.exists("build_dataset_preprocessing_feature_eng\studentlife_clean2.csv"):
        print("Dataset not found.")
        sys.exit(1)

    clustering = ClusteringClass("build_dataset_preprocessing_feature_eng\studentlife_clean2.csv")
    clustering.load_data()

    # Run clustering models
    clustering.run_kmeans(n_clusters=3)
    clustering.run_hierarchical(n_clusters=3)
    clustering.run_gmm(n_clusters=3)
    clustering.run_dbscan(eps=0.5, min_samples=5)


if __name__ == "__main__":
    main()