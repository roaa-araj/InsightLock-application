#!/usr/bin/env python3
"""
Digital Lifestyle Clustering Analysis
Performs comprehensive clustering analysis on the digital lifestyle dataset
and compares results with StudentLife dataset
"""

import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.preprocessing import RobustScaler, StandardScaler, LabelEncoder
from sklearn.cluster import KMeans, AgglomerativeClustering, DBSCAN, SpectralClustering
from sklearn.mixture import GaussianMixture
from sklearn.metrics import silhouette_score, davies_bouldin_score, calinski_harabasz_score
from sklearn.decomposition import PCA
from sklearn.feature_selection import SelectKBest, f_classif, VarianceThreshold
from sklearn.neighbors import NearestNeighbors
import joblib
import json
from datetime import datetime
import warnings
warnings.filterwarnings('ignore')

class DigitalLifestyleClusteringAnalyzer:
    """Comprehensive clustering analysis for digital lifestyle dataset"""
    
    def __init__(self, csv_file):
        self.csv_file = csv_file
        self.data = None
        self.processed_data = None
        self.clustering_results = {}
        
    def load_and_preprocess_data(self):
        """Load and preprocess the digital lifestyle dataset"""
        
        print("📊 Loading Digital Lifestyle Dataset...")
        self.data = pd.read_csv(self.csv_file)
        print(f"   Dataset shape: {self.data.shape}")
        
        print("\\n🔧 Preprocessing Data...")
        
        # Remove ID column
        if 'id' in self.data.columns:
            self.data = self.data.drop('id', axis=1)
        
        # Separate features by type
        numeric_features = self.data.select_dtypes(include=[np.number]).columns.tolist()
        categorical_features = self.data.select_dtypes(include=['object', 'category']).columns.tolist()
        
        print(f"   Numeric features: {len(numeric_features)}")
        print(f"   Categorical features: {len(categorical_features)}")
        
        # Process categorical features (label encoding for clustering)
        processed_data = self.data.copy()
        
        for col in categorical_features:
            le = LabelEncoder()
            processed_data[col] = le.fit_transform(processed_data[col].astype(str))
            
        # Feature engineering - create behavioral composite scores
        processed_data = self._create_behavioral_features(processed_data)
        
        # Remove highly correlated features
        processed_data = self._remove_correlated_features(processed_data)
        
        self.processed_data = processed_data
        
        print(f"   Final feature count: {processed_data.shape[1]}")
        print(f"   Final dataset shape: {processed_data.shape}")

        self.plot_dataset_overview(
            self.data,
           "Raw dataset (before preprocessing)",
            1500,
            "resultDigitalData/plots/01_raw_dataset_overview.png"
        )
        
        # After preprocessing
        self.plot_dataset_overview(
            self.processed_data,
            "Processed & scaled dataset (after feature engineering)",
            1500,
           "resultDigitalData/plots/02_processed_dataset_overview.png"
        )
        
        return processed_data
    
    def _create_behavioral_features(self, data):
        """Create meaningful behavioral composite features"""
        
        print("   🎯 Creating behavioral composite features...")
        
        enhanced_data = data.copy()
        
        # Digital behavior composite scores
        if all(col in data.columns for col in ['device_hours_per_day', 'phone_unlocks', 'notifications_per_day']):
            enhanced_data['digital_engagement'] = (
                data['device_hours_per_day'] * 0.4 + 
                (data['phone_unlocks'] / data['phone_unlocks'].max()) * 100 * 0.3 +
                (data['notifications_per_day'] / data['notifications_per_day'].max()) * 100 * 0.3
            )
        
        # Social media intensity
        if 'social_media_mins' in data.columns:
            enhanced_data['social_media_hours'] = data['social_media_mins'] / 60
            enhanced_data['social_media_intensity'] = data['social_media_mins'] / (data['device_hours_per_day'] * 60 + 1e-8)
        
        # Study productivity ratio
        if all(col in data.columns for col in ['study_mins', 'device_hours_per_day']):
            enhanced_data['study_hours'] = data['study_mins'] / 60
            enhanced_data['study_device_ratio'] = data['study_mins'] / (data['device_hours_per_day'] * 60 + 1e-8)
        
        # Wellbeing composite score
        if all(col in data.columns for col in ['sleep_quality', 'happiness_score', 'anxiety_score', 'stress_level']):
            enhanced_data['wellbeing_score'] = (
                data['sleep_quality'] * 0.25 +
                data['happiness_score'] * 0.25 +
                (100 - data['anxiety_score']) * 0.25 +  # Invert anxiety (lower is better)
                (100 - data['stress_level']) * 0.25     # Invert stress
            )
        
        # Physical-digital balance
        if all(col in data.columns for col in ['physical_activity_days', 'device_hours_per_day']):
            enhanced_data['physical_digital_balance'] = data['physical_activity_days'] / (data['device_hours_per_day'] + 1)
        
        # Sleep-device interaction
        if all(col in data.columns for col in ['sleep_hours', 'device_hours_per_day']):
            enhanced_data['sleep_device_ratio'] = data['sleep_hours'] / (data['device_hours_per_day'] + 1)
        
        # Risk indicators
        if 'high_risk_flag' in data.columns:
            enhanced_data['risk_level'] = data['high_risk_flag']
        
        print(f"      Added {enhanced_data.shape[1] - data.shape[1]} behavioral features")
        
        return enhanced_data
    
    def _remove_correlated_features(self, data, threshold=0.95):
        """Remove highly correlated features"""
        
        print(f"   🔍 Removing features with correlation > {threshold}...")
        
        # Calculate correlation matrix
        corr_matrix = data.corr().abs()
        
        # Find highly correlated pairs
        upper_tri = corr_matrix.where(
            np.triu(np.ones(corr_matrix.shape), k=1).astype(bool)
        )
        
        # Find features to drop
        to_drop = [column for column in upper_tri.columns if any(upper_tri[column] > threshold)]
        
        print(f"      Removing {len(to_drop)} highly correlated features: {to_drop}")
        
        return data.drop(columns=to_drop)
    
    def prepare_clustering_data(self, scaling_method='robust'):
        """Prepare data for clustering with scaling and optional dimensionality reduction"""
        
        print(f"\\n🎯 Preparing Data for Clustering (scaling: {scaling_method})...")
        
        if scaling_method == 'robust':
            scaler = RobustScaler()
        else:
            scaler = StandardScaler()
        
        scaled_data = pd.DataFrame(
            scaler.fit_transform(self.processed_data),
            columns=self.processed_data.columns,
            index=self.processed_data.index
        )
        
        print(f"   Scaled data shape: {scaled_data.shape}")
        
        # Optional PCA for visualization and comparison
        pca = PCA(n_components=0.95, random_state=42)
        pca_data = pca.fit_transform(scaled_data)
        
        print(f"   PCA components: {pca_data.shape[1]} (explaining {pca.explained_variance_ratio_.sum():.1%} variance)")
        
        return scaled_data, pca_data, pca
    
    def perform_comprehensive_clustering(self):
        """Perform clustering with multiple algorithms and compare results"""
        
        print("\\n🚀 Comprehensive Clustering Analysis")
        print("=" * 60)
        
        # Prepare data
        scaled_data, pca_data, pca = self.prepare_clustering_data()
        
        results = {}
        
        # Test with both original features and PCA
        datasets = {
            'original_features': scaled_data,
            'pca_features': pd.DataFrame(pca_data, columns=[f'PC{i+1}' for i in range(pca_data.shape[1])])
        }
        
        for data_type, data in datasets.items():
            
            print(f"\\n📊 Clustering Analysis: {data_type.upper()}")
            print("-" * 50)
            
            data_results = {}
            
            # 1. K-Means Clustering
            print("\\n🔵 K-Means Clustering")
            kmeans_results = self._test_kmeans(data)
            data_results['kmeans'] = kmeans_results
            
            # 2. Hierarchical Clustering  
            print("\\n🔶 Hierarchical Clustering")
            hierarchical_results = self._test_hierarchical(data)
            data_results['hierarchical'] = hierarchical_results
            
            # 3. DBSCAN Clustering
            print("\\n🟣 DBSCAN Clustering")
            dbscan_results = self._test_dbscan(data)
            data_results['dbscan'] = dbscan_results
            
            # 4. Gaussian Mixture Models
            print("\\n🟡 Gaussian Mixture Models")
            gmm_results = self._test_gmm(data)
            data_results['gmm'] = gmm_results
            
            results[data_type] = data_results
        
        self.clustering_results = results
        
        # Find and display best results
        self._display_best_results()
        
        return results
    
    def _find_optimal_k(self, data, max_k=10):
        """Find optimal number of clusters using silhouette analysis"""
        
        silhouette_scores = []
        k_range = range(2, min(max_k + 1, len(data)//10))
        
        for k in k_range:
            kmeans = KMeans(n_clusters=k, random_state=42, n_init=10)
            labels = kmeans.fit_predict(data)
            score = silhouette_score(data, labels)
            silhouette_scores.append(score)
        
        optimal_k = list(k_range)[np.argmax(silhouette_scores)]
        return optimal_k, silhouette_scores
    
    def _test_kmeans(self, data):
        """Test K-Means clustering with different parameters"""
        
        results = {}
        
        # Find optimal K
        optimal_k, sil_scores = self._find_optimal_k(data)
        
        # Test different K values around optimal
        k_values = [optimal_k-1, optimal_k, optimal_k+1]
        k_values = [k for k in k_values if k >= 2]
        
        for k in k_values:
            for init in ['k-means++', 'random']:
                try:
                    kmeans = KMeans(n_clusters=k, init=init, n_init=20, random_state=42)
                    labels = kmeans.fit_predict(data)
                    
                    if len(set(labels)) > 1:  # Valid clustering
                        sil_score = silhouette_score(data, labels)
                        db_score = davies_bouldin_score(data, labels)
                        ch_score = calinski_harabasz_score(data, labels)
                        
                        key = f"kmeans_k{k}_{init}"
                        results[key] = {
                            'algorithm': 'K-Means',
                            'n_clusters': k,
                            'init': init,
                            'silhouette_score': sil_score,
                            'davies_bouldin_score': db_score,
                            'calinski_harabasz_score': ch_score,
                            'labels': labels
                        }
                        
                        print(f"      K={k}, init={init}: sil={sil_score:.4f}")
                        
                except Exception as e:
                    continue
        
        return results
    
    def _test_hierarchical(self, data):
        """Test Hierarchical clustering with different linkage methods"""
        
        results = {}
        
        # Limit data size for hierarchical clustering if too large
        if len(data) > 1000:
            sample_idx = np.random.choice(len(data), size=1000, replace=False)
            sample_data = data.iloc[sample_idx]
        else:
            sample_data = data
            sample_idx = data.index
        
        optimal_k, _ = self._find_optimal_k(sample_data)
        
        for linkage in ['ward', 'complete', 'average']:
            try:
                hierarchical = AgglomerativeClustering(n_clusters=optimal_k, linkage=linkage)
                sample_labels = hierarchical.fit_predict(sample_data)
                
                if len(set(sample_labels)) > 1:
                    sil_score = silhouette_score(sample_data, sample_labels)
                    db_score = davies_bouldin_score(sample_data, sample_labels)
                    ch_score = calinski_harabasz_score(sample_data, sample_labels)
                    
                    # Create full labels array
                    labels = np.full(len(data), -1)
                    labels[sample_idx] = sample_labels
                    
                    key = f"hierarchical_{linkage}"
                    results[key] = {
                        'algorithm': 'Hierarchical',
                        'n_clusters': optimal_k,
                        'linkage': linkage,
                        'silhouette_score': sil_score,
                        'davies_bouldin_score': db_score,
                        'calinski_harabasz_score': ch_score,
                        'labels': labels,
                        'sample_size': len(sample_data)
                    }
                    
                    print(f"      {linkage}: sil={sil_score:.4f} (n={len(sample_data)})")
                    
            except Exception as e:
                continue
        
        return results
    
    def _test_dbscan(self, data):
        """Test DBSCAN with automatic parameter tuning"""
        
        results = {}
        
        try:
            # Find optimal eps using k-distance
            k = min(10, len(data)//100)
            if k < 2:
                k = 2
                
            nbrs = NearestNeighbors(n_neighbors=k).fit(data)
            distances, _ = nbrs.kneighbors(data)
            distances = np.sort(distances[:, k-1], axis=0)
            
            # Find elbow point for eps
            eps_candidates = np.percentile(distances, [75, 80, 85, 90, 95])
            
            for eps in eps_candidates:
                for min_samples in [k, k*2]:
                    try:
                        dbscan = DBSCAN(eps=eps, min_samples=min_samples)
                        labels = dbscan.fit_predict(data)
                        
                        n_clusters = len(set(labels)) - (1 if -1 in labels else 0)
                        n_noise = list(labels).count(-1)
                        
                        if n_clusters >= 2 and n_noise < len(data) * 0.5:  # Valid clustering
                            # Calculate metrics only for non-noise points
                            non_noise_idx = labels != -1
                            if np.sum(non_noise_idx) > 10:
                                sil_score = silhouette_score(data[non_noise_idx], labels[non_noise_idx])
                                db_score = davies_bouldin_score(data[non_noise_idx], labels[non_noise_idx])
                                ch_score = calinski_harabasz_score(data[non_noise_idx], labels[non_noise_idx])
                                
                                key = f"dbscan_eps{eps:.3f}_min{min_samples}"
                                results[key] = {
                                    'algorithm': 'DBSCAN',
                                    'n_clusters': n_clusters,
                                    'eps': eps,
                                    'min_samples': min_samples,
                                    'silhouette_score': sil_score,
                                    'davies_bouldin_score': db_score,
                                    'calinski_harabasz_score': ch_score,
                                    'n_noise': n_noise,
                                    'noise_ratio': n_noise / len(data),
                                    'labels': labels
                                }
                                
                                print(f"      eps={eps:.3f}, min_samples={min_samples}: {n_clusters} clusters, sil={sil_score:.4f}")
                                
                    except Exception as e:
                        continue
        
        except Exception as e:
            print(f"      DBSCAN failed: {e}")
        
        return results
    
    def _test_gmm(self, data):
        """Test Gaussian Mixture Models with different parameters"""
        
        results = {}
        
        optimal_k, _ = self._find_optimal_k(data)
        
        # Test different numbers of components
        n_components_range = [optimal_k-1, optimal_k, optimal_k+1]
        n_components_range = [n for n in n_components_range if n >= 2]
        
        for n_components in n_components_range:
            for covariance_type in ['full', 'diag']:
                try:
                    gmm = GaussianMixture(
                        n_components=n_components,
                        covariance_type=covariance_type,
                        random_state=42,
                        max_iter=200
                    )
                    gmm.fit(data)
                    labels = gmm.predict(data)
                    
                    if len(set(labels)) > 1:
                        sil_score = silhouette_score(data, labels)
                        db_score = davies_bouldin_score(data, labels)
                        ch_score = calinski_harabasz_score(data, labels)
                        aic = gmm.aic(data)
                        bic = gmm.bic(data)
                        
                        key = f"gmm_{covariance_type}_{n_components}"
                        results[key] = {
                            'algorithm': 'GMM',
                            'n_clusters': n_components,
                            'covariance_type': covariance_type,
                            'silhouette_score': sil_score,
                            'davies_bouldin_score': db_score,
                            'calinski_harabasz_score': ch_score,
                            'aic': aic,
                            'bic': bic,
                            'labels': labels
                        }
                        
                        print(f"      {covariance_type}, n={n_components}: sil={sil_score:.4f}")
                        
                except Exception as e:
                    continue
        
        return results
    
    def _display_best_results(self):
        """Display the best clustering results across all methods"""
        
        print("\\n" + "=" * 60)
        print("🏆 BEST CLUSTERING RESULTS")
        print("=" * 60)
        
        all_results = []
        
        for data_type, data_results in self.clustering_results.items():
            for algorithm_type, algorithm_results in data_results.items():
                for config_name, metrics in algorithm_results.items():
                    result_entry = {
                        'data_type': data_type,
                        'algorithm': algorithm_type,
                        'config': config_name,
                        'silhouette_score': metrics.get('silhouette_score', -1)
                    }
                    result_entry.update(metrics)
                    all_results.append(result_entry)
        
        # Sort by silhouette score
        all_results.sort(key=lambda x: x['silhouette_score'], reverse=True)
        
        print(f"\\n📊 Top 10 Configurations:")
        print(f"{'Rank':<5} {'Data Type':<20} {'Algorithm':<15} {'Silhouette':<12} {'Davies-B':<10} {'Clusters'}")
        print("-" * 80)
        
        for i, result in enumerate(all_results[:10]):
            print(f"{i+1:<5} "
                  f"{result['data_type']:<20} "
                  f"{result['algorithm']:<15} "
                  f"{result['silhouette_score']:<12.4f} "
                  f"{result.get('davies_bouldin_score', -1):<10.4f} "
                  f"{result.get('n_clusters', 'N/A')}")
        
        # Best result
        if all_results:
            best_result = all_results[0]
            print(f"\\n🏆 Best Overall Result:")
            print(f"   Data Type: {best_result['data_type']}")
            print(f"   Algorithm: {best_result['algorithm']}")
            print(f"   Configuration: {best_result['config']}")
            print(f"   Silhouette Score: {best_result['silhouette_score']:.4f}")
            print(f"   Davies-Bouldin Score: {best_result.get('davies_bouldin_score', 'N/A'):.4f}")
            print(f"   Number of Clusters: {best_result.get('n_clusters', 'N/A')}")
    
    def save_results(self, output_dir="digital_lifestyle_results"):
        """Save clustering results to files"""
        
        import os
        os.makedirs(output_dir, exist_ok=True)
        
        # Save results as JSON
        results_to_save = {}
        for data_type, data_results in self.clustering_results.items():
            results_to_save[data_type] = {}
            for algorithm_type, algorithm_results in data_results.items():
                results_to_save[data_type][algorithm_type] = {}
                for config_name, metrics in algorithm_results.items():
                    # Remove labels for JSON serialization
                    saveable_metrics = {k: v for k, v in metrics.items() if k != 'labels'}
                    results_to_save[data_type][algorithm_type][config_name] = saveable_metrics
        
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        results_file = f"{output_dir}/clustering_results_{timestamp}.json"
        
        with open(results_file, 'w') as f:
            json.dump(results_to_save, f, indent=2)
        
        print(f"\\n💾 Results saved to: {results_file}")
    
    def plot_dataset_overview(self, df, title, sample_size=1500, save_path=None):
        """Quick multi-panel overview: pairplot sample + boxplot + corr heatmap"""
        print(f"Generating overview: {title}")
        
        # Select only numeric columns for correlation & boxplot
        numeric_df = df.select_dtypes(include=[np.number])
        
        if numeric_df.empty:
            print(f"Warning: No numeric columns found in '{title}' → skipping corr & boxplot")
            numeric_df = pd.DataFrame()  # empty fallback
        
        if len(df) > sample_size:
            df_plot = df.sample(sample_size, random_state=42)
        else:
            df_plot = df.copy()
        
        fig = plt.figure(figsize=(18, 12))
        
        # 1. Pairplot on numeric sample only (safer & faster)
        ax1 = fig.add_subplot(2, 2, 1)
        if not numeric_df.empty:
            sns.pairplot(
                numeric_df.sample(min(500, len(numeric_df))),
                diag_kind='kde',
                plot_kws={'s':15, 'alpha':0.6}
            )
            plt.suptitle(f"Pairplot sample (numeric) – {title}", y=1.02, fontsize=14)
        else:
            plt.text(0.5, 0.5, "No numeric data for pairplot", ha='center', va='center')
        
        # 2. Boxplots — only numeric
        ax2 = fig.add_subplot(2, 2, 2)
        if not numeric_df.empty:
            sns.boxplot(data=numeric_df, orient='h', palette='Set2')
            plt.title("Boxplot – numeric features only")
        else:
            plt.text(0.5, 0.5, "No numeric features", ha='center', va='center')
        
        # 3. Correlation heatmap — only numeric
        ax3 = fig.add_subplot(2, 1, 2)
        if not numeric_df.empty and numeric_df.shape[1] >= 2:
            corr = numeric_df.corr().round(2)
            mask = np.triu(np.ones_like(corr, dtype=bool))
            sns.heatmap(
                corr, mask=mask, annot=True, fmt=".2f", cmap='coolwarm',
                vmin=-1, vmax=1, linewidths=0.4, cbar_kws={'shrink':0.7}
            )
            plt.title(f"Correlation Heatmap (numeric only) – {title}")
        else:
            plt.text(0.5, 0.5, "Not enough numeric columns for correlation", ha='center', va='center')
        
        plt.tight_layout()
        
        if save_path:
            plt.savefig(save_path, dpi=140, bbox_inches='tight')
            print(f"Saved: {save_path}")
        plt.show()
        plt.close(fig)
    def plot_silhouette_comparison(self, top_n=8, save_path="resultDigitalData/plots/silhouette_comparison.png"):
        import os
        os.makedirs(os.path.dirname(save_path), exist_ok=True)
        
        # Collect all valid results
        all_results = []
        for dt, res_dict in self.clustering_results.items():
            for algo, configs in res_dict.items():
                for cfg, m in configs.items():
                    sil = m.get('silhouette_score', -1)
                    if sil > -0.5:  # valid result
                        # Short, readable label
                        short_label = f"{algo} ({dt[-3:]}) k={m.get('n_clusters', '?')}"
                        all_results.append({
                            'label': short_label,
                            'silhouette': sil,
                            'algorithm': algo,
                            'n_clusters': m.get('n_clusters', '?')
                        })
        
        if not all_results:
            print("No valid silhouette scores found → skipping plot.")
            return
        
        # Create DataFrame **outside** the if-block
        df_plot = pd.DataFrame(all_results)
        
        # Sort and take top N
        df_plot = df_plot.sort_values('silhouette', ascending=False).head(top_n).reset_index(drop=True)
        
        # Color per algorithm
        unique_algos = df_plot['algorithm'].unique()
        colors = sns.color_palette("husl", len(unique_algos))
        algo_color_map = dict(zip(unique_algos, colors))
        
        # Plot
        plt.figure(figsize=(11, max(5, top_n * 0.45)))
        
        bars = plt.barh(
            y=range(len(df_plot)),
            width=df_plot['silhouette'],
            color=df_plot['algorithm'].map(algo_color_map),
            height=0.65,
            edgecolor='black',
            linewidth=0.6
        )
        
        # Add value + k labels on bars
        for i, bar in enumerate(bars):
            width = bar.get_width()
            text = f"{width:.3f} (k={df_plot.iloc[i]['n_clusters']})"
            plt.text(width + 0.005, bar.get_y() + bar.get_height()/2,
                    text, va='center', fontsize=9.5, fontweight='medium')
        
        # Axes & style
        plt.yticks(range(len(df_plot)), df_plot['label'], fontsize=10)
        plt.xlabel("Silhouette Score (higher = better)", fontsize=11)
        plt.title(f"Top {top_n} Clustering Configurations\nDigital Lifestyle Dataset", fontsize=13, pad=15)
        
        # Legend
        from matplotlib.patches import Patch
        legend_elements = [Patch(facecolor=color, label=algo) 
                        for algo, color in algo_color_map.items()]
        plt.legend(handles=legend_elements, title="Algorithm", 
                loc='upper left', bbox_to_anchor=(1.02, 1), fontsize=9)
        
        plt.grid(axis='x', alpha=0.25, linestyle='--')
        plt.tight_layout()
        
        plt.savefig(save_path, dpi=200, bbox_inches='tight')
        print(f"Silhouette comparison saved: {save_path}")
        plt.close()
    def plot_silhouette_lollipop(self, top_n=10, save_path="resultDigitalData/plots/silhouette_lollipop.png"):
        # Same data preparation as above...
        # (copy the df_plot creation code from previous function)
        
        plt.figure(figsize=(10, max(6, top_n * 0.5)))
        
        # Horizontal lines + dots
        plt.hlines(y=range(len(df_plot)), xmin=0, xmax=df_plot['silhouette'],
                color='gray', alpha=0.5, linewidth=1.5)
        plt.scatter(df_plot['silhouette'], range(len(df_plot)),
                    s=180, color='crimson', edgecolor='black', zorder=3)
        
        # Labels
        for i, row in df_plot.iterrows():
            plt.text(row['silhouette'] + 0.008, i,
                    f"{row['silhouette']:.3f} (k={row['n_clusters']})",
                    va='center', fontsize=10)
        
        plt.yticks(range(len(df_plot)), df_plot['label'])
        plt.xlabel("Silhouette Score")
        plt.title("Top Clustering Configurations – Lollipop View")
        plt.xlim(0, df_plot['silhouette'].max() * 1.15)
        plt.grid(axis='x', alpha=0.2)
        plt.tight_layout()
        
        plt.savefig(save_path, dpi=200, bbox_inches='tight')
        print(f"Lollipop chart saved: {save_path}")
        plt.close()

    def plot_clusters_2d(self, data, labels, method_name, n_clusters, score_text="", save_path=None):
        """PCA 2D scatter plot colored by cluster labels"""
        pca = PCA(n_components=2, random_state=42)
        data_2d = pca.fit_transform(data)
        
        explained = pca.explained_variance_ratio_.sum() * 100
        
        plt.figure(figsize=(10, 8))
        scatter = plt.scatter(data_2d[:,0], data_2d[:,1],
                              c=labels, cmap='tab10', s=45, alpha=0.8, edgecolor='white', linewidth=0.4)
        
        plt.colorbar(scatter, label='Cluster Label')
        plt.title(f"{method_name}\n{n_clusters} Clusters | {score_text}\nPCA explains {explained:.1f}% variance")
        plt.xlabel("Principal Component 1")
        plt.ylabel("Principal Component 2")
        plt.grid(True, alpha=0.3, linestyle='--')
        
        if save_path:
            plt.savefig(save_path, dpi=200, bbox_inches='tight')
            print(f"Clustering plot saved: {save_path}")
        
        # Comment out show() if running as script (to avoid blocking)
        # plt.show()
        plt.close()

    # ────────────────────────────────────────────────
#  Add this new method inside the class
# ────────────────────────────────────────────────

    def visualize_top_results(self, top_n=3, output_dir="resultDigitalData/plots"):
        """
        Visualize the top N clustering results (by silhouette score) in 2D PCA space.
        Saves plots to disk in the specified folder.
        """
        import os
        os.makedirs(output_dir, exist_ok=True)
        
        print("\n" + "="*60)
        print("📈 Generating visualization for top clustering results")
        print("="*60)
        
        # Collect all valid results with silhouette
        all_results = []
        for data_type, data_results in self.clustering_results.items():
            for algo, configs in data_results.items():
                for config_name, metrics in configs.items():
                    sil = metrics.get('silhouette_score', -999)
                    if sil > -1:  # valid result
                        all_results.append({
                            'data_type': data_type,
                            'algorithm': algo,
                            'config': config_name,
                            'silhouette': sil,
                            'metrics': metrics,
                            'data': self._get_data_for_type(data_type)  # helper below
                        })
        
        # Sort descending by silhouette
        all_results.sort(key=lambda x: x['silhouette'], reverse=True)
        
        # Take top N (or all if less)
        top_results = all_results[:top_n]
        
        if not top_results:
            print("No valid clustering results with silhouette score found.")
            return
        
        print(f"Visualizing top {len(top_results)} result(s):")
        
        for rank, res in enumerate(top_results, 1):
            try:
                labels = res['metrics']['labels']
                n_clusters = res['metrics'].get('n_clusters', '?')
                sil = res['silhouette']
                algo = res['algorithm']
                dtype = res['data_type']
                config = res['config']
                
                score_text = f"Silhouette = {sil:.4f} | {n_clusters} clusters"
                
                # Clean filename
                safe_config = config.replace(':', '_').replace('=', '').replace(' ', '')
                filename = f"top{rank}_{algo}_{dtype}_{safe_config}_sil{sil:.3f}.png"
                save_path = os.path.join(output_dir, filename)
                
                print(f"  {rank}. {algo} ({dtype}) – {config} → saving {filename}")
                
                self.plot_clusters_2d(
                    data=res['data'],
                    labels=labels,
                    method_name=f"{rank}. {algo} ({dtype})",
                    n_clusters=n_clusters,
                    score_text=score_text,
                    save_path=save_path
                )
                
            except Exception as e:
                print(f"  Failed to plot {res['algorithm']} / {res['config']}: {e}")
        
        print(f"\nAll top plots saved in: {output_dir}/")
        print("You can now include them in your report/paper.")


# Helper to get the correct data reference (scaled or PCA)
    def _get_data_for_type(self, data_type):
        scaled_data, pca_data, _ = self.prepare_clustering_data()
        if data_type == 'pca_features':
            return pca_data
        else:
            return scaled_data

def main():
    """Main analysis function"""
    
    print("🚀 Digital Lifestyle Dataset Clustering Analysis")
    print("=" * 70)
    print(f"Started at: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    import os
    
    # Create output directories at the very beginning
    os.makedirs("resultDigitalData", exist_ok=True)
    os.makedirs("resultDigitalData/plots", exist_ok=True)
    
    try:
        # Initialize analyzer
        analyzer = DigitalLifestyleClusteringAnalyzer("digital_lifestyle_data.csv")
        
        # Load and preprocess data
        analyzer.load_and_preprocess_data()
        
        # Perform comprehensive clustering
        results = analyzer.perform_comprehensive_clustering()
        analyzer.visualize_top_results(top_n=3, output_dir="resultDigitalData/plots")
        # In main(), after clustering:
        analyzer.plot_silhouette_comparison(top_n=10)
        analyzer.plot_silhouette_lollipop(top_n=10)
        # Save results
        analyzer.save_results()
        
        print(f"\\n✅ Analysis completed successfully!")
        print(f"⏰ Finished at: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
        
    except Exception as e:
        print(f"❌ Analysis failed: {e}")
        import traceback
        traceback.print_exc()

if __name__ == "__main__":
    main()