import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from scipy import stats
from sklearn.preprocessing import StandardScaler
from sklearn.decomposition import PCA
from sklearn.ensemble import IsolationForest
from sklearn.cluster import KMeans
import warnings
warnings.filterwarnings('ignore')


class StudentLifeAnalyzer:
    def __init__(self, dataset_path):
        """
        Initialize StudentLife Analyzer
        
        Args:
            dataset_path (str): Path to the processed StudentLife dataset CSV
        """
        self.dataset_path = dataset_path
        self.df = None
        self.numeric_features = None
        self.load_data()
        
    def load_data(self):
        """Load the dataset"""
        try:
            self.df = pd.read_csv(self.dataset_path)
            print(f"Dataset loaded: {len(self.df)} records, {len(self.df.columns)} features")
            
            # Identify numeric features (excluding user_id, date)
            self.numeric_features = self.df.select_dtypes(include=[np.number]).columns.tolist()
            if 'user_id' in self.numeric_features:
                self.numeric_features.remove('user_id')
                
            print(f"Numeric features: {len(self.numeric_features)}")
            
        except Exception as e:
            print(f"Error loading dataset: {e}")
    
    def data_summary(self):
        """Generate comprehensive data summary"""
        if self.df is None:
            print("No data loaded")
            return
            
        print("=== StudentLife Dataset Summary ===")
        print(f"Shape: {self.df.shape}")
       # print(f"Users: {self.df['user_id'].nunique()}")
        #print(f"Date range: {self.df['date'].min()} to {self.df['date'].max()}")
        print(f"Total days: {len(self.df)}")
        
        # Missing data analysis
        print(f"\n=== Missing Data Analysis ===")
        missing_data = self.df.isnull().sum().sort_values(ascending=False)
        missing_percent = (missing_data / len(self.df) * 100).round(2)
        
        missing_df = pd.DataFrame({
            'Missing Count': missing_data,
            'Percentage': missing_percent
        })
        
        print(missing_df[missing_df['Missing Count'] > 0])
        
        # Basic statistics
        print(f"\n=== Numeric Features Statistics ===")
        print(self.df[self.numeric_features].describe())
        
        return missing_df
    
    def correlation_analysis(self, figsize=(12, 10), save_path=None):
        """Generate correlation heatmap"""
        if self.df is None or not self.numeric_features:
            print("No numeric data available")
            return
            
        # Calculate correlation matrix
        correlation_matrix = self.df[self.numeric_features].corr()
        
        # Create heatmap
        plt.figure(figsize=figsize)
        mask = np.triu(np.ones_like(correlation_matrix, dtype=bool))
        
        sns.heatmap(correlation_matrix, 
                   mask=mask,
                   annot=True, 
                   cmap='RdYlBu_r',
                   center=0,
                   square=True,
                   fmt='.2f',
                   cbar_kws={"shrink": .8})
        
        plt.title('StudentLife Features Correlation Matrix', fontsize=16, pad=20)
        plt.xticks(rotation=45, ha='right')
        plt.yticks(rotation=0)
        plt.tight_layout()
        
        if save_path:
            plt.savefig(save_path, dpi=300, bbox_inches='tight')
            print(f"Correlation plot saved to: {save_path}")
        
        plt.show()
        
        return correlation_matrix
    
    def pca_analysis(self, n_components=2, figsize=(10, 8), save_path=None):
        """Perform PCA analysis and visualization"""
        if self.df is None or not self.numeric_features:
            print("No numeric data available")
            return
            
        # Prepare data (remove missing values)
       # pca_data = self.df[self.numeric_features + ['user_id']].dropna()
        cols_for_pca = self.numeric_features.copy()

        if 'user_id' in self.df.columns:
            cols_for_pca.append('user_id')

        pca_data = self.df[cols_for_pca].dropna()
        
        if len(pca_data) == 0:
            print("No complete records for PCA")
            return
            
        # Standardize features
        scaler = StandardScaler()
        features_scaled = scaler.fit_transform(pca_data[self.numeric_features])
        
        # Perform PCA
        pca = PCA(n_components=n_components)
        pca_result = pca.fit_transform(features_scaled)
        
        # Create PCA dataframe
        pca_df = pd.DataFrame(data=pca_result, 
                             columns=[f'PC{i+1}' for i in range(n_components)])
        pca_df['user_id'] = pca_data['user_id'].values
        
        # Plot PCA results
        plt.figure(figsize=figsize)
        scatter = plt.scatter(pca_df['PC1'], pca_df['PC2'], 
                            c=pca_df['user_id'].astype('category').cat.codes,
                            cmap='tab10', alpha=0.7, s=50)
        
        plt.xlabel(f'PC1 ({pca.explained_variance_ratio_[0]:.2%} variance)')
        plt.ylabel(f'PC2 ({pca.explained_variance_ratio_[1]:.2%} variance)')
        plt.title('PCA Analysis of StudentLife Data', fontsize=16)
        plt.colorbar(scatter, label='User ID')
        plt.grid(True, alpha=0.3)
        
        if save_path:
            plt.savefig(save_path, dpi=300, bbox_inches='tight')
            print(f"PCA plot saved to: {save_path}")
            
        plt.show()
        
        # Print explained variance
        print(f"Explained variance ratio:")
        for i, ratio in enumerate(pca.explained_variance_ratio_):
            print(f"  PC{i+1}: {ratio:.2%}")
        print(f"Total explained variance: {sum(pca.explained_variance_ratio_):.2%}")
        
        # Print feature contributions
        print(f"\nFeature contributions to PC1:")
        pc1_contributions = pd.DataFrame({
            'Feature': self.numeric_features,
            'PC1_Loading': pca.components_[0]
        }).sort_values('PC1_Loading', key=abs, ascending=False)
        print(pc1_contributions.head(10))
        
        return pca, pca_df, scaler
    
    def outlier_detection(self, contamination=0.1, figsize=(12, 8), save_path=None):
        """Detect outliers using Isolation Forest"""
        if self.df is None or not self.numeric_features:
            print("No numeric data available")
            return
            
        # Prepare data
        outlier_data = self.df[self.numeric_features].dropna()
        if len(outlier_data) == 0:
            print("No complete records for outlier detection")
            return
            
        # Standardize features
        scaler = StandardScaler()
        features_scaled = scaler.fit_transform(outlier_data)
        
        # Perform outlier detection
        iso_forest = IsolationForest(contamination=contamination, random_state=42)
        outlier_labels = iso_forest.fit_predict(features_scaled)
        
        # Add outlier labels to dataframe
        outlier_data_copy = outlier_data.copy()
        outlier_data_copy['outlier'] = outlier_labels
        outlier_data_copy['outlier_score'] = iso_forest.score_samples(features_scaled)
        
        # Count outliers
        n_outliers = sum(outlier_labels == -1)
        print(f"Detected {n_outliers} outliers ({n_outliers/len(outlier_data)*100:.2f}%)")
        
        # Visualization
        fig, axes = plt.subplots(2, 2, figsize=figsize)
        
        # PCA for visualization
        pca = PCA(n_components=2)
        pca_result = pca.fit_transform(features_scaled)
        
        # Plot 1: PCA with outliers
        scatter = axes[0, 0].scatter(pca_result[:, 0], pca_result[:, 1], 
                                   c=outlier_labels, cmap='coolwarm', alpha=0.7)
        axes[0, 0].set_title('Outlier Detection (PCA View)')
        axes[0, 0].set_xlabel(f'PC1 ({pca.explained_variance_ratio_[0]:.2%})')
        axes[0, 0].set_ylabel(f'PC2 ({pca.explained_variance_ratio_[1]:.2%})')
        plt.colorbar(scatter, ax=axes[0, 0])
        
        # Plot 2: Outlier scores distribution
        axes[0, 1].hist(outlier_data_copy['outlier_score'], bins=30, alpha=0.7, color='skyblue', edgecolor='black')
        axes[0, 1].axvline(outlier_data_copy[outlier_data_copy['outlier'] == -1]['outlier_score'].max(), 
                          color='red', linestyle='--', label='Outlier threshold')
        axes[0, 1].set_title('Outlier Scores Distribution')
        axes[0, 1].set_xlabel('Isolation Forest Score')
        axes[0, 1].set_ylabel('Frequency')
        axes[0, 1].legend()
        
        # Plot 3: Feature importance for outliers
        feature_importance = np.abs(pca.components_).mean(axis=0)
        feature_df = pd.DataFrame({
            'Feature': self.numeric_features,
            'Importance': feature_importance
        }).sort_values('Importance', ascending=True)
        
        y_pos = np.arange(len(feature_df.tail(10)))
        axes[1, 0].barh(y_pos, feature_df.tail(10)['Importance'], color='lightcoral')
        axes[1, 0].set_yticks(y_pos)
        axes[1, 0].set_yticklabels(feature_df.tail(10)['Feature'], fontsize=8)
        axes[1, 0].set_title('Top 10 Features for Outlier Detection')
        axes[1, 0].set_xlabel('Average Absolute Loading')
        
        # Plot 4: Outliers by user
        if 'user_id' in self.df.columns:
            user_outliers = self.df.loc[outlier_data.index].groupby('user_id').apply(
                lambda x: sum(outlier_labels[outlier_data.index.get_loc(idx)] == -1 for idx in x.index)
            ).sort_values(ascending=False)
            
            axes[1, 1].bar(range(len(user_outliers)), user_outliers.values, color='orange', alpha=0.7)
            axes[1, 1].set_title('Outliers by User')
            axes[1, 1].set_xlabel('User (sorted by outlier count)')
            axes[1, 1].set_ylabel('Number of Outliers')
            axes[1, 1].tick_params(axis='x', which='both', bottom=False, labelbottom=False)
        
        plt.tight_layout()
        
        if save_path:
            plt.savefig(save_path, dpi=300, bbox_inches='tight')
            print(f"Outlier analysis plot saved to: {save_path}")
            
        plt.show()
        
        return outlier_data_copy, iso_forest
    
    def clustering_analysis(self, n_clusters=3, figsize=(12, 8), save_path=None):
        """Perform clustering analysis"""
        if self.df is None or not self.numeric_features:
            print("No numeric data available")
            return
            
        # Prepare data
        cluster_data = self.df[self.numeric_features].dropna()
        if len(cluster_data) == 0:
            print("No complete records for clustering")
            return
            
        # Standardize features
        scaler = StandardScaler()
        features_scaled = scaler.fit_transform(cluster_data)
        
        # Perform K-means clustering
        kmeans = KMeans(n_clusters=n_clusters, random_state=42, n_init=10)
        cluster_labels = kmeans.fit_predict(features_scaled)
        
        # PCA for visualization
        pca = PCA(n_components=2)
        pca_result = pca.fit_transform(features_scaled)
        
        # Create plots
        fig, axes = plt.subplots(2, 2, figsize=figsize)
        
        # Plot 1: Clustering result
        scatter = axes[0, 0].scatter(pca_result[:, 0], pca_result[:, 1], 
                                   c=cluster_labels, cmap='tab10', alpha=0.7)
        axes[0, 0].set_title(f'K-Means Clustering (k={n_clusters})')
        axes[0, 0].set_xlabel(f'PC1 ({pca.explained_variance_ratio_[0]:.2%})')
        axes[0, 0].set_ylabel(f'PC2 ({pca.explained_variance_ratio_[1]:.2%})')
        
        # Plot cluster centers
        centers_pca = pca.transform(kmeans.cluster_centers_)
        axes[0, 0].scatter(centers_pca[:, 0], centers_pca[:, 1], 
                          c='red', marker='x', s=200, linewidths=3, label='Centroids')
        axes[0, 0].legend()
        
        # Plot 2: Cluster sizes
        unique, counts = np.unique(cluster_labels, return_counts=True)
        axes[0, 1].bar(unique, counts, color='lightgreen', alpha=0.7)
        axes[0, 1].set_title('Cluster Sizes')
        axes[0, 1].set_xlabel('Cluster')
        axes[0, 1].set_ylabel('Number of Points')
        
        # Plot 3: Elbow method for optimal k
        inertias = []
        k_range = range(1, min(11, len(cluster_data)//2))
        for k in k_range:
            kmeans_k = KMeans(n_clusters=k, random_state=42, n_init=10)
            kmeans_k.fit(features_scaled)
            inertias.append(kmeans_k.inertia_)
            
        axes[1, 0].plot(k_range, inertias, 'bo-', linewidth=2, markersize=8)
        axes[1, 0].axvline(x=n_clusters, color='red', linestyle='--', alpha=0.7, label=f'Selected k={n_clusters}')
        axes[1, 0].set_title('Elbow Method for Optimal k')
        axes[1, 0].set_xlabel('Number of Clusters (k)')
        axes[1, 0].set_ylabel('Inertia')
        axes[1, 0].legend()
        axes[1, 0].grid(True, alpha=0.3)
        
        # Plot 4: Cluster characteristics heatmap
        cluster_means = pd.DataFrame(features_scaled).groupby(cluster_labels).mean()
        cluster_means.columns = self.numeric_features
        
        sns.heatmap(cluster_means.T, annot=True, cmap='RdYlBu_r', center=0, 
                   ax=axes[1, 1], cbar_kws={"shrink": .8}, fmt='.2f')
        axes[1, 1].set_title('Cluster Characteristics\n(Standardized Features)')
        axes[1, 1].set_xlabel('Cluster')
        
        plt.tight_layout()
        
        if save_path:
            plt.savefig(save_path, dpi=300, bbox_inches='tight')
            print(f"Clustering analysis plot saved to: {save_path}")
            
        plt.show()
        
        # Print cluster statistics
        print(f"Clustering Results:")
        print(f"Number of clusters: {n_clusters}")
        print(f"Inertia: {kmeans.inertia_:.2f}")
        
        for i in range(n_clusters):
            cluster_size = sum(cluster_labels == i)
            print(f"Cluster {i}: {cluster_size} points ({cluster_size/len(cluster_data)*100:.1f}%)")
        
        return kmeans, cluster_labels, scaler, pca
    
    def user_behavior_analysis(self, figsize=(15, 10), save_path=None):
        """Analyze behavior patterns across users"""
        if self.df is None:
            print("No data loaded")
            return
            
        # User-level aggregation
        user_stats = self.df.groupby('user_id')[self.numeric_features].agg(['mean', 'std', 'count']).reset_index()
        user_stats.columns = ['user_id'] + ['_'.join(col).strip() for col in user_stats.columns[1:]]
        
        # Select key behavioral metrics for visualization
        key_metrics = [
            'total_app_interactions_mean',
            'phone_unlocks_mean', 
            'estimated_screen_time_mean',
            'physical_activity_duration_mean',
            'social_apps_usage_mean'
        ]
        
        available_metrics = [m for m in key_metrics if m in user_stats.columns]
        
        if not available_metrics:
            print("No key metrics available for user analysis")
            return
            
        fig, axes = plt.subplots(2, 3, figsize=figsize)
        axes = axes.flatten()
        
        # Plot distributions for each metric
        for i, metric in enumerate(available_metrics):
            if i < len(axes):
                axes[i].hist(user_stats[metric].dropna(), bins=10, alpha=0.7, 
                           color='skyblue', edgecolor='black')
                axes[i].set_title(metric.replace('_', ' ').title())
                axes[i].set_ylabel('Number of Users')
                axes[i].grid(True, alpha=0.3)
        
        # User comparison radar chart (if we have enough metrics)
        if len(available_metrics) >= 3:
            from math import pi
            
            # Select top 5 users by data availability
            data_completeness = user_stats[[col for col in user_stats.columns if '_count' in col]].sum(axis=1)
            top_users = user_stats.loc[data_completeness.nlargest(5).index]
            
            # Normalize metrics for radar chart
            metrics_normalized = top_users[available_metrics[:5]].copy()
            for col in metrics_normalized.columns:
                max_val = metrics_normalized[col].max()
                if max_val > 0:
                    metrics_normalized[col] = metrics_normalized[col] / max_val
            
            # Radar chart
            if len(axes) > len(available_metrics):
                ax = axes[len(available_metrics)]
                
                angles = [n / len(available_metrics[:5]) * 2 * pi for n in range(len(available_metrics[:5]))]
                angles += angles[:1]  # Complete the circle
                
                for idx, (_, user) in enumerate(top_users.iterrows()):
                    values = metrics_normalized.loc[user.name, available_metrics[:5]].fillna(0).tolist()
                    values += values[:1]  # Complete the circle
                    
                    ax.plot(angles, values, 'o-', linewidth=2, 
                           label=f"User {user['user_id']}", alpha=0.7)
                    ax.fill(angles, values, alpha=0.1)
                
                ax.set_xticks(angles[:-1])
                ax.set_xticklabels([m.split('_')[0] for m in available_metrics[:5]])
                ax.set_ylim(0, 1)
                ax.set_title('User Behavior Comparison\n(Top 5 Users by Data Availability)')
                ax.legend(bbox_to_anchor=(1.1, 1.1))
                ax.grid(True)
        
        # Remove empty subplots
        for j in range(len(available_metrics), len(axes)):
            fig.delaxes(axes[j])
            
        plt.tight_layout()
        
        if save_path:
            plt.savefig(save_path, dpi=300, bbox_inches='tight')
            print(f"User behavior analysis plot saved to: {save_path}")
            
        plt.show()
        
        return user_stats
    
    def temporal_analysis(self, figsize=(15, 8), save_path=None):
        """Analyze temporal patterns in the data"""
        if self.df is None or 'date' not in self.df.columns:
            print("No temporal data available")
            return
            
        # Convert date to datetime
        df_temp = self.df.copy()
        df_temp['date'] = pd.to_datetime(df_temp['date'], format='%d-%m-%Y')
        df_temp['day_of_week'] = df_temp['date'].dt.day_name()
        df_temp['week'] = df_temp['date'].dt.isocalendar().week
        
        # Daily aggregations
        daily_stats = df_temp.groupby('date')[self.numeric_features].mean()
        
        # Key metrics for temporal analysis
        temporal_metrics = [
            'total_app_interactions',
            'phone_unlocks',
            'physical_activity_duration',
            'estimated_screen_time'
        ]
        
        available_temporal = [m for m in temporal_metrics if m in daily_stats.columns]
        
        fig, axes = plt.subplots(2, 2, figsize=figsize)
        axes = axes.flatten()
        
        # Time series plots
        for i, metric in enumerate(available_temporal[:4]):
            if i < len(axes):
                daily_stats[metric].plot(ax=axes[i], color='steelblue', alpha=0.7, linewidth=1.5)
                axes[i].set_title(f'{metric.replace("_", " ").title()} Over Time')
                axes[i].set_ylabel(metric.replace("_", " ").title())
                axes[i].grid(True, alpha=0.3)
                axes[i].tick_params(axis='x', rotation=45)
        
        plt.tight_layout()
        
        if save_path:
            plt.savefig(save_path, dpi=300, bbox_inches='tight')
            print(f"Temporal analysis plot saved to: {save_path}")
            
        plt.show()
        
        # Day of week analysis
        if len(available_temporal) > 0:
            dow_stats = df_temp.groupby('day_of_week')[available_temporal[0]].mean()
            day_order = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']
            dow_stats = dow_stats.reindex([day for day in day_order if day in dow_stats.index])
            
            plt.figure(figsize=(10, 6))
            dow_stats.plot(kind='bar', color='lightcoral', alpha=0.8)
            plt.title(f'{available_temporal[0].replace("_", " ").title()} by Day of Week')
            plt.ylabel(available_temporal[0].replace("_", " ").title())
            plt.xticks(rotation=45)
            plt.grid(True, alpha=0.3)
            plt.tight_layout()
            
            if save_path:
                dow_path = save_path.replace('.png', '_dow.png')
                plt.savefig(dow_path, dpi=300, bbox_inches='tight')
                print(f"Day of week analysis saved to: {dow_path}")
                
            plt.show()
        
        return daily_stats
    
    def generate_full_report(self, output_dir='analysis_output'):
        """Generate a complete analysis report with all visualizations"""
        import os
        
        # Create output directory
        os.makedirs(output_dir, exist_ok=True)
        
        print("Generating comprehensive StudentLife analysis report...")
        
        # 1. Data summary
        print("\n1. Generating data summary...")
        self.data_summary()
        
        # 2. Correlation analysis
        print("\n2. Generating correlation analysis...")
        self.correlation_analysis(save_path=os.path.join(output_dir, 'correlation_matrix.png'))
        
        # 3. PCA analysis
        print("\n3. Generating PCA analysis...")
        self.pca_analysis(save_path=os.path.join(output_dir, 'pca_analysis.png'))
        
        # 4. Outlier detection
        print("\n4. Generating outlier detection...")
        self.outlier_detection(save_path=os.path.join(output_dir, 'outlier_detection.png'))
        
        # 5. Clustering analysis
        print("\n5. Generating clustering analysis...")
        self.clustering_analysis(save_path=os.path.join(output_dir, 'clustering_analysis.png'))
        
        # 6. User behavior analysis
        print("\n6. Generating user behavior analysis...")
        self.user_behavior_analysis(save_path=os.path.join(output_dir, 'user_behavior.png'))
        
        # 7. Temporal analysis
        print("\n7. Generating temporal analysis...")
        self.temporal_analysis(save_path=os.path.join(output_dir, 'temporal_analysis.png'))
        
        print(f"\nComplete analysis report generated in: {output_dir}")


def main():
    """Main function for command-line usage"""
    import argparse
    
    parser = argparse.ArgumentParser(description='Analyze StudentLife Dataset')
    parser.add_argument('dataset_path', help='Path to processed StudentLife dataset CSV')
    parser.add_argument('-o', '--output', default='analysis_output', 
                       help='Output directory for analysis plots')
    parser.add_argument('--full-report', action='store_true',
                       help='Generate full analysis report')
    
    args = parser.parse_args()
    
    # Create analyzer
    analyzer = StudentLifeAnalyzer(args.dataset_path)
    
    if args.full_report:
        analyzer.generate_full_report(args.output)
    else:
        # Just show data summary
        analyzer.data_summary()


if __name__ == '__main__':
    main()