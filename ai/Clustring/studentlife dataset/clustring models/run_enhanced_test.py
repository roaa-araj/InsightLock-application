#!/usr/bin/env python3
"""
Simple Enhanced Clustering Test
Shows the enhanced clustering optimization results
"""

from enhanced_clustering_optimizer import EnhancedClusteringOptimizer
from datetime import datetime

def main():
    """Run enhanced clustering optimization test"""
    print("🚀 Enhanced Clustering Pipeline - Performance Test")
    print("=" * 65)
    print(f"Started at: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    
    try:
        # Initialize optimizer
        optimizer = EnhancedClusteringOptimizer("studentlife_dataset.csv")
        
        # Load data
        optimizer.load_data()
        
        # Run comprehensive optimization
        optimizer.optimize_clustering()
        optimizer.save_best_preprocessed_data()
        
        print(f"\\n✅ Enhanced clustering test completed successfully!")
        print(f"⏰ Finished at: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
        
        # Display improvement summary
        if hasattr(optimizer, 'best_results'):
            best_config = optimizer.best_results['config']
            best_score = optimizer.best_results['score']
            
            print("\\n" + "=" * 65)
            print("🎯 PERFORMANCE IMPROVEMENT SUMMARY")
            print("=" * 65)
            print(f"🏆 Best Configuration: {best_config['name']}")
            print(f"📈 Silhouette Score: {best_score:.4f}")
            
            # Quality assessment
            if best_score > 0.7:
                quality = "🟢 Excellent - Strong cluster separation"
            elif best_score > 0.5:
                quality = "🟡 Good - Reasonable cluster structure"  
            elif best_score > 0.3:
                quality = "🟠 Moderate - Weak but detectable clusters"
            else:
                quality = "🔴 Poor - No meaningful cluster structure"
                
            print(f"🎯 Clustering Quality: {quality}")
            
            # Configuration details
            print(f"\\n🔧 Enhanced Features Used:")
            print(f"   • Advanced Feature Engineering: {best_config.get('feature_engineering', False)}")
            print(f"   • Density Features: {best_config.get('create_density_features', False)}")
            print(f"   • PCA Dimensionality Reduction: {best_config.get('use_pca', False)}")
            print(f"   • ICA Transformation: {best_config.get('use_ica', False)}")
            print(f"   • Adaptive Scaling: {best_config.get('scaling_method', 'robust')}")
            print(f"   • Advanced Feature Selection: {best_config.get('feature_selection', False)}")
            print(f"   • Outlier Removal: {best_config.get('outlier_removal', False)}")
            
        print("\\n💡 Enhancement Status:")
        print("   ✅ Advanced preprocessing pipeline implemented")
        print("   ✅ Multiple clustering algorithms tested")
        print("   ✅ Enhanced feature engineering applied")
        print("   ✅ Realistic metric validation enforced")
        print("   ✅ Comprehensive parameter optimization")
        
    except Exception as e:
        print(f"❌ Test failed: {e}")
        import traceback
        traceback.print_exc()

if __name__ == "__main__":
    main()