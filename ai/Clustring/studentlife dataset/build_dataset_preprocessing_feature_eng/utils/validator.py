import pandas as pd
import numpy as np
import os
from datetime import datetime
import json

class DataValidator:
    def __init__(self):
        """Initialize Data Validator for StudentLife dataset"""
        self.validation_results = {}
        
    def validate_file_structure(self, dataset_root):
        """Validate the StudentLife dataset file structure"""
        results = {
            'structure_valid': True,
            'missing_paths': [],
            'found_files': {},
            'recommendations': []
        }
        
        # Expected paths
        expected_paths = {
            'app_usage': os.path.join(dataset_root, 'app_usage'),
            'phonelock': os.path.join(dataset_root, 'sensing', 'phonelock'), 
            'activity': os.path.join(dataset_root, 'sensing', 'activity')
        }
        
        print("=== Dataset Structure Validation ===")
        
        for data_type, path in expected_paths.items():
            if os.path.exists(path):
                files = [f for f in os.listdir(path) if f.endswith('.csv')]
                results['found_files'][data_type] = len(files)
                print(f"✓ {data_type}: {len(files)} CSV files found")
            else:
                results['structure_valid'] = False
                results['missing_paths'].append(path)
                results['found_files'][data_type] = 0
                print(f"✗ {data_type}: Path not found - {path}")
        
        # Generate recommendations
        if not results['structure_valid']:
            results['recommendations'].append("Create missing directory structure")
            results['recommendations'].append("Ensure CSV files are placed in correct directories")
        
        total_files = sum(results['found_files'].values())
        if total_files == 0:
            results['recommendations'].append("No CSV files found - check data format and location")
        elif total_files < 10:
            results['recommendations'].append("Limited data files found - consider adding more user data")
            
        return results
    
    def validate_csv_file(self, file_path, expected_columns=None, data_type='unknown'):
        """Validate individual CSV file"""
        results = {
            'file_valid': True,
            'issues': [],
            'stats': {},
            'recommendations': []
        }
        
        try:
            # Read the file
            df = pd.read_csv(file_path)
            
            # Basic statistics
            results['stats'] = {
                'rows': len(df),
                'columns': len(df.columns),
                'memory_usage': df.memory_usage(deep=True).sum(),
                'null_values': df.isnull().sum().sum(),
                'duplicate_rows': df.duplicated().sum()
            }
            
            # Check if file is empty
            if len(df) == 0:
                results['file_valid'] = False
                results['issues'].append("File is empty")
                return results
            
            # Check column count
            if len(df.columns) < 2:
                results['issues'].append(f"Insufficient columns ({len(df.columns)} found, minimum 2 expected)")
                results['recommendations'].append("Ensure CSV has timestamp and data columns")
            
            # Validate timestamps (assuming first column is timestamp)
            first_col = df.iloc[:, 0]
            try:
                # Try to convert first column to timestamp
                pd.to_numeric(first_col)
                valid_timestamps = sum(pd.to_numeric(first_col, errors='coerce').notna())
                if valid_timestamps < len(df) * 0.8:  # 80% threshold
                    results['issues'].append(f"Invalid timestamps found ({valid_timestamps}/{len(df)} valid)")
            except:
                results['issues'].append("First column doesn't appear to be numeric timestamps")
            
            # Data type specific validations
            if data_type == 'activity':
                if len(df.columns) >= 2:
                    activity_col = df.iloc[:, 1]
                    valid_activities = pd.to_numeric(activity_col, errors='coerce').notna().sum()
                    if valid_activities < len(df) * 0.8:
                        results['issues'].append("Activity column contains non-numeric values")
            
            elif data_type == 'phonelock':
                if len(df.columns) >= 2:
                    # Check if we have start/end timestamps
                    second_col = df.iloc[:, 1]
                    try:
                        pd.to_numeric(second_col)
                        # Check if end > start
                        if len(df.columns) >= 2:
                            start_times = pd.to_numeric(df.iloc[:, 0], errors='coerce')
                            end_times = pd.to_numeric(df.iloc[:, 1], errors='coerce')
                            invalid_intervals = (end_times <= start_times).sum()
                            if invalid_intervals > 0:
                                results['issues'].append(f"Invalid time intervals found: {invalid_intervals}")
                    except:
                        results['issues'].append("Second column doesn't appear to be numeric")
            
            elif data_type == 'app_usage':
                # Should have app names or identifiers
                if len(df.columns) >= 2:
                    app_col = df.iloc[:, 1]
                    unique_apps = app_col.nunique()
                    if unique_apps < 2:
                        results['issues'].append(f"Very few unique apps found: {unique_apps}")
            
            # Check for extreme values or outliers in numeric columns
            numeric_cols = df.select_dtypes(include=[np.number]).columns
            for col in numeric_cols:
                col_data = df[col].dropna()
                if len(col_data) > 0:
                    Q1 = col_data.quantile(0.25)
                    Q3 = col_data.quantile(0.75)
                    IQR = Q3 - Q1
                    outliers = ((col_data < (Q1 - 3 * IQR)) | (col_data > (Q3 + 3 * IQR))).sum()
                    if outliers > len(col_data) * 0.1:  # More than 10% outliers
                        results['issues'].append(f"High number of outliers in {col}: {outliers}")
            
            # Check data quality
            if results['stats']['null_values'] > len(df) * 0.2:  # More than 20% null
                results['issues'].append(f"High percentage of missing values: {results['stats']['null_values']}/{len(df)}")
            
            if results['stats']['duplicate_rows'] > 0:
                results['issues'].append(f"Duplicate rows found: {results['stats']['duplicate_rows']}")
            
            # Generate recommendations
            if len(results['issues']) > 0:
                results['file_valid'] = False
                results['recommendations'].append("Review and clean data before processing")
            
            if results['stats']['rows'] < 100:
                results['recommendations'].append("Limited data points - may affect analysis quality")
                
        except Exception as e:
            results['file_valid'] = False
            results['issues'].append(f"Failed to read file: {str(e)}")
            
        return results
    
    def validate_processed_dataset(self, csv_path):
        """Validate the processed StudentLife dataset"""
        results = {
            'dataset_valid': True,
            'issues': [],
            'stats': {},
            'feature_quality': {},
            'recommendations': []
        }
        
        try:
            df = pd.read_csv(csv_path)
            
            # Basic stats
            results['stats'] = {
                'total_records': len(df),
                'total_features': len(df.columns),
                'users': df['user_id'].nunique() if 'user_id' in df.columns else 0,
                'date_range': {
                    'start': df['date'].min() if 'date' in df.columns else None,
                    'end': df['date'].max() if 'date' in df.columns else None
                },
                'memory_usage_mb': df.memory_usage(deep=True).sum() / 1024 / 1024
            }
            
            # Feature quality analysis
            numeric_features = df.select_dtypes(include=[np.number]).columns.tolist()
            if 'user_id' in numeric_features:
                numeric_features.remove('user_id')
            
            for feature in numeric_features:
                feature_data = df[feature].dropna()
                if len(feature_data) > 0:
                    results['feature_quality'][feature] = {
                        'coverage': len(feature_data) / len(df),
                        'mean': float(feature_data.mean()),
                        'std': float(feature_data.std()),
                        'outliers': ((feature_data < feature_data.quantile(0.01)) | 
                                   (feature_data > feature_data.quantile(0.99))).sum(),
                        'zero_values': (feature_data == 0).sum()
                    }
            
            # Validation checks
            if len(df) == 0:
                results['dataset_valid'] = False
                results['issues'].append("Dataset is empty")
            
            if 'user_id' not in df.columns:
                results['dataset_valid'] = False
                results['issues'].append("Missing user_id column")
            
            if 'date' not in df.columns:
                results['dataset_valid'] = False
                results['issues'].append("Missing date column")
            
            # Check feature coverage
            low_coverage_features = []
            for feature, quality in results['feature_quality'].items():
                if quality['coverage'] < 0.5:  # Less than 50% coverage
                    low_coverage_features.append(f"{feature} ({quality['coverage']:.1%})")
            
            if low_coverage_features:
                results['issues'].append(f"Low coverage features: {', '.join(low_coverage_features)}")
            
            # Check for minimum viable dataset
            if results['stats']['users'] < 3:
                results['issues'].append(f"Too few users for analysis: {results['stats']['users']}")
                
            if results['stats']['total_records'] < 50:
                results['issues'].append(f"Too few records for analysis: {results['stats']['total_records']}")
            
            # Generate recommendations
            if len(results['issues']) > 0:
                results['dataset_valid'] = False
                
            if results['stats']['users'] < 10:
                results['recommendations'].append("Consider including more users for robust analysis")
                
            if len(numeric_features) < 10:
                results['recommendations'].append("Consider adding more behavioral features")
                
            avg_coverage = np.mean([q['coverage'] for q in results['feature_quality'].values()])
            if avg_coverage < 0.7:
                results['recommendations'].append("Improve data collection completeness")
                
        except Exception as e:
            results['dataset_valid'] = False
            results['issues'].append(f"Failed to validate dataset: {str(e)}")
            
        return results
    
    def generate_validation_report(self, dataset_root, processed_csv=None, output_file=None):
        """Generate comprehensive validation report"""
        report = {
            'timestamp': datetime.now().isoformat(),
            'dataset_root': dataset_root,
            'structure_validation': None,
            'file_validations': {},
            'processed_dataset_validation': None,
            'overall_status': 'unknown',
            'critical_issues': [],
            'recommendations': []
        }
        
        print("=== StudentLife Dataset Validation Report ===")
        
        # 1. Structure validation
        print("\n1. Validating dataset structure...")
        report['structure_validation'] = self.validate_file_structure(dataset_root)
        
        # 2. Individual file validation
        print("\n2. Validating individual files...")
        data_types = ['app_usage', 'phonelock', 'activity']
        paths = {
            'app_usage': os.path.join(dataset_root, 'app_usage'),
            'phonelock': os.path.join(dataset_root, 'sensing', 'phonelock'),
            'activity': os.path.join(dataset_root, 'sensing', 'activity')
        }
        
        for data_type in data_types:
            path = paths[data_type]
            if os.path.exists(path):
                csv_files = [f for f in os.listdir(path) if f.endswith('.csv')]
                report['file_validations'][data_type] = []
                
                for csv_file in csv_files[:3]:  # Validate first 3 files of each type
                    file_path = os.path.join(path, csv_file)
                    validation_result = self.validate_csv_file(file_path, data_type=data_type)
                    validation_result['filename'] = csv_file
                    report['file_validations'][data_type].append(validation_result)
                    
                    status = "✓" if validation_result['file_valid'] else "✗"
                    print(f"  {status} {csv_file}: {validation_result['stats'].get('rows', 0)} rows")
                    
                    if validation_result['issues']:
                        for issue in validation_result['issues']:
                            print(f"    - {issue}")
        
        # 3. Processed dataset validation
        if processed_csv and os.path.exists(processed_csv):
            print(f"\n3. Validating processed dataset: {processed_csv}")
            report['processed_dataset_validation'] = self.validate_processed_dataset(processed_csv)
            
            if report['processed_dataset_validation']['dataset_valid']:
                print("✓ Processed dataset is valid")
                stats = report['processed_dataset_validation']['stats']
                print(f"  Records: {stats['total_records']}")
                print(f"  Features: {stats['total_features']}")
                print(f"  Users: {stats['users']}")
                print(f"  Date range: {stats['date_range']['start']} to {stats['date_range']['end']}")
            else:
                print("✗ Processed dataset has issues:")
                for issue in report['processed_dataset_validation']['issues']:
                    print(f"  - {issue}")
        
        # 4. Overall assessment
        print(f"\n4. Overall Assessment")
        
        structure_ok = report['structure_validation']['structure_valid']
        files_ok = all(
            all(f['file_valid'] for f in validations) 
            for validations in report['file_validations'].values() 
            if validations
        )
        processed_ok = (report['processed_dataset_validation']['dataset_valid'] 
                       if report['processed_dataset_validation'] else True)
        
        if structure_ok and files_ok and processed_ok:
            report['overall_status'] = 'valid'
            print("✓ Dataset is ready for analysis")
        elif structure_ok and any(report['file_validations'].values()):
            report['overall_status'] = 'partial'
            print("⚠ Dataset has some issues but may be usable")
        else:
            report['overall_status'] = 'invalid'
            print("✗ Dataset has critical issues")
        
        # Collect all recommendations
        all_recommendations = set()
        all_recommendations.update(report['structure_validation']['recommendations'])
        
        for validations in report['file_validations'].values():
            for validation in validations:
                all_recommendations.update(validation['recommendations'])
        
        if report['processed_dataset_validation']:
            all_recommendations.update(report['processed_dataset_validation']['recommendations'])
        
        report['recommendations'] = list(all_recommendations)
        
        if report['recommendations']:
            print(f"\nRecommendations:")
            for rec in report['recommendations']:
                print(f"  - {rec}")
        
        # Save report if output file specified
        if output_file:
            with open(output_file, 'w') as f:
                json.dump(report, f, indent=2, default=str)
            print(f"\nValidation report saved to: {output_file}")
        
        return report


def main():
    """Main function for command-line usage"""
    import argparse
    
    parser = argparse.ArgumentParser(description='Validate StudentLife Dataset')
    parser.add_argument('dataset_root', help='Path to StudentLife dataset root directory')
    parser.add_argument('-p', '--processed', help='Path to processed dataset CSV')
    parser.add_argument('-o', '--output', help='Output JSON file for validation report')
    
    args = parser.parse_args()
    
    validator = DataValidator()
    validator.generate_validation_report(
        dataset_root=args.dataset_root,
        processed_csv=args.processed,
        output_file=args.output
    )


if __name__ == '__main__':
    main()