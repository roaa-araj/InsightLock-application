#!/usr/bin/env python3
"""
Enhanced Clustering Analysis - Optimized for Better Results
This script applies advanced techniques to improve clustering performance
when initial results are poor.
"""

import sys
import os
import numpy as np
import pandas as pd
from datetime import datetime
import json
from sklearn.preprocessing import RobustScaler, StandardScaler, MinMaxScaler, PowerTransformer, QuantileTransformer
from sklearn.feature_selection import SelectKBest, f_classif, VarianceThreshold, SelectFromModel
from sklearn.ensemble import IsolationForest, RandomForestRegressor
from sklearn.cluster import KMeans, AgglomerativeClustering, DBSCAN, SpectralClustering
from sklearn.mixture import GaussianMixture
from sklearn.metrics import silhouette_score, davies_bouldin_score, calinski_harabasz_score
from sklearn.impute import KNNImputer
from sklearn.neighbors import NearestNeighbors
from sklearn.decomposition import PCA, FastICA
from sklearn.preprocessing import PolynomialFeatures
from sklearn.manifold import TSNE
from scipy.stats import zscore
from collections import Counter
import warnings

warnings.filterwarnings('ignore')

class EnhancedClusteringOptimizer:
    """
    Advanced clustering optimizer for improving poor clustering results
    """
    
    def __init__(self, data_path: str, results_dir: str = "enhanced_clustering_results"):
        self.data_path = data_path
        self.results_dir = results_dir
        self.data = None
        self.best_results = None
        
        os.makedirs(self.results_dir, exist_ok=True)
    
    def load_data(self):
        """Load the dataset"""
        print("Loading StudentLife dataset...")
        self.data = pd.read_csv(self.data_path)
        print(f"Dataset loaded: {self.data.shape}")
        return self.data
    
    def advanced_preprocessing_pipeline(self, data, config):
        """
        Apply advanced preprocessing based on configuration
        
        Args:
            data: Input dataframe
            config: Preprocessing configuration dictionary
            
        Returns:
            Processed and scaled data
        """
        processed_data = data.copy()
        
        # Remove non-numeric columns
        feature_columns = [col for col in processed_data.columns 
                          if col not in ['user_id', 'date']]
        numeric_data = processed_data[feature_columns].select_dtypes(include=[np.number])
        
        # Handle missing values
        if config['imputation'] == 'knn':
            imputer = KNNImputer(n_neighbors=5)
            numeric_data = pd.DataFrame(
                imputer.fit_transform(numeric_data),
                columns=numeric_data.columns,
                index=numeric_data.index
            )
        else:
            numeric_data = numeric_data.fillna(numeric_data.median())
        
        # Remove zero variance features
        variance_threshold = 1e-8
        high_variance_cols = numeric_data.var() > variance_threshold
        numeric_data = numeric_data.loc[:, high_variance_cols]
        
        # Enhanced feature engineering
        if config['feature_engineering']:
            numeric_data = self._advanced_feature_engineering(numeric_data, config)
        
        # Robust outlier removal
        if config['outlier_removal']:
            numeric_data = self._robust_outlier_removal(numeric_data, config['outlier_threshold'])
        
        # Advanced feature selection
        if config['feature_selection'] and len(numeric_data.columns) > config['n_features']:
            numeric_data = self._advanced_feature_selection(numeric_data, config)
        
        # Power transformation
        if config['power_transform']:
            pt = PowerTransformer(method='yeo-johnson', standardize=False)
            try:
                numeric_data = pd.DataFrame(
                    pt.fit_transform(numeric_data),
                    columns=numeric_data.columns,
                    index=numeric_data.index
                )
            except:
                pass  # Skip if transformation fails
        
        # Enhanced scaling strategy
        scaled_data = self._enhanced_scaling(numeric_data, config)
        
        # Advanced dimensionality reduction
        if config.get('use_pca', False) or config.get('use_ica', False):
            scaled_data = self._advanced_dimensionality_reduction(scaled_data, config)
        
        # Final feature standardization for clustering
        if config.get('final_standardization', True):
            final_scaler = StandardScaler()
            scaled_data = pd.DataFrame(
                final_scaler.fit_transform(scaled_data),
                columns=scaled_data.columns,
                index=scaled_data.index
            )
        
        return scaled_data
    
    def _advanced_feature_engineering(self, data, config):
        """Advanced feature engineering for better cluster separation"""
        enhanced_data = data.copy()
        
        # Key features for interaction
        key_features = ['total_app_interactions', 'phone_unlocks', 'physical_activity_duration', 
                       'estimated_screen_time', 'unique_apps']
        
        existing_features = [f for f in key_features if f in data.columns]
        
        # 1. Statistical transformations
        for col in enhanced_data.select_dtypes(include=[np.number]).columns:
            if enhanced_data[col].std() > 0:
                # Z-score normalization features
                enhanced_data[f'{col}_zscore'] = zscore(enhanced_data[col], nan_policy='omit')
                
                # Percentile features
                enhanced_data[f'{col}_percentile'] = enhanced_data[col].rank(pct=True)
                
                # Moving statistics (if order makes sense)
                if len(enhanced_data) > 10:
                    enhanced_data[f'{col}_rolling_mean'] = enhanced_data[col].rolling(window=min(5, len(enhanced_data)//4), center=True).mean().fillna(enhanced_data[col].mean())
        
        # 2. Advanced interactions
        if len(existing_features) >= 2:
            for i in range(min(4, len(existing_features))):
                for j in range(i+1, min(4, len(existing_features))):
                    feat1, feat2 = existing_features[i], existing_features[j]
                    
                    # Multiplicative interactions
                    enhanced_data[f'{feat1}_x_{feat2}'] = enhanced_data[feat1] * enhanced_data[feat2]
                    
                    # Ratio features (with regularization)
                    enhanced_data[f'{feat1}_div_{feat2}'] = enhanced_data[feat1] / (enhanced_data[feat2] + enhanced_data[feat2].std() * 0.1)
                    
                    # Difference features
                    enhanced_data[f'{feat1}_minus_{feat2}'] = enhanced_data[feat1] - enhanced_data[feat2]
                    
                    # Harmonic mean
                    enhanced_data[f'{feat1}_hmean_{feat2}'] = 2 * enhanced_data[feat1] * enhanced_data[feat2] / (enhanced_data[feat1] + enhanced_data[feat2] + 1e-8)
        
        # 3. Polynomial and power features
        for feat in existing_features[:3]:
            if feat in enhanced_data.columns:
                # Higher order polynomials
                enhanced_data[f'{feat}_squared'] = enhanced_data[feat] ** 2
                enhanced_data[f'{feat}_cubed'] = enhanced_data[feat] ** 3
                enhanced_data[f'{feat}_sqrt'] = np.sqrt(np.abs(enhanced_data[feat]))
                enhanced_data[f'{feat}_log'] = np.log1p(np.abs(enhanced_data[feat]))
        
        # 4. Clustering-oriented features
        if config.get('create_density_features', True):
            enhanced_data = self._create_density_features(enhanced_data)
        
        return enhanced_data
    
    def _create_density_features(self, data):
        """Create local density and neighbor-based features"""
        enhanced_data = data.copy()
        
        try:
            # Select numeric columns for density calculation
            numeric_cols = data.select_dtypes(include=[np.number]).columns[:5]  # Limit for performance
            if len(numeric_cols) > 0:
                subset_data = data[numeric_cols].fillna(data[numeric_cols].median())
                
                # K-nearest neighbor distances
                for k in [3, 5]:
                    if len(subset_data) > k:
                        nbrs = NearestNeighbors(n_neighbors=k+1).fit(subset_data)
                        distances, _ = nbrs.kneighbors(subset_data)
                        enhanced_data[f'knn_dist_{k}'] = distances[:, k]  # Distance to k-th neighbor
                        enhanced_data[f'knn_density_{k}'] = 1.0 / (distances[:, 1:k+1].mean(axis=1) + 1e-8)
        except:
            pass  # Skip if density features fail
        
        return enhanced_data
    
    def _robust_outlier_removal(self, data, threshold=0.1):
        """Robust outlier removal using multiple methods"""
        # Method 1: IQR-based outlier removal
        Q1 = data.quantile(0.25)
        Q3 = data.quantile(0.75)
        IQR = Q3 - Q1
        lower_bound = Q1 - 1.5 * IQR
        upper_bound = Q3 + 1.5 * IQR
        
        # Remove extreme outliers using IQR
        mask_iqr = ((data >= lower_bound) & (data <= upper_bound)).all(axis=1)
        data_clean = data[mask_iqr]
        
        # Method 2: Isolation Forest for remaining outliers
        if len(data_clean) > 50 and threshold > 0:
            iso_forest = IsolationForest(
                contamination=min(threshold, 0.1), 
                random_state=42,
                n_estimators=100
            )
            outlier_labels = iso_forest.fit_predict(data_clean)
            data_clean = data_clean[outlier_labels == 1]
        
        return data_clean
    
    def _enhanced_scaling(self, data, config):
        """Enhanced scaling strategy based on data characteristics"""
        scaling_method = config.get('scaling_method', 'adaptive')
        
        if scaling_method == 'adaptive':
            # Choose scaling based on data distribution
            skewness = data.skew().abs().mean()
            
            if skewness > 2:  # Highly skewed data
                scaler = QuantileTransformer(output_distribution='uniform', random_state=42)
            elif skewness > 1:  # Moderately skewed
                scaler = RobustScaler()
            else:  # Normal-ish distribution
                scaler = StandardScaler()
        else:
            scaler = RobustScaler()  # Default to robust
        
        scaled_data = pd.DataFrame(
            scaler.fit_transform(data),
            columns=data.columns,
            index=data.index
        )
        
        return scaled_data
    
    def _advanced_dimensionality_reduction(self, data, config):
        """Advanced dimensionality reduction with multiple methods"""
        methods = []
        
        if config.get('use_pca', False):
            methods.append(('pca', config.get('pca_components', 0.95)))
        
        if config.get('use_ica', False):
            methods.append(('ica', config.get('ica_components', min(10, data.shape[1]//2))))
        
        reduced_data = data.copy()
        
        for method, n_components in methods:
            try:
                if method == 'pca':
                    transformer = PCA(n_components=n_components, random_state=42)
                    prefix = 'PC'
                elif method == 'ica':
                    n_comp = min(n_components, data.shape[1], len(data)//4)
                    if n_comp >= 2:
                        transformer = FastICA(n_components=n_comp, random_state=42, max_iter=1000)
                        prefix = 'IC'
                    else:
                        continue
                
                transformed_data = transformer.fit_transform(reduced_data)
                n_comp = transformed_data.shape[1]
                columns = [f'{prefix}{i+1}' for i in range(n_comp)]
                
                reduced_data = pd.DataFrame(
                    transformed_data, 
                    columns=columns, 
                    index=data.index
                )
                
            except:
                continue  # Skip if transformation fails
        
        return reduced_data
    
    def _advanced_feature_selection(self, data, config):
        """Advanced feature selection using multiple methods"""
        n_features = config['n_features']
        
        # 1. Remove low variance features
        variance_selector = VarianceThreshold(threshold=0.01)
        data_var = pd.DataFrame(
            variance_selector.fit_transform(data),
            columns=data.columns[variance_selector.get_support()],
            index=data.index
        )
        
        # 2. Remove highly correlated features
        data_corr = self._remove_correlated_features(data_var, threshold=0.95)
        
        # 3. Create pseudo-target for supervised selection
        n_clusters = min(5, len(data_corr)//10, len(data_corr)//2)
        if n_clusters < 2:
            return data_corr
        
        # Use multiple clustering algorithms for robust pseudo-target
        kmeans = KMeans(n_clusters=n_clusters, random_state=42, n_init=10)
        pseudo_target_kmeans = kmeans.fit_predict(data_corr.fillna(data_corr.median()))
        
        # 4. Multiple selection methods
        selectors = [
            SelectKBest(score_func=f_classif, k=min(n_features, data_corr.shape[1])),
        ]
        
        # Random Forest based selection if enough features
        if data_corr.shape[1] > 10:
            rf_selector = SelectFromModel(
                RandomForestRegressor(n_estimators=50, random_state=42),
                max_features=min(n_features, data_corr.shape[1])
            )
            selectors.append(rf_selector)
        
        # Apply best selector
        best_score = -1
        best_selected = data_corr
        
        for selector in selectors:
            try:
                selector.fit(data_corr.fillna(data_corr.median()), pseudo_target_kmeans)
                selected_data = selector.transform(data_corr.fillna(data_corr.median()))
                
                # Quick quality check
                if selected_data.shape[1] > 1:
                    temp_kmeans = KMeans(n_clusters=min(3, len(selected_data)//5), random_state=42, n_init=5)
                    temp_labels = temp_kmeans.fit_predict(selected_data)
                    if len(set(temp_labels)) > 1:
                        score = silhouette_score(selected_data, temp_labels)
                        if score > best_score:
                            best_score = score
                            selected_columns = data_corr.columns[selector.get_support()]
                            best_selected = pd.DataFrame(selected_data, columns=selected_columns, index=data_corr.index)
            except:
                continue
        
        return best_selected
    
    def _remove_correlated_features(self, data, threshold=0.95):
        """Remove highly correlated features"""
        corr_matrix = data.corr().abs()
        upper_tri = corr_matrix.where(
            np.triu(np.ones(corr_matrix.shape), k=1).astype(bool)
        )
        
        to_drop = [column for column in upper_tri.columns if any(upper_tri[column] > threshold)]
        return data.drop(columns=to_drop)
    
    def _get_scaler(self, scaling_method):
        """Get appropriate scaler"""
        if scaling_method == 'robust':
            return RobustScaler()
        elif scaling_method == 'minmax':
            return MinMaxScaler()
        else:
            return StandardScaler()
    
    def optimize_clustering(self):
        """
        Try multiple preprocessing and clustering configurations to find the best results
        """
        print("\\n🔍 Starting comprehensive clustering optimization...")
        
        # Define preprocessing configurations
        preprocessing_configs = [
            {
                'name': 'Enhanced Standard',
                'scaling': 'robust',
                'scaling_method': 'adaptive',
                'outlier_removal': True,
                'outlier_threshold': 0.08,
                'feature_selection': True,
                'n_features': 25,
                'feature_engineering': True,
                'create_density_features': True,
                'power_transform': False,
                'imputation': 'median',
                'use_pca': False,
                'final_standardization': True
            },
            {
                'name': 'Advanced Multi-Transform',
                'scaling': 'robust',
                'scaling_method': 'adaptive',
                'outlier_removal': True,
                'outlier_threshold': 0.05,
                'feature_selection': True,
                'n_features': 20,
                'feature_engineering': True,
                'create_density_features': True,
                'power_transform': True,
                'imputation': 'knn',
                'use_pca': True,
                'use_ica': True,
                'pca_components': 0.90,
                'ica_components': 8,
                'final_standardization': True
            },
            {
                'name': 'Feature-Rich Conservative',
                'scaling': 'robust',
                'scaling_method': 'robust',
                'outlier_removal': True,
                'outlier_threshold': 0.12,
                'feature_selection': True,
                'n_features': 30,
                'feature_engineering': True,
                'create_density_features': False,
                'power_transform': False,
                'imputation': 'median',
                'use_pca': False,
                'final_standardization': True
            },
            {
                'name': 'Ultra-Enhanced Pipeline',
                'scaling': 'robust',
                'scaling_method': 'adaptive',
                'outlier_removal': True,
                'outlier_threshold': 0.08,
                'feature_selection': True,
                'n_features': 18,
                'feature_engineering': True,
                'create_density_features': True,
                'power_transform': True,
                'imputation': 'knn',
                'use_pca': True,
                'use_ica': False,
                'pca_components': 0.88,
                'final_standardization': True
            },
            {
                'name': 'Ensemble-Optimized Pipeline',
                'scaling': 'robust',
                'scaling_method': 'adaptive',
                'outlier_removal': True,
                'outlier_threshold': 0.06,
                'feature_selection': True,
                'n_features': 22,
                'feature_engineering': True,
                'create_density_features': True,
                'power_transform': True,
                'imputation': 'knn',
                'use_pca': True,
                'use_ica': True,
                'pca_components': 0.92,
                'ica_components': 6,
                'final_standardization': True
            }
        ]
        
        best_overall_score = -1
        best_config = None
        best_model_results = None
        
        for config in preprocessing_configs:
            print(f"\\n🧪 Testing: {config['name']}")
            
            try:
                # Preprocess data
                processed_data = self.advanced_preprocessing_pipeline(self.data, config)
                
                if processed_data.shape[0] < 10:
                    print("   ❌ Insufficient data after preprocessing")
                    continue
                
                # Test clustering algorithms
                model_results = self._test_clustering_algorithms(processed_data)
                
                if not model_results:
                    print("   ❌ No successful clustering results")
                    continue
                
                # Get best score from this configuration
                valid_scores = [r['silhouette'] for r in model_results.values() 
                              if r['silhouette'] > -1]
                
                if not valid_scores:
                    print("   ❌ No valid silhouette scores - clusters may be too small or unrealistic")
                    continue
                
                best_score_this_config = max(valid_scores)
                print(f"   📊 Best silhouette score: {best_score_this_config:.4f}")
                
                if best_score_this_config > best_overall_score:
                    best_overall_score = best_score_this_config
                    best_config = config
                    best_model_results = model_results
                    
            except Exception as e:
                print(f"   ❌ Configuration failed: {str(e)[:100]}...")
                continue
        
        if best_config is not None:
            print(f"\\n🏆 Best configuration found: {best_config['name']}")
            print(f"🎯 Best silhouette score: {best_overall_score:.4f}")
            
            self.best_results = {
                'config': best_config,
                'score': best_overall_score,
                'models': best_model_results
            }
            
            self._display_results()
            self._save_results()
            
        else:
            print("\\n❌ No successful configurations found. Check your data quality.")
    
    def _test_clustering_algorithms(self, data):
        """Test different clustering algorithms on preprocessed data"""
        results = {}
        
        # Determine optimal number of clusters
        optimal_k = self._find_optimal_k(data)
        
        # Test K-Means with enhanced parameters
        for init in ['k-means++', 'random']:
            for n_init in [20, 50]:  # More initializations for better results
                for algorithm in ['lloyd', 'elkan']:  # Different algorithms
                    try:
                        kmeans = KMeans(
                            n_clusters=optimal_k, 
                            init=init, 
                            n_init=n_init,
                            algorithm=algorithm,
                            random_state=42, 
                            max_iter=1000,  # More iterations
                            tol=1e-6  # Tighter tolerance
                        )
                        labels = kmeans.fit_predict(data)
                        
                        # Validate clusters
                        cluster_metrics = self._validate_clusters(data, labels, algorithm='kmeans')
                        if cluster_metrics is not None:
                            key = f'kmeans_{init}_{n_init}_{algorithm}'
                            results[key] = cluster_metrics
                    except:
                        continue
        
        # Test Hierarchical Clustering with enhanced parameters
        for linkage in ['ward', 'complete', 'average', 'single']:
            for connectivity in [None]:  # Could add knn connectivity later
                try:
                    hierarchical = AgglomerativeClustering(
                        n_clusters=optimal_k, 
                        linkage=linkage,
                        connectivity=connectivity
                    )
                    labels = hierarchical.fit_predict(data)
                    
                    # Validate clusters
                    cluster_metrics = self._validate_clusters(data, labels, algorithm='hierarchical')
                    if cluster_metrics is not None:
                        key = f'hierarchical_{linkage}'
                        results[key] = cluster_metrics
                except:
                    continue
        
        # Add Spectral Clustering
        try:
            spectral = SpectralClustering(
                n_clusters=optimal_k,
                random_state=42,
                n_init=10,
                assign_labels='discretize'
            )
            labels = spectral.fit_predict(data)
            
            cluster_metrics = self._validate_clusters(data, labels, algorithm='spectral')
            if cluster_metrics is not None:
                results['spectral_clustering'] = cluster_metrics
        except:
            pass
        
        # Test DBSCAN with proper parameter tuning
        dbscan_results = self._tune_dbscan_parameters(data)
        results.update(dbscan_results)
        
        # Test Gaussian Mixture Models with enhanced parameters
        for covariance_type in ['full', 'diag', 'tied', 'spherical']:
            for n_components in range(2, min(10, len(data)//15)):
                for init_params in ['kmeans', 'k-means++']:
                    try:
                        gmm = GaussianMixture(
                            n_components=n_components, 
                            covariance_type=covariance_type,
                            init_params=init_params,
                            random_state=42, 
                            max_iter=200,  # More iterations
                            n_init=5,  # Multiple initializations
                            tol=1e-6  # Tighter tolerance
                        )
                        gmm.fit(data)
                        labels = gmm.predict(data)
                        
                        # Validate clusters
                        cluster_metrics = self._validate_clusters(data, labels, algorithm='gmm')
                        if cluster_metrics is not None:
                            key = f'gmm_{covariance_type}_{n_components}_{init_params}'
                            cluster_metrics['bic'] = gmm.bic(data)
                            cluster_metrics['aic'] = gmm.aic(data)
                            results[key] = cluster_metrics
                    except:
                        continue
        
        return results
    
    def _find_optimal_k(self, data, max_k=8):
        """Enhanced optimal cluster number detection"""
        silhouette_scores = []
        inertias = []
        k_range = range(2, min(max_k + 1, len(data)//8))  # Allow more clusters
        
        for k in k_range:
            try:
                kmeans = KMeans(n_clusters=k, random_state=42, n_init=20, max_iter=1000)
                labels = kmeans.fit_predict(data)
                
                if len(set(labels)) > 1:
                    sil_score = silhouette_score(data, labels)
                    silhouette_scores.append(sil_score)
                    inertias.append(kmeans.inertia_)
                else:
                    silhouette_scores.append(-1)
                    inertias.append(float('inf'))
            except:
                silhouette_scores.append(-1)
                inertias.append(float('inf'))
        
        if silhouette_scores and max(silhouette_scores) > -1:
            # Combine silhouette score and elbow method
            valid_scores = [(i, score) for i, score in enumerate(silhouette_scores) if score > -1]
            
            if len(valid_scores) > 2:
                # Find elbow in inertia curve
                valid_inertias = [inertias[i] for i, _ in valid_scores]
                
                # Calculate second derivative for elbow detection
                if len(valid_inertias) >= 3:
                    second_derivatives = []
                    for i in range(1, len(valid_inertias) - 1):
                        second_deriv = valid_inertias[i-1] - 2*valid_inertias[i] + valid_inertias[i+1]
                        second_derivatives.append(second_deriv)
                    
                    if second_derivatives:
                        elbow_idx = np.argmax(second_derivatives) + 1  # +1 because we started from index 1
                        elbow_k = list(k_range)[valid_scores[elbow_idx][0]]
                        
                        # Choose between silhouette optimum and elbow
                        sil_optimum_idx = np.argmax([score for _, score in valid_scores])
                        sil_optimum_k = list(k_range)[valid_scores[sil_optimum_idx][0]]
                        
                        # Prefer silhouette optimum if close to elbow, otherwise use elbow
                        if abs(sil_optimum_k - elbow_k) <= 2:
                            return sil_optimum_k
                        else:
                            return elbow_k
            
            # Fallback to best silhouette score
            best_k_idx = np.argmax(silhouette_scores)
            return list(k_range)[best_k_idx]
        else:
            return min(5, len(data)//20)  # Dynamic default
    
    def _tune_dbscan_parameters(self, data):
        """Comprehensive DBSCAN parameter tuning with cluster validation"""
        results = {}
        
        # Estimate eps using k-distance plot method
        eps_candidates = self._estimate_eps_range(data)
        min_samples_candidates = self._estimate_min_samples_range(data)
        
        for eps in eps_candidates:
            for min_samples in min_samples_candidates:
                try:
                    dbscan = DBSCAN(eps=eps, min_samples=min_samples)
                    labels = dbscan.fit_predict(data)
                    
                    # Validate cluster quality
                    cluster_metrics = self._validate_clusters(data, labels)
                    
                    if cluster_metrics is not None:
                        key = f'dbscan_{eps:.3f}_{min_samples}'
                        results[key] = cluster_metrics
                        
                except Exception:
                    continue
        
        return results
    
    def _estimate_eps_range(self, data):
        """Estimate reasonable eps values using k-distance method"""
        try:
            # Use k = 4 (common choice for DBSCAN)
            k = min(4, len(data)//20)
            if k < 2:
                k = 2
                
            neighbors = NearestNeighbors(n_neighbors=k)
            neighbors_fit = neighbors.fit(data)
            distances, _ = neighbors_fit.kneighbors(data)
            k_distances = np.sort(distances[:, k-1])
            
            # Find knee/elbow point using gradient method
            gradients = np.gradient(k_distances)
            knee_point = np.argmax(gradients)
            optimal_eps = k_distances[knee_point]
            
            # Generate range around optimal eps
            eps_min = optimal_eps * 0.5
            eps_max = optimal_eps * 2.0
            
            # Create logarithmic range
            eps_values = np.logspace(
                np.log10(eps_min), 
                np.log10(eps_max), 
                num=8
            )
            
            return eps_values
            
        except Exception:
            # Fallback values
            return np.array([0.1, 0.2, 0.3, 0.5, 0.7, 1.0, 1.5, 2.0])
    
    def _estimate_min_samples_range(self, data):
        """Estimate reasonable min_samples values based on dimensionality"""
        n_features = data.shape[1]
        
        # Rule of thumb: min_samples = 2 * dimensionality
        base_min_samples = max(3, min(2 * n_features, 20))
        
        return [max(3, base_min_samples - 2), base_min_samples, base_min_samples + 2]
    
    def _validate_clusters(self, data, labels, min_cluster_size=5, algorithm='unknown'):
        """Validate cluster quality and return metrics only if realistic"""
        unique_labels = np.unique(labels)
        n_clusters = len(unique_labels)
        
        # Handle noise points for DBSCAN
        if -1 in labels:
            mask = labels != -1
            if mask.sum() < 10:  # Need at least 10 non-noise points
                return None
            clean_data = data[mask]
            clean_labels = labels[mask]
            n_clusters = len(np.unique(clean_labels))
        else:
            clean_data = data
            clean_labels = labels
        
        if n_clusters < 2:
            return None
            
        # Check cluster sizes
        cluster_counts = Counter(clean_labels)
        
        # Validate that each cluster has minimum size
        small_clusters = sum(1 for count in cluster_counts.values() if count < min_cluster_size)
        if small_clusters > 0 and algorithm == 'dbscan':
            # For DBSCAN, we're more strict about cluster sizes
            if small_clusters > n_clusters * 0.3:  # More than 30% are too small
                return None
        elif small_clusters > n_clusters * 0.5:  # For other algorithms, 50% threshold
            return None
            
        # Calculate metrics
        try:
            silhouette = silhouette_score(clean_data, clean_labels)
            davies_bouldin = davies_bouldin_score(clean_data, clean_labels)
            calinski_harabasz = calinski_harabasz_score(clean_data, clean_labels)
            
            # Validate realistic ranges - be more permissive but still catch perfect scores
            if silhouette > 0.98:  # Nearly perfect is suspicious
                return None
                
            if davies_bouldin < 0.001:  # Nearly zero is suspicious
                return None
                
            # Check for uniform cluster sizes (another sign of artificial clustering)
            cluster_sizes = list(cluster_counts.values())
            if len(set(cluster_sizes)) == 1 and len(cluster_sizes) > 2:
                # All clusters exactly same size - suspicious
                std_ratio = np.std(cluster_sizes) / np.mean(cluster_sizes)
                if std_ratio < 0.1:  # Very uniform
                    return None
                    
            result = {
                'silhouette': silhouette,
                'davies_bouldin': davies_bouldin,
                'calinski_harabasz': calinski_harabasz,
                'n_clusters': n_clusters,
                'min_cluster_size': min(cluster_counts.values()),
                'max_cluster_size': max(cluster_counts.values()),
                'avg_cluster_size': np.mean(list(cluster_counts.values()))
            }
            
            # Add noise info for DBSCAN
            if -1 in labels:
                result['n_noise'] = list(labels).count(-1)
                result['noise_ratio'] = result['n_noise'] / len(labels)
            
            return result
            
        except Exception:
            return None
    
    def _display_results(self):
        """Display the best results found"""
        print("\\n" + "="*60)
        print("🎯 OPTIMIZATION RESULTS")
        print("="*60)
        
        config = self.best_results['config']
        models = self.best_results['models']
        
        print(f"\\n🏆 Best Preprocessing Configuration: {config['name']}")
        print(f"   Scaling: Robust (outlier-resistant)")
        print(f"   Outlier removal: {config['outlier_removal']} (threshold: {config.get('outlier_threshold', 'N/A')})")
        print(f"   Feature selection: {config['feature_selection']}")
        print(f"   Feature engineering: {config['feature_engineering']}")
        print(f"   Power transform: {config['power_transform']}")
        print(f"   PCA applied: {config.get('use_pca', False)}")
        if config.get('use_pca', False):
            print(f"   PCA components: {config.get('pca_components', 'N/A')}")
        
        print("\\n📊 Top 5 Model Performances:")
        print("-" * 90)
        print(f"{'Model':<25} {'Silhouette':<12} {'Davies-Bouldin':<15} {'Calinski-Harabasz':<18} {'Clusters':<8} {'Min Size':<8}")
        print("-" * 90)
        
        # Sort models by silhouette score
        sorted_models = sorted(models.items(), 
                             key=lambda x: x[1]['silhouette'], 
                             reverse=True)[:5]
        
        for model_name, results in sorted_models:
            sil = f"{results['silhouette']:.4f}"
            db = f"{results['davies_bouldin']:.4f}"
            ch = f"{results['calinski_harabasz']:.2f}"
            n_clust = results['n_clusters']
            min_size = results.get('min_cluster_size', 'N/A')
            
            print(f"{model_name:<25} {sil:<12} {db:<15} {ch:<18} {n_clust:<8} {min_size:<8}")
            
            # Show additional info for DBSCAN
            if 'dbscan' in model_name and 'n_noise' in results:
                noise_ratio = results.get('noise_ratio', 0) * 100
                print(f"{'':>25} Noise points: {results['n_noise']} ({noise_ratio:.1f}%)")
    
    def _save_results(self):
        """Save results to files"""
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        
        results_summary = {
            'timestamp': timestamp,
            'best_config': self.best_results['config'],
            'best_score': float(self.best_results['score']),
            'model_results': {}
        }
        
        # Convert model results to JSON-serializable format
        for model_name, results in self.best_results['models'].items():
            results_summary['model_results'][model_name] = {
                'silhouette': float(results['silhouette']),
                'davies_bouldin': float(results['davies_bouldin']),
                'calinski_harabasz': float(results['calinski_harabasz']),
                'n_clusters': int(results['n_clusters'])
            }
        
        results_file = f"{self.results_dir}/optimization_results_{timestamp}.json"
        with open(results_file, 'w') as f:
            json.dump(results_summary, f, indent=4)
        
        print(f"\\n💾 Results saved to: {results_file}")

    def save_best_preprocessed_data(self, filename="preprocessed_best.csv"):
        """
        Save the preprocessed data using the best configuration to a CSV
        """
        if self.best_results is None:
            print("❌ No best configuration found. Run optimize_clustering() first.")
            return

        best_config = self.best_results['config']
        print(f"💾 Saving preprocessed data using best config: {best_config['name']}")

        processed_data = self.advanced_preprocessing_pipeline(self.data, best_config)
        
        # Save to CSV
        output_path = os.path.join(self.results_dir, filename)
        processed_data.to_csv(output_path, index=False)
        print(f"✅ Preprocessed data saved to: {output_path}")
def main():
    """Main function for enhanced clustering optimization"""
    print("🚀 Enhanced Clustering Analysis - Optimization Mode")
    print("=" * 60)
    print(f"Started at: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    
    # Check if dataset exists
    if not os.path.exists("studentlife_dataset_final.csv"):
        print("❌ Error: 'studentlife_dataset.csv' not found in current directory")
        print("Please ensure the StudentLife dataset is available.")
        sys.exit(1)
    
    try:
        # Initialize optimizer
        optimizer = EnhancedClusteringOptimizer("studentlife_dataset_final.csv")
        
        # Load data
        optimizer.load_data()
        
        # Run comprehensive optimization
        optimizer.optimize_clustering()
        
        print(f"\\n✅ Optimization completed at: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
        print("\\n💡 Next Steps:")
        print("   1. Review the optimization results above")
        print("   2. Use the best configuration in your regular analysis")
        print("   3. Check the saved results file for detailed metrics")
        
    except Exception as e:
        print(f"❌ Optimization failed: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)

if __name__ == "__main__":
    main()