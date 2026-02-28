"""
Run the complete pipeline for Teen Phone Addiction Dataset Analysis
This script runs both preprocessing and ML classification in sequence.
"""

import subprocess
import sys
import os

def run_script(script_name, description):
    """Run a Python script and handle errors."""
    print("\n" + "="*80)
    print(f"RUNNING: {description}")
    print("="*80)
    
    try:
        result = subprocess.run([sys.executable, script_name], 
                              capture_output=False, 
                              text=True, 
                              check=True)
        print(f"\n✓ {description} completed successfully!")
        return True
    except subprocess.CalledProcessError as e:
        print(f"\n✗ Error running {script_name}")
        print(f"Error: {e}")
        return False
    except Exception as e:
        print(f"\n✗ Unexpected error: {e}")
        return False

def main():
    """Run the complete pipeline."""
    print("="*80)
    print("TEEN PHONE ADDICTION DATASET - COMPLETE ML PIPELINE")
    print("="*80)
    
    # Check if dataset exists
    if not os.path.exists('teen_phone_addiction_dataset.csv'):
        print("\n✗ Error: Dataset file 'teen_phone_addiction_dataset.csv' not found!")
        print("Please ensure the dataset is in the current directory.")
        sys.exit(1)
    
    # Step 1: Preprocessing
    success = run_script('preprocessing.py', 'Data Preprocessing')
    if not success:
        print("\n✗ Pipeline stopped due to preprocessing error.")
        sys.exit(1)
    
    # Step 2: ML Classification
    success = run_script('ml_classification.py', 'Machine Learning Classification')
    if not success:
        print("\n✗ Pipeline stopped due to ML classification error.")
        sys.exit(1)
    
    # Success!
    print("\n" + "="*80)
    print("COMPLETE PIPELINE FINISHED SUCCESSFULLY! 🎉")
    print("="*80)
    print("\nGenerated outputs:")
    print("  preprocessed_data.csv")
    print("  visualizations/")
    print("  ml_results/")
    print("\nCheck the following files for results:")
    print("  ml_results/results_summary.txt")
    print("  ml_results/results_comparison.csv")
    print("\n" + "="*80)

if __name__ == "__main__":
    main()
