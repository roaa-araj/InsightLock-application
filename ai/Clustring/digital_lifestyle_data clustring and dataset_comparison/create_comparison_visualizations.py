#!/usr/bin/env python3
"""
Clustering Comparison Visualization
Creates visual comparisons between StudentLife and Digital Lifestyle datasets
"""

import matplotlib.pyplot as plt
import seaborn as sns
import pandas as pd
import numpy as np
from datetime import datetime

def create_comparison_visualizations():
    """Create comparison charts for the two datasets"""
    
    print("📊 Creating Clustering Comparison Visualizations")
    print("=" * 60)
    
    # Set style
    plt.style.use('default')
    sns.set_palette("husl")
    
    # Data for comparison
    datasets = ['StudentLife', 'Digital Lifestyle']
    silhouette_scores = [0.5221, 0.4508]
    davies_bouldin_scores = [0.5896, 0.9459]
    sample_sizes = [2870, 3500]
    
    # Create figure with subplots
    fig = plt.figure(figsize=(16, 12))
    
    # 1. Silhouette Score Comparison
    ax1 = plt.subplot(2, 3, 1)
    bars1 = plt.bar(datasets, silhouette_scores, 
                    color=['#2E86AB', '#A23B72'], alpha=0.8, edgecolor='black')
    plt.title('Silhouette Score Comparison', fontsize=14, fontweight='bold')
    plt.ylabel('Silhouette Score', fontsize=12)
    plt.ylim(0, 0.6)
    
    # Add value labels
    for bar, score in zip(bars1, silhouette_scores):
        plt.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 0.01,
                f'{score:.4f}', ha='center', va='bottom', fontweight='bold')
    
    # Add quality indicators
    plt.axhline(y=0.5, color='green', linestyle='--', alpha=0.7, label='Good Quality (>0.5)')
    plt.axhline(y=0.3, color='orange', linestyle='--', alpha=0.7, label='Moderate Quality (>0.3)')
    plt.legend(fontsize=10)
    
    # 2. Davies-Bouldin Score Comparison (lower is better)
    ax2 = plt.subplot(2, 3, 2)
    bars2 = plt.bar(datasets, davies_bouldin_scores, 
                    color=['#2E86AB', '#A23B72'], alpha=0.8, edgecolor='black')
    plt.title('Davies-Bouldin Score\\n(Lower is Better)', fontsize=14, fontweight='bold')
    plt.ylabel('Davies-Bouldin Score', fontsize=12)
    
    # Add value labels
    for bar, score in zip(bars2, davies_bouldin_scores):
        plt.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 0.02,
                f'{score:.4f}', ha='center', va='bottom', fontweight='bold')
    
    # 3. Dataset Size Comparison
    ax3 = plt.subplot(2, 3, 3)
    bars3 = plt.bar(datasets, sample_sizes, 
                    color=['#2E86AB', '#A23B72'], alpha=0.8, edgecolor='black')
    plt.title('Dataset Size Comparison', fontsize=14, fontweight='bold')
    plt.ylabel('Number of Samples', fontsize=12)
    
    # Add value labels
    for bar, size in zip(bars3, sample_sizes):
        plt.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 50,
                f'{size:,}', ha='center', va='bottom', fontweight='bold')
    
    # 4. Performance Radar Chart
    ax4 = plt.subplot(2, 3, 4, projection='polar')
    
    # Normalize metrics for radar chart (0-1 scale)
    metrics = ['Silhouette\\nScore', 'Separation\\n(1-Davies-B)', 'Dataset\\nSize']
    
    # Normalize values
    studentlife_normalized = [
        silhouette_scores[0],  # Already 0-1
        1 - davies_bouldin_scores[0],  # Invert Davies-Bouldin (higher is better)
        sample_sizes[0] / max(sample_sizes)  # Normalize size
    ]
    
    digital_lifestyle_normalized = [
        silhouette_scores[1],
        1 - davies_bouldin_scores[1],
        sample_sizes[1] / max(sample_sizes)
    ]
    
    # Add angles for radar
    angles = np.linspace(0, 2 * np.pi, len(metrics), endpoint=False).tolist()
    angles += angles[:1]  # Complete the circle
    
    studentlife_normalized += studentlife_normalized[:1]
    digital_lifestyle_normalized += digital_lifestyle_normalized[:1]
    
    ax4.plot(angles, studentlife_normalized, 'o-', linewidth=2, label='StudentLife', color='#2E86AB')
    ax4.fill(angles, studentlife_normalized, alpha=0.25, color='#2E86AB')
    
    ax4.plot(angles, digital_lifestyle_normalized, 'o-', linewidth=2, label='Digital Lifestyle', color='#A23B72')
    ax4.fill(angles, digital_lifestyle_normalized, alpha=0.25, color='#A23B72')
    
    ax4.set_xticks(angles[:-1])
    ax4.set_xticklabels(metrics)
    ax4.set_ylim(0, 1)
    ax4.set_title('Performance Radar Chart', fontsize=14, fontweight='bold', pad=20)
    ax4.legend(loc='upper right', bbox_to_anchor=(1.2, 1.0))
    
    # 5. Algorithm Performance Breakdown
    ax5 = plt.subplot(2, 3, 5)
    
    # Algorithm performance data
    algorithms = ['Best\\nResult', 'K-Means', 'Hierarchical', 'GMM']
    studentlife_alg_scores = [0.5221, 0.4627, 0.1741, 0.5221]  # Approximated
    digital_lifestyle_alg_scores = [0.4508, 0.1764, 0.4508, 0.1605]
    
    x = np.arange(len(algorithms))
    width = 0.35
    
    bars1 = ax5.bar(x - width/2, studentlife_alg_scores, width, 
                    label='StudentLife', color='#2E86AB', alpha=0.8)
    bars2 = ax5.bar(x + width/2, digital_lifestyle_alg_scores, width,
                    label='Digital Lifestyle', color='#A23B72', alpha=0.8)
    
    ax5.set_ylabel('Silhouette Score')
    ax5.set_title('Algorithm Performance Comparison')
    ax5.set_xticks(x)
    ax5.set_xticklabels(algorithms)
    ax5.legend()
    ax5.set_ylim(0, 0.6)
    
    # Add value labels
    for bars in [bars1, bars2]:
        for bar in bars:
            height = bar.get_height()
            ax5.text(bar.get_x() + bar.get_width()/2., height + 0.01,
                    f'{height:.3f}', ha='center', va='bottom', fontsize=9)
    
    # 6. Summary Statistics
    ax6 = plt.subplot(2, 3, 6)
    ax6.axis('off')
    
    # Create summary table
    summary_data = [
        ['Dataset', 'StudentLife', 'Digital Lifestyle'],
        ['Samples', '2,870', '3,500'],
        ['Features', '29', '29'],
        ['Best Algorithm', 'GMM', 'Hierarchical'],
        ['Silhouette Score', '0.5221', '0.4508'],
        ['Quality Level', 'Good', 'Moderate'],
        ['Performance Gap', '+15.8%', 'Baseline']
    ]
    
    table = ax6.table(cellText=summary_data[1:], colLabels=summary_data[0],
                     cellLoc='center', loc='center', bbox=[0, 0, 1, 1])
    table.auto_set_font_size(False)
    table.set_fontsize(10)
    table.scale(1, 2)
    
    # Color header
    for i in range(len(summary_data[0])):
        table[(0, i)].set_facecolor('#E8E8E8')
        table[(0, i)].set_text_props(weight='bold')
    
    # Color winner cells
    table[(4, 1)].set_facecolor('#90EE90')  # StudentLife silhouette (winner)
    table[(5, 1)].set_facecolor('#90EE90')  # StudentLife quality (winner)
    
    ax6.set_title('Comparison Summary', fontsize=14, fontweight='bold', pad=20)
    
    # Overall title
    fig.suptitle('StudentLife vs Digital Lifestyle: Clustering Performance Comparison\\n' +
                f'Analysis Date: {datetime.now().strftime("%Y-%m-%d")}',
                fontsize=16, fontweight='bold', y=0.98)
    
    plt.tight_layout()
    plt.subplots_adjust(top=0.93)
    
    # Save the plot
    output_file = f"clustering_comparison_visualization_{datetime.now().strftime('%Y%m%d_%H%M%S')}.png"
    plt.savefig(output_file, dpi=300, bbox_inches='tight', facecolor='white')
    
    print(f"📊 Visualization saved to: {output_file}")
    return output_file

def create_performance_summary():
    """Create a simple performance summary chart"""
    
    print("\\n📈 Creating Performance Summary Chart...")
    
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(12, 5))
    
    # Performance comparison
    datasets = ['StudentLife', 'Digital Lifestyle']
    scores = [0.5221, 0.4508]
    colors = ['#2E86AB', '#A23B72']
    
    # Bar chart
    bars = ax1.bar(datasets, scores, color=colors, alpha=0.8, edgecolor='black', linewidth=2)
    ax1.set_ylabel('Silhouette Score', fontsize=12, fontweight='bold')
    ax1.set_title('Clustering Performance Comparison', fontsize=14, fontweight='bold')
    ax1.set_ylim(0, 0.6)
    
    # Add value labels and quality indicators
    for bar, score in zip(bars, scores):
        ax1.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 0.01,
                f'{score:.4f}', ha='center', va='bottom', fontweight='bold', fontsize=12)
    
    # Quality thresholds
    ax1.axhline(y=0.5, color='green', linestyle='--', alpha=0.7, label='Good (≥0.5)')
    ax1.axhline(y=0.3, color='orange', linestyle='--', alpha=0.7, label='Moderate (≥0.3)')
    ax1.legend()
    
    # Performance difference
    difference = scores[0] - scores[1]
    percentage = (difference / scores[1]) * 100
    
    ax2.text(0.5, 0.7, f'Performance Gap:\\n+{difference:.4f}', 
             ha='center', va='center', fontsize=16, fontweight='bold',
             bbox=dict(boxstyle="round,pad=0.3", facecolor='lightblue', alpha=0.7))
    
    ax2.text(0.5, 0.5, f'Percentage Improvement:\\n+{percentage:.1f}%', 
             ha='center', va='center', fontsize=14, fontweight='bold',
             bbox=dict(boxstyle="round,pad=0.3", facecolor='lightgreen', alpha=0.7))
    
    ax2.text(0.5, 0.3, f'Winner: StudentLife\\n(Enhanced Preprocessing)', 
             ha='center', va='center', fontsize=12, fontweight='bold',
             bbox=dict(boxstyle="round,pad=0.3", facecolor='gold', alpha=0.7))
    
    ax2.set_xlim(0, 1)
    ax2.set_ylim(0, 1)
    ax2.axis('off')
    ax2.set_title('Performance Analysis', fontsize=14, fontweight='bold')
    
    plt.tight_layout()
    
    summary_file = f"performance_summary_{datetime.now().strftime('%Y%m%d_%H%M%S')}.png"
    plt.savefig(summary_file, dpi=300, bbox_inches='tight', facecolor='white')
    
    print(f"📈 Performance summary saved to: {summary_file}")
    return summary_file

def main():
    """Create all comparison visualizations"""
    
    print("🎨 Creating Clustering Comparison Visualizations")
    print("=" * 70)
    print(f"Started at: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    
    try:
        # Create comprehensive comparison
        viz_file = create_comparison_visualizations()
        
        # Create performance summary
        summary_file = create_performance_summary()
        
        print(f"\\n✅ All visualizations created successfully!")
        print(f"   📊 Comprehensive comparison: {viz_file}")
        print(f"   📈 Performance summary: {summary_file}")
        print(f"⏰ Completed at: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
        
    except Exception as e:
        print(f"❌ Visualization creation failed: {e}")
        import traceback
        traceback.print_exc()

if __name__ == "__main__":
    main()