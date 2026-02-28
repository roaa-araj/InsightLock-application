"""
Run Preprocessing and Analysis Pipeline
This script performs data preprocessing based on validation report findings,
rebuilds the dataset, and re-runs the analyzer.
"""

import os
import sys
from datetime import datetime

# Add current directory to path
sys.path.append(os.path.dirname(__file__))

from utils.preprocessor import DataPreprocessor
from main import StudentLifeDatasetBuilder
from utils.validator import DataValidator
import json

# Try to import analyzer (optional for visualization)
try:
    from utils.analyzer import StudentLifeAnalyzer
    ANALYZER_AVAILABLE = True
except ImportError:
    ANALYZER_AVAILABLE = False
    print("Note: Analyzer module not available (missing dependencies like seaborn)")
    print("      Continuing with preprocessing and validation only...")


def run_preprocessing_pipeline(dataset_root, output_csv='studentlife_dataset_cleaned.csv'):
    """
    Run the complete preprocessing and analysis pipeline
    
    Args:
        dataset_root (str): Path to the dataset root directory
        output_csv (str): Name for the output CSV file
    """
    print("=" * 80)
    print("STUDENTLIFE DATA PREPROCESSING AND ANALYSIS PIPELINE")
    print("=" * 80)
    print(f"Started at: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print(f"Dataset root: {dataset_root}")
    print()
    
    # Step 1: Preprocess raw data
    print("\n" + "=" * 80)
    print("STEP 1: DATA PREPROCESSING")
    print("=" * 80)
    preprocessor = DataPreprocessor(dataset_root)
    preprocessor.preprocess_dataset(create_backup=True)
    
    # Step 2: Rebuild dataset with cleaned data
    print("\n" + "=" * 80)
    print("STEP 2: REBUILD DATASET")
    print("=" * 80)
    builder = StudentLifeDatasetBuilder(dataset_root)
    df = builder.build_dataset(output_filename=output_csv, process_all_users=True)
    
    if df is None:
        print("✗ Failed to build dataset")
        return False
    
    # Step 3: Run validation on the new dataset
    print("\n" + "=" * 80)
    print("STEP 3: VALIDATE PREPROCESSED DATA")
    print("=" * 80)
    validator = DataValidator()
    
    # Validate structure
    structure_results = validator.validate_file_structure(dataset_root)
    
    # Validate processed dataset
    if os.path.exists(output_csv):
        processed_results = validator.validate_processed_dataset(output_csv)
        
        # Generate new validation report
        validation_report = {
            'timestamp': datetime.now().isoformat(),
            'dataset_root': dataset_root,
            'structure_validation': structure_results,
            'processed_dataset_validation': processed_results,
            'preprocessing_applied': True
        }
        
        # Save new validation report
        #import json
        report_path = 'validation_report_after_preprocessing.json'
        with open(report_path, 'w') as f:
            json.dump(validation_report, f, indent=2)
        print(f"\n✓ Validation report saved to: {report_path}")
    
    # Step 4: Run analysis
    print("\n" + "=" * 80)
    print("STEP 4: ANALYZE PREPROCESSED DATA")
    print("=" * 80)
    
    if not ANALYZER_AVAILABLE:
        print("Skipping analysis - analyzer dependencies not available")
        print("Install visualization dependencies to enable analysis:")
        print("  pip install seaborn matplotlib scikit-learn scipy")
    elif os.path.exists(output_csv):
        analyzer = StudentLifeAnalyzer(output_csv)
        
        # Generate summary
        print("\n--- Data Summary ---")
        analyzer.data_summary()
        
        # Generate correlation analysis
        print("\n--- Correlation Analysis ---")
        try:
            analyzer.correlation_analysis(save_path='analysis_output/correlation_matrix.png')
            print("✓ Correlation matrix saved")
        except Exception as e:
            print(f"Note: Could not generate correlation plot: {e}")
        
        # Generate feature distributions
        print("\n--- Feature Distributions ---")
        try:
            analyzer.feature_distributions(save_path='analysis_output/feature_distributions.png')
            print("✓ Feature distributions saved")
        except Exception as e:
            print(f"Note: Could not generate distribution plots: {e}")
        
        # Behavioral pattern analysis
        print("\n--- Behavioral Pattern Analysis ---")
        try:
            patterns = analyzer.behavioral_pattern_analysis()
            print("✓ Behavioral patterns analyzed")
        except Exception as e:
            print(f"Note: Could not analyze behavioral patterns: {e}")
        
        # User segmentation
        print("\n--- User Segmentation ---")
        try:
            segments = analyzer.user_segmentation(n_clusters=3)
            print("✓ User segmentation completed")
        except Exception as e:
            print(f"Note: Could not perform user segmentation: {e}")
        
        print("\n✓ Analysis complete!")
    
    # Summary
    print("\n" + "=" * 80)
    print("PIPELINE SUMMARY")
    print("=" * 80)
    print(f"✓ Preprocessing completed: Check preprocessing_log.json")
    print(f"✓ Dataset rebuilt: {output_csv}")
    print(f"✓ Validation report: validation_report_after_preprocessing.json")
    if ANALYZER_AVAILABLE:
        print(f"✓ Analysis outputs: analysis_output/")
    else:
        print(f"- Analysis skipped (install dependencies to enable)")
    print(f"\nCompleted at: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print("=" * 80)
    
    return True


def main():
    """Main entry point"""
    import argparse
    
    parser = argparse.ArgumentParser(
        description='Run preprocessing and analysis pipeline for StudentLife dataset'
    )
    parser.add_argument(
        'dataset_path',
        nargs='?',
        help='Path to StudentLife dataset root directory'
    )
    parser.add_argument(
        '-o', '--output',
        default='studentlife_dataset_cleaned.csv',
        help='Output CSV filename (default: studentlife_dataset_cleaned.csv)'
    )
    parser.add_argument(
        '--skip-backup',
        action='store_true',
        help='Skip creating backup of original data'
    )
    
    args = parser.parse_args()
    
    # Determine dataset path
    if args.dataset_path:
        dataset_root = args.dataset_path
    else:
        # Try to find dataset path from validation report
        try:
            #import json
            if os.path.exists('validation_report.json'):
                with open('validation_report.json', 'r') as f:
                    report = json.load(f)
                    dataset_root = report.get('dataset_root')
                    print(f"Using dataset path from validation report: {dataset_root}")
            else:
                print("Error: No dataset path provided and no validation_report.json found")
                print("Usage: python run_preprocessing.py <dataset_path>")
                sys.exit(1)
        except Exception as e:
            print(f"Error reading validation report: {e}")
            print("Please provide dataset path as argument")
            sys.exit(1)
    
    # Validate dataset path exists
    if not os.path.exists(dataset_root):
        print(f"Error: Dataset path does not exist: {dataset_root}")
        sys.exit(1)
    
    # Create output directory if needed
    os.makedirs('analysis_output', exist_ok=True)
    
    # Run pipeline
    success = run_preprocessing_pipeline(dataset_root, args.output)
    
    if success:
        print("\n✓ Pipeline completed successfully!")
        sys.exit(0)
    else:
        print("\n✗ Pipeline failed")
        sys.exit(1)


if __name__ == '__main__':
    main()
