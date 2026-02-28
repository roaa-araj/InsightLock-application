import os
import pandas as pd
import numpy as np
from datetime import datetime
import sys

# Add processors to path
sys.path.append(os.path.join(os.path.dirname(__file__), 'processors'))

from processors.app_usage.app_usage import AppUsage
from processors.sensing.phonelock.phonelock import PhoneLock
from processors.sensing.activity.activity import Activity

class StudentLifeDatasetBuilder:
    def __init__(self, dataset_root_path):
        """
        Initialize the StudentLife Dataset Builder
        
        Args:
            dataset_root_path (str): Path to the root StudentLife dataset directory
        """
        self.dataset_root = dataset_root_path
        self.combined_data = []
        self.user_ids = []
        
        # Data paths structure
        self.app_usage_path = os.path.join(dataset_root_path, 'app_usage')
        self.phonelock_path = os.path.join(dataset_root_path, 'sensing', 'phonelock')
        self.activity_path = os.path.join(dataset_root_path, 'sensing', 'activity')
        
    def find_user_files(self):
        """Find all available user files across different data types"""
        users = set()
        
        # Check app_usage files
        if os.path.exists(self.app_usage_path):
            for filename in os.listdir(self.app_usage_path):
                if filename.endswith('.csv') and 'app_usage' in filename:
                    # Extract user ID from filename (e.g., app_usage_u00.csv -> u00)
                    parts = filename.replace('.csv', '').split('_')
                    if len(parts) >= 2 and 'u' in parts[-1]:
                        users.add(parts[-1])
        
        # Check phonelock files
        if os.path.exists(self.phonelock_path):
            for filename in os.listdir(self.phonelock_path):
                if filename.endswith('.csv') and ('phonelock' in filename or 'lock' in filename):
                    parts = filename.replace('.csv', '').split('_')
                    if len(parts) >= 2 and 'u' in parts[-1]:
                        users.add(parts[-1])
        
        # Check activity files
        if os.path.exists(self.activity_path):
            for filename in os.listdir(self.activity_path):
                if filename.endswith('.csv') and ('activity' in filename or 'act' in filename):
                    parts = filename.replace('.csv', '').split('_')
                    if len(parts) >= 2 and 'u' in parts[-1]:
                        users.add(parts[-1])
        
        self.user_ids = sorted(list(users))
        print(f"Found {len(self.user_ids)} users: {self.user_ids}")
        return self.user_ids
    
    def process_user_data(self, user_id):
        """
        Process data for a single user
        
        Args:
            user_id (str): User identifier (e.g., 'u00', 'u01')
        """
        print(f"\nProcessing user: {user_id}")
        
        # Initialize data containers
        app_usage_data = {}
        phonelock_data = {}
        activity_data = {}
        
        # Process app usage data
        app_usage_file = self._find_user_file(self.app_usage_path, user_id, ['app_usage', 'app'])
        if app_usage_file:
            try:
                app_processor = AppUsage(app_usage_file)
                app_usage_data = app_processor.get_daily_usage_stats()
                print(f"  App usage: {len(app_usage_data)} days")
            except Exception as e:
                print(f"  App usage error: {e}")
        
        # Process phonelock data
        phonelock_file = self._find_user_file(self.phonelock_path, user_id, ['phonelock', 'lock'])
        if phonelock_file:
            try:
                phonelock_processor = PhoneLock(phonelock_file)
                phonelock_data = phonelock_processor.get_daily_lock_stats()
                print(f"  Phone lock: {len(phonelock_data)} days")
            except Exception as e:
                print(f"  Phone lock error: {e}")
        
        # Process activity data
        activity_file = self._find_user_file(self.activity_path, user_id, ['activity', 'act'])
        if activity_file:
            try:
                activity_processor = Activity(activity_file)
                activity_data = activity_processor.get_daily_activity_stats()
                print(f"  Activity: {len(activity_data)} days")
            except Exception as e:
                print(f"  Activity error: {e}")
        
        # Combine data by date
        user_combined_data = self._combine_user_data(user_id, app_usage_data, phonelock_data, activity_data)
        return user_combined_data
    
    def _find_user_file(self, base_path, user_id, keywords):
        """Find file for specific user and data type"""
        if not os.path.exists(base_path):
            return None
            
        for filename in os.listdir(base_path):
            if (filename.endswith('.csv') and 
                user_id in filename and 
                any(keyword in filename.lower() for keyword in keywords)):
                return os.path.join(base_path, filename)
        return None
    
    def _combine_user_data(self, user_id, app_data, phonelock_data, activity_data):
        """Combine all data types for a user by common dates"""
        combined = []
        
        # Get all unique dates
        all_dates = set()
        all_dates.update(app_data.keys())
        all_dates.update(phonelock_data.keys())
        all_dates.update(activity_data.keys())
        
        for date in sorted(all_dates):
            # Only include dates that have data from at least 2 sources
            data_sources = sum([
                date in app_data,
                date in phonelock_data,
                date in activity_data
            ])
            
            if data_sources >= 2:  # Require at least 2 data sources
                row = {'user_id': user_id, 'date': date}
                
                # App Usage features
                if date in app_data:
                    app_stats = app_data[date]
                    row.update({
                        'total_app_interactions': app_stats.get('total_interactions', 0),
                        'unique_apps': app_stats.get('unique_apps', 0),
                        'app_diversity': app_stats.get('app_diversity', 0),
                        'social_apps_usage': app_stats.get('social_apps', 0),
                        'productivity_apps_usage': app_stats.get('productivity_apps', 0),
                        'entertainment_apps_usage': app_stats.get('entertainment_apps', 0)
                    })
                else:
                    row.update({
                        'total_app_interactions': np.nan,
                        'unique_apps': np.nan,
                        'app_diversity': np.nan,
                        'social_apps_usage': np.nan,
                        'productivity_apps_usage': np.nan,
                        'entertainment_apps_usage': np.nan
                    })
                
                # Phone Lock features
                if date in phonelock_data:
                    lock_stats = phonelock_data[date]
                    row.update({
                        'phone_unlocks': lock_stats.get('num_unlocks', 0),
                        'estimated_screen_time': lock_stats.get('estimated_screen_time', 0),
                        'avg_lock_duration': lock_stats.get('avg_lock_duration', 0),
                        'usage_intensity': lock_stats.get('usage_intensity', 0),
                        'morning_unlocks': lock_stats.get('morning_unlocks', 0),
                        'afternoon_unlocks': lock_stats.get('afternoon_unlocks', 0),
                        'evening_unlocks': lock_stats.get('evening_unlocks', 0),
                        'night_unlocks': lock_stats.get('night_unlocks', 0),
                        'long_lock_periods': lock_stats.get('long_lock_periods', 0),
                        'short_lock_periods': lock_stats.get('short_lock_periods', 0)
                    })
                else:
                    row.update({
                        'phone_unlocks': np.nan,
                        'estimated_screen_time': np.nan,
                        'avg_lock_duration': np.nan,
                        'usage_intensity': np.nan,
                        'morning_unlocks': np.nan,
                        'afternoon_unlocks': np.nan,
                        'evening_unlocks': np.nan,
                        'night_unlocks': np.nan,
                        'long_lock_periods': np.nan,
                        'short_lock_periods': np.nan
                    })
                
                # Activity features
                if date in activity_data:
                    activity_stats = activity_data[date]
                    row.update({
                        'physical_activity_duration': activity_stats.get('physical_activity_duration', 0),
                        'walking_duration': activity_stats.get('walking_duration', 0),
                        'running_duration': activity_stats.get('running_duration', 0),
                        'stationary_duration': activity_stats.get('stationary_duration', 0),
                        'activity_diversity': activity_stats.get('activity_diversity', 0),
                        'sedentary_ratio': activity_stats.get('sedentary_ratio', 0),
                        'active_ratio': activity_stats.get('active_ratio', 0),
                        'most_active_hour': activity_stats.get('most_active_hour', 0),
                        'walking_count': activity_stats.get('walking_count', 0),
                        'running_count': activity_stats.get('running_count', 0),
                        'stationary_count': activity_stats.get('stationary_count', 0)
                    })
                else:
                    row.update({
                        'physical_activity_duration': np.nan,
                        'walking_duration': np.nan,
                        'running_duration': np.nan,
                        'stationary_duration': np.nan,
                        'activity_diversity': np.nan,
                        'sedentary_ratio': np.nan,
                        'active_ratio': np.nan,
                        'most_active_hour': np.nan,
                        'walking_count': np.nan,
                        'running_count': np.nan,
                        'stationary_count': np.nan
                    })
                
                combined.append(row)
        
        return combined
    
    def build_dataset(self, output_filename='studentlife_dataset.csv', process_all_users=True, user_list=None):
        """
        Build the complete dataset
        
        Args:
            output_filename (str): Output CSV filename
            process_all_users (bool): Whether to process all found users
            user_list (list): Specific list of users to process
        """
        print("Starting StudentLife Dataset Building...")
        print(f"Dataset root: {self.dataset_root}")
        
        # Find available users
        available_users = self.find_user_files()
        
        if not available_users:
            print("No user files found!")
            return
        
        # Determine which users to process
        if process_all_users:
            users_to_process = available_users
        elif user_list:
            users_to_process = [u for u in user_list if u in available_users]
        else:
            users_to_process = available_users[:5]  # Process first 5 users by default
        
        print(f"Processing {len(users_to_process)} users: {users_to_process}")
        
        # Process each user
        all_combined_data = []
        for user_id in users_to_process:
            user_data = self.process_user_data(user_id)
            all_combined_data.extend(user_data)
        
        # Convert to DataFrame
        if all_combined_data:
            df = pd.DataFrame(all_combined_data)
            
            # Sort by user_id and date
            df = df.sort_values(['user_id', 'date']).reset_index(drop=True)
            
            # Save to CSV
            output_path = output_filename
            df.to_csv(output_path, index=False)
            
            print(f"\nDataset successfully created!")
            print(f"Output file: {output_path}")
            print(f"Total records: {len(df)}")
            print(f"Users: {df['user_id'].nunique()}")
            print(f"Date range: {df['date'].min()} to {df['date'].max()}")
            print(f"Features: {len(df.columns)}")
            
            # Print feature summary
            print(f"\nFeature columns:")
            for col in df.columns:
                if col not in ['user_id', 'date']:
                    non_null = df[col].notna().sum()
                    print(f"  {col}: {non_null}/{len(df)} ({non_null/len(df)*100:.1f}% coverage)")
            
            return df
        else:
            print("No data was successfully processed!")
            return None
    
    def get_dataset_info(self):
        """Print information about the dataset structure"""
        print("=== StudentLife Dataset Builder Info ===")
        print(f"Dataset root: {self.dataset_root}")
        print(f"App usage path: {self.app_usage_path}")
        print(f"Phone lock path: {self.phonelock_path}")
        print(f"Activity path: {self.activity_path}")
        
        # Check if paths exist
        paths = [
            ('App usage', self.app_usage_path),
            ('Phone lock', self.phonelock_path),
            ('Activity', self.activity_path)
        ]
        
        for name, path in paths:
            exists = os.path.exists(path)
            if exists:
                files = [f for f in os.listdir(path) if f.endswith('.csv')]
                print(f"{name}: ✓ ({len(files)} CSV files)")
            else:
                print(f"{name}: ✗ (path not found)")


def main():
    """Main function for command-line usage"""
    import argparse
    
    parser = argparse.ArgumentParser(description='Build StudentLife Dataset')
    parser.add_argument('dataset_path', help='Path to StudentLife dataset root directory')
    parser.add_argument('-o', '--output', default='studentlife_dataset.csv', 
                       help='Output CSV filename')
    parser.add_argument('-u', '--users', nargs='+', 
                       help='Specific users to process (e.g., u00 u01)')
    parser.add_argument('--info', action='store_true', 
                       help='Show dataset info only')
    
    args = parser.parse_args()
    
    # Create dataset builder
    builder = StudentLifeDatasetBuilder(args.dataset_path)
    
    if args.info:
        builder.get_dataset_info()
    else:
        # Build dataset
        df = builder.build_dataset(
            output_filename=args.output,
            process_all_users=(args.users is None),
            user_list=args.users
        )


if __name__ == '__main__':
    main()