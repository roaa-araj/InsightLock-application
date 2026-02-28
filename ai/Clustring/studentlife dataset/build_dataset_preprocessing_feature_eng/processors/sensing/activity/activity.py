import pandas as pd
import numpy as np
import datetime
from collections import defaultdict

class Activity:
    def __init__(self, path):
        """
        Initialize Activity processor
        
        Args:
            path (str): Path to activity CSV file
        """
        self.path = path
        self.daily_activity_stats = {}
        self.activity_sessions = []
        self.activity_types = {
            0: 'stationary',
            1: 'walking',
            2: 'running',
            3: 'cycling',
            4: 'vehicle',
            5: 'tilting',
            6: 'unknown'
        }
        
        # Load and process the data
        self._load_data()
        
    def _load_data(self):
        """Load and process activity data from CSV file"""
        try:
            # Read the CSV file
            df = pd.read_csv(self.path)
            
            # Expected columns: timestamp, activity_type, confidence
            # Adjust based on actual StudentLife dataset format
            if len(df.columns) >= 2:
                # Common formats: [timestamp, activity_inference] or [timestamp, activity_type, confidence]
                if len(df.columns) == 2:
                    df.columns = ['timestamp', 'activity_type']
                else:
                    df.columns = ['timestamp', 'activity_type', 'confidence'] + list(df.columns[3:])
            else:
                print(f"Insufficient columns in {self.path}")
                return
                
            # Process each row
            for _, row in df.iterrows():
                try:
                    timestamp = float(row['timestamp'])
                    activity_type = int(row['activity_type']) if not pd.isna(row['activity_type']) else 6
                    confidence = float(row['confidence']) if 'confidence' in row and not pd.isna(row['confidence']) else 1.0
                    
                    # Convert timestamp to datetime
                    dt = datetime.datetime.fromtimestamp(timestamp)
                    date = dt.strftime('%d-%m-%Y')
                    hour = dt.hour
                    
                    # Map activity type to readable name
                    activity_name = self.activity_types.get(activity_type, 'unknown')
                    
                    # Store session information
                    session = {
                        'date': date,
                        'timestamp': timestamp,
                        'activity_type': activity_type,
                        'activity_name': activity_name,
                        'confidence': confidence,
                        'hour_of_day': hour
                    }
                    
                    self.activity_sessions.append(session)
                    
                except (ValueError, OSError, KeyError) as e:
                    continue
                    
            # Calculate daily statistics
            self._calculate_daily_stats()
            
        except Exception as e:
            print(f"Error loading activity data from {self.path}: {e}")
            
    def _calculate_daily_stats(self):
        """Calculate daily activity statistics"""
        daily_sessions = defaultdict(list)
        
        # Group sessions by date
        for session in self.activity_sessions:
            daily_sessions[session['date']].append(session)
            
        # Calculate statistics for each date
        for date, sessions in daily_sessions.items():
            if not sessions:
                continue
                
            # Count different activity types
            activity_counts = defaultdict(int)
            activity_durations = defaultdict(float)
            confidence_sum = defaultdict(float)
            hourly_activity = defaultdict(lambda: defaultdict(int))
            
            # Process sessions (assuming each session represents a time period)
            sorted_sessions = sorted(sessions, key=lambda x: x['timestamp'])
            
            for i, session in enumerate(sorted_sessions):
                activity_name = session['activity_name']
                confidence = session['confidence']
                hour = session['hour_of_day']
                
                # Count occurrences
                activity_counts[activity_name] += 1
                confidence_sum[activity_name] += confidence
                
                # Track hourly patterns
                hourly_activity[hour][activity_name] += 1
                
                # Estimate duration (time between consecutive readings)
                if i < len(sorted_sessions) - 1:
                    duration = sorted_sessions[i + 1]['timestamp'] - session['timestamp']
                    # Cap duration at 5 minutes to avoid unrealistic gaps
                    duration = min(duration, 300)
                    activity_durations[activity_name] += duration
                else:
                    # Assume last session lasts 1 minute
                    activity_durations[activity_name] += 60
                    
            # Calculate statistics
            total_sessions = len(sessions)
            total_duration = sum(activity_durations.values()) / 3600  # Convert to hours
            
            # Activity type percentages and durations
            walking_count = activity_counts.get('walking', 0)
            running_count = activity_counts.get('running', 0)
            stationary_count = activity_counts.get('stationary', 0)
            cycling_count = activity_counts.get('cycling', 0)
            vehicle_count = activity_counts.get('vehicle', 0)
            unknown_count = activity_counts.get('unknown', 0)
            
            walking_duration = activity_durations.get('walking', 0) / 3600
            running_duration = activity_durations.get('running', 0) / 3600
            stationary_duration = activity_durations.get('stationary', 0) / 3600
            cycling_duration = activity_durations.get('cycling', 0) / 3600
            vehicle_duration = activity_durations.get('vehicle', 0) / 3600
            
            # Physical activity calculation (walking + running + cycling)
            physical_activity_count = walking_count + running_count + cycling_count
            physical_activity_duration = walking_duration + running_duration + cycling_duration
            
            # Activity diversity (entropy)
            activity_diversity = self._calculate_activity_diversity(activity_counts)
            
            # Most active hours
            most_active_hour = max(hourly_activity.keys(), 
                                 key=lambda h: sum(hourly_activity[h].values())) if hourly_activity else 0
            
            # Average confidence
            avg_confidence = np.mean([s['confidence'] for s in sessions])
            
            # Sedentary behavior (stationary time)
            sedentary_ratio = stationary_duration / total_duration if total_duration > 0 else 0
            
            # Active behavior ratio
            active_ratio = physical_activity_duration / total_duration if total_duration > 0 else 0
            
            self.daily_activity_stats[date] = {
                'total_sessions': total_sessions,
                'total_duration': total_duration,
                'walking_count': walking_count,
                'walking_duration': walking_duration,
                'running_count': running_count,
                'running_duration': running_duration,
                'stationary_count': stationary_count,
                'stationary_duration': stationary_duration,
                'cycling_count': cycling_count,
                'cycling_duration': cycling_duration,
                'vehicle_count': vehicle_count,
                'vehicle_duration': vehicle_duration,
                'unknown_count': unknown_count,
                'physical_activity_count': physical_activity_count,
                'physical_activity_duration': physical_activity_duration,
                'activity_diversity': activity_diversity,
                'most_active_hour': most_active_hour,
                'avg_confidence': avg_confidence,
                'sedentary_ratio': sedentary_ratio,
                'active_ratio': active_ratio
            }
            
    def _calculate_activity_diversity(self, activity_counts):
        """Calculate Shannon diversity index for activities"""
        if not activity_counts:
            return 0
            
        total = sum(activity_counts.values())
        if total == 0:
            return 0
            
        diversity = 0
        for count in activity_counts.values():
            if count > 0:
                p = count / total
                diversity -= p * np.log2(p)
                
        return diversity
    
    def get_daily_activity_stats(self):
        """Get all daily activity statistics"""
        return self.daily_activity_stats
    
    def get_physical_activity_duration(self):
        """Get daily physical activity duration in hours"""
        return {date: stats['physical_activity_duration'] 
                for date, stats in self.daily_activity_stats.items()}
    
    def get_walking_duration(self):
        """Get daily walking duration in hours"""
        return {date: stats['walking_duration'] 
                for date, stats in self.daily_activity_stats.items()}
    
    def get_running_duration(self):
        """Get daily running duration in hours"""
        return {date: stats['running_duration'] 
                for date, stats in self.daily_activity_stats.items()}
    
    def get_sedentary_ratio(self):
        """Get sedentary behavior ratio"""
        return {date: stats['sedentary_ratio'] 
                for date, stats in self.daily_activity_stats.items()}
    
    def get_active_ratio(self):
        """Get active behavior ratio"""
        return {date: stats['active_ratio'] 
                for date, stats in self.daily_activity_stats.items()}
    
    def get_activity_diversity(self):
        """Get activity diversity per day"""
        return {date: stats['activity_diversity'] 
                for date, stats in self.daily_activity_stats.items()}
    
    def get_most_active_hours(self):
        """Get most active hour of day"""
        return {date: stats['most_active_hour'] 
                for date, stats in self.daily_activity_stats.items()}
    
    def get_activity_counts(self):
        """Get activity type counts per day"""
        activity_data = {}
        for date, stats in self.daily_activity_stats.items():
            activity_data[date] = {
                'walking': stats['walking_count'],
                'running': stats['running_count'],
                'stationary': stats['stationary_count'],
                'cycling': stats['cycling_count'],
                'vehicle': stats['vehicle_count']
            }
        return activity_data
    
    def get_summary(self):
        """Print summary statistics"""
        if not self.daily_activity_stats:
            print("No activity data available")
            return
            
        total_days = len(self.daily_activity_stats)
        
        # Calculate averages
        avg_physical_duration = np.mean([stats['physical_activity_duration'] 
                                       for stats in self.daily_activity_stats.values()])
        avg_walking_duration = np.mean([stats['walking_duration'] 
                                      for stats in self.daily_activity_stats.values()])
        avg_running_duration = np.mean([stats['running_duration'] 
                                      for stats in self.daily_activity_stats.values()])
        avg_sedentary_ratio = np.mean([stats['sedentary_ratio'] 
                                     for stats in self.daily_activity_stats.values()])
        avg_active_ratio = np.mean([stats['active_ratio'] 
                                  for stats in self.daily_activity_stats.values()])
        avg_diversity = np.mean([stats['activity_diversity'] 
                               for stats in self.daily_activity_stats.values()])
        avg_confidence = np.mean([stats['avg_confidence'] 
                                for stats in self.daily_activity_stats.values()])
        
        # Activity type averages
        avg_walking = np.mean([stats['walking_count'] 
                             for stats in self.daily_activity_stats.values()])
        avg_running = np.mean([stats['running_count'] 
                             for stats in self.daily_activity_stats.values()])
        avg_stationary = np.mean([stats['stationary_count'] 
                                for stats in self.daily_activity_stats.values()])
        avg_cycling = np.mean([stats['cycling_count'] 
                             for stats in self.daily_activity_stats.values()])
        avg_vehicle = np.mean([stats['vehicle_count'] 
                             for stats in self.daily_activity_stats.values()])
        
        print("\n=== Activity Recognition Summary ===")
        print(f"Total days with data: {total_days}")
        print(f"Average physical activity duration: {avg_physical_duration:.2f} hours/day")
        print(f"Average walking duration: {avg_walking_duration:.2f} hours/day")
        print(f"Average running duration: {avg_running_duration:.2f} hours/day")
        print(f"Average sedentary ratio: {avg_sedentary_ratio:.2%}")
        print(f"Average active ratio: {avg_active_ratio:.2%}")
        print(f"Average activity diversity: {avg_diversity:.2f}")
        print(f"Average confidence: {avg_confidence:.2f}")
        print("\n=== Activity Type Counts (daily average) ===")
        print(f"Walking sessions: {avg_walking:.2f}")
        print(f"Running sessions: {avg_running:.2f}")
        print(f"Stationary sessions: {avg_stationary:.2f}")
        print(f"Cycling sessions: {avg_cycling:.2f}")
        print(f"Vehicle sessions: {avg_vehicle:.2f}")