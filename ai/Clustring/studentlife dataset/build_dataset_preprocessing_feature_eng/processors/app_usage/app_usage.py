import pandas as pd
import numpy as np
import datetime
from collections import defaultdict
import json

class AppUsage:
    def __init__(self, path):
        """
        Initialize AppUsage processor
        
        Args:
            path (str): Path to app usage CSV file
        """
        self.path = path
        self.daily_app_usage = {}
        self.app_categories = {}
        self.daily_usage_stats = {}
        self.daily_app_diversity = {}
        
        # Load and process the data
        self._load_data()
        
    def _load_data(self):
        """Load and process app usage data from CSV file"""
        try:
            # Read the CSV file
            df = pd.read_csv(self.path)
            
            # Expected columns: timestamp, app_name, usage_duration (in seconds)
            # Adjust column names based on actual StudentLife dataset format
            if 'timestamp' not in df.columns:
                # Use first column as timestamp if not named
                df.columns = ['timestamp', 'app_name'] + list(df.columns[2:]) if len(df.columns) > 2 else ['timestamp', 'app_name']
            
            # Process each row
            for _, row in df.iterrows():
                timestamp = float(row['timestamp']) if 'timestamp' in row else float(row.iloc[0])
                
                # Convert timestamp to date
                try:
                    date = datetime.date.fromtimestamp(timestamp).strftime('%d-%m-%Y')
                except (ValueError, OSError):
                    # Handle potential timestamp issues
                    continue
                
                app_name = str(row['app_name']) if 'app_name' in row else str(row.iloc[1])
                
                # Initialize date entry if not exists
                if date not in self.daily_app_usage:
                    self.daily_app_usage[date] = defaultdict(int)
                
                # Count app usage (frequency-based)
                self.daily_app_usage[date][app_name] += 1
                
            # Calculate daily statistics
            self._calculate_daily_stats()
            
        except Exception as e:
            print(f"Error loading app usage data from {self.path}: {e}")
            
    def _calculate_daily_stats(self):
        """Calculate daily usage statistics"""
        for date in self.daily_app_usage:
            apps_used = self.daily_app_usage[date]
            
            # Total app interactions per day
            total_interactions = sum(apps_used.values())
            
            # Number of unique apps used
            unique_apps = len(apps_used)
            
            # App diversity (entropy measure)
            app_diversity = self._calculate_diversity(apps_used)
            
            # Most used app frequency
            most_used_freq = max(apps_used.values()) if apps_used else 0
            
            # Social apps usage (approximate categories)
            social_apps = self._count_social_apps(apps_used)
            
            # Productivity apps usage
            productivity_apps = self._count_productivity_apps(apps_used)
            
            # Entertainment apps usage
            entertainment_apps = self._count_entertainment_apps(apps_used)
            
            self.daily_usage_stats[date] = {
                'total_interactions': total_interactions,
                'unique_apps': unique_apps,
                'app_diversity': app_diversity,
                'most_used_freq': most_used_freq,
                'social_apps': social_apps,
                'productivity_apps': productivity_apps,
                'entertainment_apps': entertainment_apps
            }
            
    def _calculate_diversity(self, apps_dict):
        """Calculate Shannon diversity index for app usage"""
        if not apps_dict:
            return 0
            
        total = sum(apps_dict.values())
        if total == 0:
            return 0
            
        diversity = 0
        for count in apps_dict.values():
            if count > 0:
                p = count / total
                diversity -= p * np.log2(p)
                
        return diversity
    
    def _count_social_apps(self, apps_dict):
        """Count social media app usage"""
        social_keywords = [
            'facebook', 'twitter', 'instagram', 'snapchat', 'whatsapp', 
            'messenger', 'telegram', 'discord', 'linkedin', 'tiktok',
            'social', 'chat', 'message'
        ]
        
        count = 0
        for app_name, freq in apps_dict.items():
            app_lower = app_name.lower()
            if any(keyword in app_lower for keyword in social_keywords):
                count += freq
                
        return count
    
    def _count_productivity_apps(self, apps_dict):
        """Count productivity app usage"""
        productivity_keywords = [
            'office', 'word', 'excel', 'powerpoint', 'docs', 'sheets',
            'calendar', 'mail', 'email', 'notes', 'evernote', 'notion',
            'zoom', 'teams', 'slack', 'productivity', 'work'
        ]
        
        count = 0
        for app_name, freq in apps_dict.items():
            app_lower = app_name.lower()
            if any(keyword in app_lower for keyword in productivity_keywords):
                count += freq
                
        return count
    
    def _count_entertainment_apps(self, apps_dict):
        """Count entertainment app usage"""
        entertainment_keywords = [
            'youtube', 'netflix', 'spotify', 'music', 'video', 'game',
            'gaming', 'entertainment', 'media', 'player', 'stream'
        ]
        
        count = 0
        for app_name, freq in apps_dict.items():
            app_lower = app_name.lower()
            if any(keyword in app_lower for keyword in entertainment_keywords):
                count += freq
                
        return count
    
    def get_daily_usage_stats(self):
        """Get daily usage statistics"""
        return self.daily_usage_stats
    
    def get_daily_app_usage(self):
        """Get raw daily app usage data"""
        return self.daily_app_usage
    
    def get_total_interactions_per_day(self):
        """Get total app interactions per day"""
        return {date: stats['total_interactions'] 
                for date, stats in self.daily_usage_stats.items()}
    
    def get_unique_apps_per_day(self):
        """Get number of unique apps used per day"""
        return {date: stats['unique_apps'] 
                for date, stats in self.daily_usage_stats.items()}
    
    def get_app_diversity_per_day(self):
        """Get app diversity index per day"""
        return {date: stats['app_diversity'] 
                for date, stats in self.daily_usage_stats.items()}
    
    def get_social_apps_usage(self):
        """Get social apps usage per day"""
        return {date: stats['social_apps'] 
                for date, stats in self.daily_usage_stats.items()}
    
    def get_productivity_apps_usage(self):
        """Get productivity apps usage per day"""
        return {date: stats['productivity_apps'] 
                for date, stats in self.daily_usage_stats.items()}
    
    def get_entertainment_apps_usage(self):
        """Get entertainment apps usage per day"""
        return {date: stats['entertainment_apps'] 
                for date, stats in self.daily_usage_stats.items()}
    
    def get_summary(self):
        """Print summary statistics"""
        if not self.daily_usage_stats:
            print("No app usage data available")
            return
            
        total_days = len(self.daily_usage_stats)
        
        # Calculate averages
        avg_interactions = np.mean([stats['total_interactions'] 
                                  for stats in self.daily_usage_stats.values()])
        avg_unique_apps = np.mean([stats['unique_apps'] 
                                 for stats in self.daily_usage_stats.values()])
        avg_diversity = np.mean([stats['app_diversity'] 
                               for stats in self.daily_usage_stats.values()])
        avg_social = np.mean([stats['social_apps'] 
                            for stats in self.daily_usage_stats.values()])
        avg_productivity = np.mean([stats['productivity_apps'] 
                                  for stats in self.daily_usage_stats.values()])
        avg_entertainment = np.mean([stats['entertainment_apps'] 
                                   for stats in self.daily_usage_stats.values()])
        
        print("\n=== App Usage Summary ===")
        print(f"Total days with data: {total_days}")
        print(f"Average interactions per day: {avg_interactions:.2f}")
        print(f"Average unique apps per day: {avg_unique_apps:.2f}")
        print(f"Average app diversity: {avg_diversity:.2f}")
        print(f"Average social app usage: {avg_social:.2f}")
        print(f"Average productivity app usage: {avg_productivity:.2f}")
        print(f"Average entertainment app usage: {avg_entertainment:.2f}")