#!/usr/bin/env python3
"""Quick clustering analysis with 4 clusters"""
import pandas as pd
import numpy as np
from sklearn.preprocessing import RobustScaler, LabelEncoder
from sklearn.cluster import KMeans, AgglomerativeClustering
from sklearn.mixture import GaussianMixture
from sklearn.metrics import silhouette_score, davies_bouldin_score, calinski_harabasz_score
import warnings
warnings.filterwarnings('ignore')

print('=' * 70)
print('🚀 Digital Lifestyle Dataset - 4 Clusters Analysis')
print('=' * 70)
print('📊 Loading Digital Lifestyle Dataset...')

# Load data
data = pd.read_csv('digital_lifestyle_data.csv')
print(f'   Dataset shape: {data.shape}')

# Preprocess
if 'id' in data.columns:
    data = data.drop('id', axis=1)

# Encode categorical features
for col in data.select_dtypes(include=['object', 'category']).columns:
    le = LabelEncoder()
    data[col] = le.fit_transform(data[col].astype(str))

# Scale data
scaler = RobustScaler()
scaled_data = scaler.fit_transform(data)

print('\n🚀 Running Clustering Algorithms with 4 Clusters')
print('=' * 70)

results = []

# K-Means
print('\n🔵 K-Means Clustering')
for init in ['k-means++', 'random']:
    kmeans = KMeans(n_clusters=4, init=init, n_init=20, random_state=42)
    labels = kmeans.fit_predict(scaled_data)
    sil = silhouette_score(scaled_data, labels)
    db = davies_bouldin_score(scaled_data, labels)
    ch = calinski_harabasz_score(scaled_data, labels)
    results.append({
        'Algorithm': 'K-Means',
        'Config': init,
        'Silhouette': sil,
        'Davies-Bouldin': db,
        'Calinski-Harabasz': ch,
        'labels': labels
    })
    print(f'   ✓ K-Means ({init}): Silhouette = {sil:.4f}, Davies-Bouldin = {db:.4f}')

# Hierarchical
print('\n🔶 Hierarchical Clustering')
for linkage in ['ward', 'complete', 'average']:
    hier = AgglomerativeClustering(n_clusters=4, linkage=linkage)
    labels = hier.fit_predict(scaled_data)
    sil = silhouette_score(scaled_data, labels)
    db = davies_bouldin_score(scaled_data, labels)
    ch = calinski_harabasz_score(scaled_data, labels)
    results.append({
        'Algorithm': 'Hierarchical',
        'Config': linkage,
        'Silhouette': sil,
        'Davies-Bouldin': db,
        'Calinski-Harabasz': ch,
        'labels': labels
    })
    print(f'   ✓ Hierarchical ({linkage}): Silhouette = {sil:.4f}, Davies-Bouldin = {db:.4f}')

# GMM
print('\n🟡 Gaussian Mixture Models')
for cov in ['full', 'tied', 'diag', 'spherical']:
    gmm = GaussianMixture(n_components=4, covariance_type=cov, random_state=42, max_iter=200)
    gmm.fit(scaled_data)
    labels = gmm.predict(scaled_data)
    sil = silhouette_score(scaled_data, labels)
    db = davies_bouldin_score(scaled_data, labels)
    ch = calinski_harabasz_score(scaled_data, labels)
    results.append({
        'Algorithm': 'GMM',
        'Config': cov,
        'Silhouette': sil,
        'Davies-Bouldin': db,
        'Calinski-Harabasz': ch,
        'labels': labels
    })
    print(f'   ✓ GMM ({cov}): Silhouette = {sil:.4f}, Davies-Bouldin = {db:.4f}')

# Display results
print('\n' + '=' * 70)
print('🏆 CLUSTERING RESULTS SUMMARY (4 Clusters)')
print('=' * 70)

results_sorted = sorted(results, key=lambda x: x['Silhouette'], reverse=True)

print('\n📊 Results Ranked by Silhouette Score (Higher is Better):')
print(f"{'Rank':<6} {'Algorithm':<15} {'Configuration':<15} {'Silhouette':<12} {'Davies-B':<12} {'Calinski-H':<15}")
print('-' * 80)

for i, r in enumerate(results_sorted, 1):
    print(f"{i:<6} {r['Algorithm']:<15} {r['Config']:<15} {r['Silhouette']:<12.4f} {r['Davies-Bouldin']:<12.4f} {r['Calinski-Harabasz']:<15.0f}")

# Best result
best = results_sorted[0]
print(f"\n🥇 Best Algorithm: {best['Algorithm']} ({best['Config']})")
print(f"   Silhouette Score: {best['Silhouette']:.4f}")
print(f"   Davies-Bouldin Score: {best['Davies-Bouldin']:.4f} (lower is better)")
print(f"   Calinski-Harabasz Score: {best['Calinski-Harabasz']:.0f} (higher is better)")

sil = best['Silhouette']
if sil > 0.7:
    quality = '🟢 Excellent'
elif sil > 0.5:
    quality = '🟡 Good'
elif sil > 0.3:
    quality = '🟠 Moderate'
else:
    quality = '🔴 Weak'
    
print(f'   Quality Assessment: {quality}')

# Cluster distribution
print(f'\n📈 Cluster Size Distribution (Best Algorithm):')
unique, counts = np.unique(best['labels'], return_counts=True)
for cluster, count in zip(unique, counts):
    percentage = (count / len(best['labels'])) * 100
    print(f'   Cluster {cluster}: {count} samples ({percentage:.1f}%)')

print('\n✅ Analysis Complete!')
