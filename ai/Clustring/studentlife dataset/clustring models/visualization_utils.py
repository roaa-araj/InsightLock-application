"""
Advanced Visualization Utilities for Clustering Analysis
Provides comprehensive visualization capabilities for clustering results
"""

import matplotlib.pyplot as plt
import seaborn as sns
import pandas as pd
import numpy as np
from sklearn.decomposition import PCA
from sklearn.manifold import TSNE
import plotly.express as px
import plotly.graph_objects as go
from plotly.subplots import make_subplots
import plotly.offline as pyo
from typing import Dict, List, Tuple, Optional, Any
import warnings
warnings.filterwarnings('ignore')

# Set style
plt.style.use('seaborn-v0_8')
sns.set_palette("husl")


class ClusteringVisualizer:
    """
    Comprehensive visualization class for clustering analysis
    """
    
    def __init__(self, figsize: Tuple[int, int] = (12, 8), dpi: int = 300):
        """
        Initialize visualizer
        
        Args:
            figsize: Default figure size
            dpi: Default DPI for saving figures
        """
        self.figsize = figsize
        self.dpi = dpi
        self.colors = plt.cm.Set3(np.linspace(0, 1, 12))
    
    def plot_data_overview(self, data: pd.DataFrame, save_path: str = None) -> None:
        """
        Create comprehensive data overview plots
        
        Args:
            data: Input dataframe
            save_path: Path to save the plot
        """
        fig, axes = plt.subplots(2, 3, figsize=(18, 12))
        
        # Distribution of features (sample of 6 features)
        numeric_cols = data.select_dtypes(include=[np.number]).columns[:6]
        
        for i, col in enumerate(numeric_cols):
            row, col_idx = divmod(i, 3)
            axes[row, col_idx].hist(data[col].dropna(), bins=30, alpha=0.7, color=self.colors[i])
            axes[row, col_idx].set_title(f'Distribution of {col}')
            axes[row, col_idx].set_xlabel(col)
            axes[row, col_idx].set_ylabel('Frequency')
        
        plt.tight_layout()
        if save_path:
            plt.savefig(save_path, dpi=self.dpi, bbox_inches='tight')
        plt.show()
    
    def plot_correlation_heatmap(self, data: pd.DataFrame, 
                               threshold: float = 0.5,
                               save_path: str = None) -> None:
        """
        Plot correlation heatmap of features
        
        Args:
            data: Input dataframe
            threshold: Correlation threshold for highlighting
            save_path: Path to save the plot
        """
        # Calculate correlation matrix
        corr_matrix = data.corr()
        
        # Create mask for upper triangle
        mask = np.triu(np.ones_like(corr_matrix, dtype=bool))
        
        # Set up the matplotlib figure
        fig, ax = plt.subplots(figsize=(12, 10))
        
        # Generate heatmap
        sns.heatmap(corr_matrix, mask=mask, annot=False, cmap='coolwarm', 
                   vmax=1, vmin=-1, center=0, square=True, linewidths=0.5,
                   cbar_kws={"shrink": .8}, ax=ax)
        
        ax.set_title('Feature Correlation Heatmap', fontsize=16, fontweight='bold')
        
        if save_path:
            plt.savefig(save_path, dpi=self.dpi, bbox_inches='tight')
        plt.show()
        
        # Print highly correlated pairs
        high_corr_pairs = []
        for i in range(len(corr_matrix.columns)):
            for j in range(i+1, len(corr_matrix.columns)):
                corr_val = corr_matrix.iloc[i, j]
                if abs(corr_val) > threshold:
                    high_corr_pairs.append((corr_matrix.columns[i], 
                                          corr_matrix.columns[j], 
                                          corr_val))
        
        if high_corr_pairs:
            print(f"\nHighly correlated feature pairs (|correlation| > {threshold}):")
            for feat1, feat2, corr in sorted(high_corr_pairs, key=lambda x: abs(x[2]), reverse=True):
                print(f"{feat1} - {feat2}: {corr:.3f}")
    
    def plot_clustering_results_2d(self, data: pd.DataFrame, 
                                 predictions: Dict[str, np.ndarray],
                                 reduction_method: str = 'pca',
                                 save_path: str = None) -> None:
        """
        Plot 2D visualization of clustering results using dimensionality reduction
        
        Args:
            data: Original data
            predictions: Dictionary of clustering predictions
            reduction_method: Method for dimensionality reduction ('pca' or 'tsne')
            save_path: Path to save the plot
        """
        # Apply dimensionality reduction
        if reduction_method == 'pca':
            reducer = PCA(n_components=2, random_state=42)
            reduced_data = reducer.fit_transform(data)
            x_label = f'PC1 ({reducer.explained_variance_ratio_[0]:.2%} var)'
            y_label = f'PC2 ({reducer.explained_variance_ratio_[1]:.2%} var)'
        elif reduction_method == 'tsne':
            reducer = TSNE(n_components=2, random_state=42, perplexity=30)
            reduced_data = reducer.fit_transform(data)
            x_label = 't-SNE 1'
            y_label = 't-SNE 2'
        else:
            raise ValueError("reduction_method must be 'pca' or 'tsne'")
        
        # Create subplots
        n_models = len(predictions)
        cols = 2
        rows = (n_models + 1) // cols
        
        fig, axes = plt.subplots(rows, cols, figsize=(15, 6*rows))
        if n_models == 1:
            axes = [axes]
        else:
            axes = axes.flatten()
        
        for i, (model_name, labels) in enumerate(predictions.items()):
            ax = axes[i]
            
            # Handle DBSCAN noise points
            if model_name == 'dbscan':
                # Plot noise points
                noise_mask = labels == -1
                if noise_mask.any():
                    ax.scatter(reduced_data[noise_mask, 0], reduced_data[noise_mask, 1], 
                             c='black', marker='x', s=50, alpha=0.6, label='Noise')
                
                # Plot clusters
                cluster_mask = labels != -1
                if cluster_mask.any():
                    unique_labels = np.unique(labels[cluster_mask])
                    colors = plt.cm.tab10(np.linspace(0, 1, len(unique_labels)))
                    for label, color in zip(unique_labels, colors):
                        mask = labels == label
                        ax.scatter(reduced_data[mask, 0], reduced_data[mask, 1], 
                                 c=[color], alpha=0.6, s=50, label=f'Cluster {label}')
            else:
                # Regular clustering visualization
                unique_labels = np.unique(labels)
                colors = plt.cm.tab10(np.linspace(0, 1, len(unique_labels)))
                for label, color in zip(unique_labels, colors):
                    mask = labels == label
                    ax.scatter(reduced_data[mask, 0], reduced_data[mask, 1], 
                             c=[color], alpha=0.6, s=50, label=f'Cluster {label}')
            
            ax.set_title(f'{model_name.upper()} Clustering', fontsize=14, fontweight='bold')
            ax.set_xlabel(x_label)
            ax.set_ylabel(y_label)
            ax.legend(bbox_to_anchor=(1.05, 1), loc='upper left')
        
        # Remove extra subplots
        for i in range(n_models, len(axes)):
            fig.delaxes(axes[i])
        
        plt.tight_layout()
        if save_path:
            plt.savefig(save_path, dpi=self.dpi, bbox_inches='tight')
        plt.show()
    
    def plot_cluster_characteristics(self, data: pd.DataFrame, 
                                   predictions: Dict[str, np.ndarray],
                                   top_features: int = 10,
                                   save_path: str = None) -> None:
        """
        Plot cluster characteristics using feature means
        
        Args:
            data: Original data
            predictions: Dictionary of clustering predictions
            top_features: Number of top features to display
            save_path: Path to save the plot
        """
        n_models = len(predictions)
        fig, axes = plt.subplots(n_models, 1, figsize=(15, 5*n_models))
        
        if n_models == 1:
            axes = [axes]
        
        for i, (model_name, labels) in enumerate(predictions.items()):
            ax = axes[i]
            
            # Calculate cluster means
            cluster_means = []
            cluster_labels = []
            
            unique_labels = np.unique(labels)
            for label in unique_labels:
                if model_name == 'dbscan' and label == -1:
                    continue  # Skip noise points
                
                mask = labels == label
                if mask.sum() > 0:
                    cluster_mean = data[mask].mean()
                    cluster_means.append(cluster_mean)
                    cluster_labels.append(f'Cluster {label}')
            
            if not cluster_means:
                ax.text(0.5, 0.5, 'No valid clusters found', 
                       ha='center', va='center', transform=ax.transAxes)
                continue
            
            # Convert to DataFrame
            cluster_df = pd.DataFrame(cluster_means, index=cluster_labels)
            
            # Select top features by variance across clusters
            feature_variance = cluster_df.var(axis=0)
            top_feature_names = feature_variance.nlargest(top_features).index
            
            # Plot heatmap
            sns.heatmap(cluster_df[top_feature_names].T, annot=True, fmt='.2f', 
                       cmap='RdYlBu_r', ax=ax, cbar_kws={'shrink': 0.8})
            
            ax.set_title(f'{model_name.upper()} - Cluster Characteristics (Top {top_features} Features)', 
                        fontsize=14, fontweight='bold')
            ax.set_xlabel('Clusters')
            ax.set_ylabel('Features')
        
        plt.tight_layout()
        if save_path:
            plt.savefig(save_path, dpi=self.dpi, bbox_inches='tight')
        plt.show()
    
    def plot_cluster_sizes(self, predictions: Dict[str, np.ndarray], 
                          save_path: str = None) -> None:
        """
        Plot cluster size distributions
        
        Args:
            predictions: Dictionary of clustering predictions
            save_path: Path to save the plot
        """
        n_models = len(predictions)
        fig, axes = plt.subplots(1, n_models, figsize=(5*n_models, 6))
        
        if n_models == 1:
            axes = [axes]
        
        for i, (model_name, labels) in enumerate(predictions.items()):
            ax = axes[i]
            
            # Count cluster sizes
            unique_labels, counts = np.unique(labels, return_counts=True)
            
            # Create labels for plotting
            plot_labels = []
            plot_counts = []
            colors = []
            
            for label, count in zip(unique_labels, counts):
                if model_name == 'dbscan' and label == -1:
                    plot_labels.append('Noise')
                    colors.append('red')
                else:
                    plot_labels.append(f'Cluster {label}')
                    colors.append(self.colors[label % len(self.colors)])
                plot_counts.append(count)
            
            # Create bar plot
            bars = ax.bar(plot_labels, plot_counts, color=colors, alpha=0.7)
            
            # Add value labels on bars
            for bar, count in zip(bars, plot_counts):
                height = bar.get_height()
                ax.text(bar.get_x() + bar.get_width()/2., height + max(plot_counts)*0.01,
                       str(count), ha='center', va='bottom', fontweight='bold')
            
            ax.set_title(f'{model_name.upper()} - Cluster Sizes', 
                        fontsize=14, fontweight='bold')
            ax.set_ylabel('Number of Points')
            ax.tick_params(axis='x', rotation=45)
        
        plt.tight_layout()
        if save_path:
            plt.savefig(save_path, dpi=self.dpi, bbox_inches='tight')
        plt.show()
    
    def plot_metrics_comparison(self, metrics: Dict[str, Dict[str, float]], 
                              save_path: str = None) -> None:
        """
        Plot comparison of clustering metrics
        
        Args:
            metrics: Dictionary of metrics for each model
            save_path: Path to save the plot
        """
        # Extract metrics for plotting
        models = list(metrics.keys())
        silhouette_scores = []
        davies_bouldin_scores = []
        calinski_harabasz_scores = []
        
        for model in models:
            sil = metrics[model].get('silhouette_score', -1)
            db = metrics[model].get('davies_bouldin_score', float('inf'))
            ch = metrics[model].get('calinski_harabasz_score', 0)
            
            silhouette_scores.append(sil if sil != -1 else 0)
            davies_bouldin_scores.append(db if db != float('inf') else 0)
            calinski_harabasz_scores.append(ch)
        
        # Create subplots
        fig, (ax1, ax2, ax3) = plt.subplots(1, 3, figsize=(18, 6))
        
        # Silhouette Score (higher is better)
        bars1 = ax1.bar(models, silhouette_scores, color=['skyblue', 'lightgreen', 'salmon', 'gold'])
        ax1.set_title('Silhouette Score\n(Higher is Better)', fontsize=12, fontweight='bold')
        ax1.set_ylabel('Score')
        ax1.set_ylim(0, max(silhouette_scores) * 1.1 if max(silhouette_scores) > 0 else 1)
        
        for bar, score in zip(bars1, silhouette_scores):
            if score > 0:
                ax1.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 0.01, 
                        f'{score:.3f}', ha='center', va='bottom', fontweight='bold')
        
        # Davies-Bouldin Score (lower is better)
        valid_db_scores = [s for s in davies_bouldin_scores if s > 0]
        if valid_db_scores:
            bars2 = ax2.bar(models, davies_bouldin_scores, color=['skyblue', 'lightgreen', 'salmon', 'gold'])
            ax2.set_title('Davies-Bouldin Score\n(Lower is Better)', fontsize=12, fontweight='bold')
            ax2.set_ylabel('Score')
            
            for bar, score in zip(bars2, davies_bouldin_scores):
                if score > 0:
                    ax2.text(bar.get_x() + bar.get_width()/2, bar.get_height() + max(valid_db_scores)*0.01, 
                            f'{score:.3f}', ha='center', va='bottom', fontweight='bold')
        else:
            ax2.text(0.5, 0.5, 'No valid DB scores', ha='center', va='center', transform=ax2.transAxes)
        
        # Calinski-Harabasz Score (higher is better)
        if max(calinski_harabasz_scores) > 0:
            bars3 = ax3.bar(models, calinski_harabasz_scores, color=['skyblue', 'lightgreen', 'salmon', 'gold'])
            ax3.set_title('Calinski-Harabasz Score\n(Higher is Better)', fontsize=12, fontweight='bold')
            ax3.set_ylabel('Score')
            
            for bar, score in zip(bars3, calinski_harabasz_scores):
                if score > 0:
                    ax3.text(bar.get_x() + bar.get_width()/2, bar.get_height() + max(calinski_harabasz_scores)*0.01, 
                            f'{score:.0f}', ha='center', va='bottom', fontweight='bold')
        else:
            ax3.text(0.5, 0.5, 'No valid CH scores', ha='center', va='center', transform=ax3.transAxes)
        
        # Rotate x-axis labels
        for ax in [ax1, ax2, ax3]:
            ax.tick_params(axis='x', rotation=45)
        
        plt.tight_layout()
        if save_path:
            plt.savefig(save_path, dpi=self.dpi, bbox_inches='tight')
        plt.show()
    
    def plot_elbow_analysis(self, data: pd.DataFrame, 
                          max_clusters: int = 15,
                          save_path: str = None) -> None:
        """
        Plot elbow analysis for optimal cluster selection
        
        Args:
            data: Input data for clustering
            max_clusters: Maximum number of clusters to test
            save_path: Path to save the plot
        """
        from sklearn.cluster import KMeans
        from sklearn.mixture import GaussianMixture
        from sklearn.metrics import silhouette_score
        
        k_range = range(2, max_clusters + 1)
        
        # K-Means analysis
        kmeans_inertias = []
        kmeans_silhouettes = []
        
        for k in k_range:
            kmeans = KMeans(n_clusters=k, random_state=42, n_init=10)
            kmeans.fit(data)
            kmeans_inertias.append(kmeans.inertia_)
            silhouette_avg = silhouette_score(data, kmeans.labels_)
            kmeans_silhouettes.append(silhouette_avg)
        
        # GMM analysis
        gmm_bics = []
        gmm_aics = []
        
        for k in k_range:
            gmm = GaussianMixture(n_components=k, random_state=42)
            gmm.fit(data)
            gmm_bics.append(gmm.bic(data))
            gmm_aics.append(gmm.aic(data))
        
        # Create plots
        fig, ((ax1, ax2), (ax3, ax4)) = plt.subplots(2, 2, figsize=(15, 10))
        
        # K-Means Inertia
        ax1.plot(k_range, kmeans_inertias, 'bo-', linewidth=2, markersize=8)
        ax1.set_title('K-Means Elbow Analysis', fontsize=14, fontweight='bold')
        ax1.set_xlabel('Number of Clusters (k)')
        ax1.set_ylabel('Inertia (Within-cluster sum of squares)')
        ax1.grid(True, alpha=0.3)
        
        # K-Means Silhouette
        ax2.plot(k_range, kmeans_silhouettes, 'go-', linewidth=2, markersize=8)
        ax2.set_title('K-Means Silhouette Analysis', fontsize=14, fontweight='bold')
        ax2.set_xlabel('Number of Clusters (k)')
        ax2.set_ylabel('Average Silhouette Score')
        ax2.grid(True, alpha=0.3)
        
        # Mark best silhouette score
        best_k_sil = k_range[np.argmax(kmeans_silhouettes)]
        ax2.axvline(x=best_k_sil, color='red', linestyle='--', alpha=0.7, 
                   label=f'Best k={best_k_sil}')
        ax2.legend()
        
        # GMM BIC
        ax3.plot(k_range, gmm_bics, 'ro-', linewidth=2, markersize=8)
        ax3.set_title('GMM Model Selection (BIC)', fontsize=14, fontweight='bold')
        ax3.set_xlabel('Number of Components (k)')
        ax3.set_ylabel('BIC Score')
        ax3.grid(True, alpha=0.3)
        
        # Mark best BIC score
        best_k_bic = k_range[np.argmin(gmm_bics)]
        ax3.axvline(x=best_k_bic, color='red', linestyle='--', alpha=0.7, 
                   label=f'Best k={best_k_bic}')
        ax3.legend()
        
        # GMM AIC
        ax4.plot(k_range, gmm_aics, 'mo-', linewidth=2, markersize=8)
        ax4.set_title('GMM Model Selection (AIC)', fontsize=14, fontweight='bold')
        ax4.set_xlabel('Number of Components (k)')
        ax4.set_ylabel('AIC Score')
        ax4.grid(True, alpha=0.3)
        
        # Mark best AIC score
        best_k_aic = k_range[np.argmin(gmm_aics)]
        ax4.axvline(x=best_k_aic, color='red', linestyle='--', alpha=0.7, 
                   label=f'Best k={best_k_aic}')
        ax4.legend()
        
        plt.tight_layout()
        if save_path:
            plt.savefig(save_path, dpi=self.dpi, bbox_inches='tight')
        plt.show()
        
        # Print recommendations
        print("Optimal Cluster Recommendations:")
        print(f"K-Means (Silhouette): k = {best_k_sil}")
        print(f"GMM (BIC): k = {best_k_bic}")
        print(f"GMM (AIC): k = {best_k_aic}")
    
    def create_interactive_plot(self, data: pd.DataFrame, 
                              predictions: Dict[str, np.ndarray],
                              save_path: str = None) -> None:
        """
        Create interactive plot using Plotly
        
        Args:
            data: Original data
            predictions: Dictionary of clustering predictions
            save_path: Path to save HTML file
        """
        # Apply PCA for 2D visualization
        pca = PCA(n_components=2, random_state=42)
        pca_data = pca.fit_transform(data)
        
        # Create subplot figure
        n_models = len(predictions)
        cols = 2
        rows = (n_models + 1) // cols
        
        subplot_titles = [f'{model.upper()} Clustering' for model in predictions.keys()]
        fig = make_subplots(
            rows=rows, cols=cols,
            subplot_titles=subplot_titles,
            specs=[[{"type": "scatter"}] * cols for _ in range(rows)]
        )
        
        for i, (model_name, labels) in enumerate(predictions.items()):
            row = (i // cols) + 1
            col = (i % cols) + 1
            
            unique_labels = np.unique(labels)
            
            for label in unique_labels:
                mask = labels == label
                
                if model_name == 'dbscan' and label == -1:
                    # Noise points
                    fig.add_trace(
                        go.Scatter(
                            x=pca_data[mask, 0],
                            y=pca_data[mask, 1],
                            mode='markers',
                            marker=dict(symbol='x', size=8, color='black'),
                            name=f'{model_name}_noise',
                            showlegend=True
                        ),
                        row=row, col=col
                    )
                else:
                    # Regular clusters
                    fig.add_trace(
                        go.Scatter(
                            x=pca_data[mask, 0],
                            y=pca_data[mask, 1],
                            mode='markers',
                            marker=dict(size=6),
                            name=f'{model_name}_cluster_{label}',
                            showlegend=True
                        ),
                        row=row, col=col
                    )
        
        # Update layout
        fig.update_layout(
            title="Interactive Clustering Results Visualization",
            height=300 * rows,
            showlegend=True
        )
        
        # Update axes labels
        for i in range(1, rows + 1):
            for j in range(1, cols + 1):
                fig.update_xaxes(title_text="First Principal Component", row=i, col=j)
                fig.update_yaxes(title_text="Second Principal Component", row=i, col=j)
        
        if save_path:
            pyo.plot(fig, filename=save_path, auto_open=False)
        
        fig.show()


# Utility functions for quick visualization
def quick_cluster_visualization(data: pd.DataFrame, 
                              predictions: Dict[str, np.ndarray],
                              save_dir: str = None) -> None:
    """
    Quick visualization function that creates all standard plots
    
    Args:
        data: Original data
        predictions: Dictionary of clustering predictions
        save_dir: Directory to save plots
    """
    visualizer = ClusteringVisualizer()
    
    print("Creating clustering visualizations...")
    
    # Main clustering results
    save_path = f"{save_dir}/clustering_results_2d.png" if save_dir else None
    visualizer.plot_clustering_results_2d(data, predictions, 'pca', save_path)
    
    # Cluster sizes
    save_path = f"{save_dir}/cluster_sizes.png" if save_dir else None
    visualizer.plot_cluster_sizes(predictions, save_path)
    
    # Correlation heatmap
    save_path = f"{save_dir}/correlation_heatmap.png" if save_dir else None
    visualizer.plot_correlation_heatmap(data, save_path=save_path)
    
    print("All visualizations created successfully!")


if __name__ == "__main__":
    # Example usage would go here
    print("Clustering visualization utilities loaded successfully!")