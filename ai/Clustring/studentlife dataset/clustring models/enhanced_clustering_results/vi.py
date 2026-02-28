#!/usr/bin/env python3
"""
Visualization Module for Preprocessed StudentLife Data
Generates publication-ready figures for clustering reports.
"""

import os
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.decomposition import PCA


class ClusteringVisualizer:
    
    def __init__(self, data_path, output_dir="visualization_results"):
        self.data_path = data_path
        self.output_dir = output_dir
        self.data = None
        
        os.makedirs(self.output_dir, exist_ok=True)
    
    def load_data(self):
        """Load preprocessed dataset"""
        self.data = pd.read_csv(self.data_path)
        print(f"✅ Data loaded: {self.data.shape}")
        return self.data
    
    def generate_histograms(self):
        """Generate feature distribution histograms"""
        plt.figure(figsize=(14,10))
        self.data.hist(bins=30, figsize=(14,10))
        plt.tight_layout()
        path = os.path.join(self.output_dir, "01_feature_distributions.png")
        plt.savefig(path, dpi=300)
        plt.close()
        print(f"📊 Saved: {path}")
    
    def generate_boxplots(self):
        """Generate boxplots for all features"""
        plt.figure(figsize=(14,6))
        sns.boxplot(data=self.data)
        plt.xticks(rotation=45)
        plt.tight_layout()
        path = os.path.join(self.output_dir, "02_feature_boxplots.png")
        plt.savefig(path, dpi=300)
        plt.close()
        print(f"📦 Saved: {path}")
    
    def generate_correlation_heatmap(self):
        """Generate correlation matrix heatmap"""
        plt.figure(figsize=(12,10))
        corr = self.data.corr()
        sns.heatmap(corr, cmap="coolwarm", center=0)
        plt.title("Feature Correlation Heatmap")
        plt.tight_layout()
        path = os.path.join(self.output_dir, "03_correlation_heatmap.png")
        plt.savefig(path, dpi=300)
        plt.close()
        print(f"🔥 Saved: {path}")
    
    def generate_pca_projection(self):
        """Generate 2D PCA projection"""
        pca = PCA(n_components=2)
        pca_data = pca.fit_transform(self.data)
        
        plt.figure(figsize=(8,6))
        plt.scatter(pca_data[:,0], pca_data[:,1], alpha=0.6)
        plt.xlabel("PC1")
        plt.ylabel("PC2")
        plt.title("PCA Projection of Preprocessed Data")
        plt.tight_layout()
        
        path = os.path.join(self.output_dir, "04_pca_projection.png")
        plt.savefig(path, dpi=300)
        plt.close()
        print(f"📈 Saved: {path}")
    
    def generate_pca_with_clusters(self, labels):
        """Generate PCA projection colored by cluster labels"""
        pca = PCA(n_components=2)
        pca_data = pca.fit_transform(self.data)
        
        plt.figure(figsize=(8,6))
        scatter = plt.scatter(
            pca_data[:,0],
            pca_data[:,1],
            c=labels,
            cmap="viridis",
            alpha=0.7
        )
        plt.xlabel("PC1")
        plt.ylabel("PC2")
        plt.title("Cluster Visualization (PCA Projection)")
        plt.colorbar(scatter, label="Cluster")
        plt.tight_layout()
        
        path = os.path.join(self.output_dir, "05_pca_clusters.png")
        plt.savefig(path, dpi=300)
        plt.close()
        print(f"🎯 Saved: {path}")
    
    def generate_cluster_feature_comparison(self, labels):
        """Generate cluster mean comparison bar chart"""
        df_clustered = self.data.copy()
        df_clustered["Cluster"] = labels
        
        cluster_means = df_clustered.groupby("Cluster").mean()
        
        cluster_means.T.plot(kind="bar", figsize=(14,7))
        plt.title("Feature Means per Cluster")
        plt.xticks(rotation=45)
        plt.tight_layout()
        
        path = os.path.join(self.output_dir, "06_cluster_feature_means.png")
        plt.savefig(path, dpi=300)
        plt.close()
        print(f"📊 Saved: {path}")
    
    def generate_all(self, labels=None):
        """Generate all visualizations"""
        self.generate_histograms()
        self.generate_boxplots()
        self.generate_correlation_heatmap()
        self.generate_pca_projection()
        
        if labels is not None:
            self.generate_pca_with_clusters(labels)
            self.generate_cluster_feature_comparison(labels)
        
        print("\n✅ All figures generated successfully!")

import argparse
from sklearn.cluster import KMeans


def main():
    parser = argparse.ArgumentParser(
        description="Generate visualizations for preprocessed clustering data"
    )
    parser.add_argument(
        "--data",
        type=str,
        required=True,
        help="Path to preprocessed CSV file"
    )
    parser.add_argument(
        "--clusters",
        type=int,
        default=None,
        help="Optional: number of clusters to generate cluster-based plots"
    )

    args = parser.parse_args()

    # Initialize visualizer
    visualizer = ClusteringVisualizer(args.data)
    data = visualizer.load_data()

    labels = None

    # If user wants cluster visualization
    if args.clusters is not None:
        print(f"🔍 Generating cluster labels using KMeans (k={args.clusters})")
        model = KMeans(n_clusters=args.clusters, random_state=42)
        labels = model.fit_predict(data)

    # Generate all figures
    visualizer.generate_all(labels)


if __name__ == "__main__":
    main()
