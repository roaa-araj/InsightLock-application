import pandas as pd
import numpy as np
import datetime
from collections import defaultdict

class PhoneLock:
    def __init__(self, path):
        """
        Initialize PhoneLock processor
        
        Args:
            path (str): Path to phonelock CSV file
        """
        self.path = path
        self.daily_lock_stats = {}
        self.lock_sessions = []
        self.daily_unlock_frequency = {}
        self.daily_screen_time = {}
        
        # Load and process the data
        self._load_data()
        
    def _load_data(self):
        """Load and process phone lock data from CSV file"""
        try:
            # Read the CSV file
            df = pd.read_csv(self.path)
            
            # Expected columns: start_timestamp, end_timestamp, lock_status
            # Adjust based on actual StudentLife dataset format
            if len(df.columns) >= 2:
                # Assume first two columns are start and end timestamps
                df.columns = ['start_timestamp', 'end_timestamp'] + list(df.columns[2:])
            else:
                print(f"Insufficient columns in {self.path}")
                return
                
            # Process each row (lock session)
            for _, row in df.iterrows():
                try:
                    start_time = float(row['start_timestamp'])
                    end_time = float(row['end_timestamp'])
                    
                    # Skip invalid timestamps
                    if start_time >= end_time:
                        continue
                        
                    # Calculate duration in seconds
                    duration = end_time - start_time
                    
                    # Calculate average timestamp for date assignment
                    avg_timestamp = (start_time + end_time) / 2
                    
                    # Convert to date
                    date = datetime.date.fromtimestamp(avg_timestamp).strftime('%d-%m-%Y')
                    
                    # Store session information
                    session = {
                        'date': date,
                        'start_time': start_time,
                        'end_time': end_time,
                        'duration': duration,
                        'hour_of_day': datetime.datetime.fromtimestamp(start_time).hour
                    }
                    
                    self.lock_sessions.append(session)
                    
                except (ValueError, OSError) as e:
                    continue
                    
            # Calculate daily statistics
            self._calculate_daily_stats()
            
        except Exception as e:
            print(f"Error loading phonelock data from {self.path}: {e}")
            
    def _calculate_daily_stats(self):
        """Calculate daily phone lock statistics"""
        daily_sessions = defaultdict(list)
        
        # Group sessions by date
        for session in self.lock_sessions:
            daily_sessions[session['date']].append(session)
            
        # Calculate statistics for each date
        for date, sessions in daily_sessions.items():
            if not sessions:
                continue
                
            # Basic statistics
            total_lock_duration = sum(s['duration'] for s in sessions)
            num_unlocks = len(sessions)
            avg_lock_duration = total_lock_duration / num_unlocks if num_unlocks > 0 else 0
            
            # Screen time calculation (time phone was unlocked)
            # Assuming lock duration represents time phone was locked
            estimated_screen_time = self._estimate_screen_time(sessions)
            
            # Lock patterns
            lock_durations = [s['duration'] for s in sessions]
            max_lock_duration = max(lock_durations) if lock_durations else 0
            min_lock_duration = min(lock_durations) if lock_durations else 0
            std_lock_duration = np.std(lock_durations) if len(lock_durations) > 1 else 0
            
            # Time-based patterns
            morning_unlocks = len([s for s in sessions if 6 <= s['hour_of_day'] < 12])
            afternoon_unlocks = len([s for s in sessions if 12 <= s['hour_of_day'] < 18])
            evening_unlocks = len([s for s in sessions if 18 <= s['hour_of_day'] < 24])
            night_unlocks = len([s for s in sessions if 0 <= s['hour_of_day'] < 6])
            
            # Phone usage intensity (unlocks per hour)
            usage_intensity = num_unlocks / 24 if num_unlocks > 0 else 0
            
            # Long lock periods (>30 minutes) - potential sleep or away periods
            long_lock_periods = len([s for s in sessions if s['duration'] > 1800])
            
            # Short lock periods (<5 minutes) - frequent checking
            short_lock_periods = len([s for s in sessions if s['duration'] < 300])
            
            self.daily_lock_stats[date] = {
                'total_lock_duration': total_lock_duration / 3600,  # Convert to hours
                'num_unlocks': num_unlocks,
                'avg_lock_duration': avg_lock_duration / 60,  # Convert to minutes
                'max_lock_duration': max_lock_duration / 60,
                'min_lock_duration': min_lock_duration / 60,
                'std_lock_duration': std_lock_duration / 60,
                'estimated_screen_time': estimated_screen_time / 3600,  # Convert to hours
                'morning_unlocks': morning_unlocks,
                'afternoon_unlocks': afternoon_unlocks,
                'evening_unlocks': evening_unlocks,
                'night_unlocks': night_unlocks,
                'usage_intensity': usage_intensity,
                'long_lock_periods': long_lock_periods,
                'short_lock_periods': short_lock_periods
            }
            
    def _estimate_screen_time(self, sessions):
        """Estimate screen time based on lock sessions"""
        # Simple heuristic: assume average unlock session is 2 minutes
        # More sophisticated methods would require unlock event data
        estimated_unlock_duration = 120  # 2 minutes per unlock session
        return len(sessions) * estimated_unlock_duration
    
    def get_daily_lock_stats(self):
        """Get all daily lock statistics"""
        return self.daily_lock_stats
    
    def get_daily_unlocks(self):
        """Get number of daily unlocks"""
        return {date: stats['num_unlocks'] 
                for date, stats in self.daily_lock_stats.items()}
    
    def get_daily_screen_time(self):
        """Get estimated daily screen time in hours"""
        return {date: stats['estimated_screen_time'] 
                for date, stats in self.daily_lock_stats.items()}
    
    def get_usage_intensity(self):
        """Get phone usage intensity (unlocks per hour)"""
        return {date: stats['usage_intensity'] 
                for date, stats in self.daily_lock_stats.items()}
    
    def get_avg_lock_duration(self):
        """Get average lock duration per day in minutes"""
        return {date: stats['avg_lock_duration'] 
                for date, stats in self.daily_lock_stats.items()}
    
    def get_temporal_patterns(self):
        """Get temporal usage patterns"""
        temporal_data = {}
        for date, stats in self.daily_lock_stats.items():
            temporal_data[date] = {
                'morning_unlocks': stats['morning_unlocks'],
                'afternoon_unlocks': stats['afternoon_unlocks'],
                'evening_unlocks': stats['evening_unlocks'],
                'night_unlocks': stats['night_unlocks']
            }
        return temporal_data
    
    def get_lock_behavior_patterns(self):
        """Get lock behavior patterns"""
        behavior_data = {}
        for date, stats in self.daily_lock_stats.items():
            behavior_data[date] = {
                'long_lock_periods': stats['long_lock_periods'],
                'short_lock_periods': stats['short_lock_periods'],
                'std_lock_duration': stats['std_lock_duration']
            }
        return behavior_data
    
    def get_summary(self):
        """Print summary statistics"""
        if not self.daily_lock_stats:
            print("No phone lock data available")
            return
            
        total_days = len(self.daily_lock_stats)
        
        # Calculate averages
        avg_unlocks = np.mean([stats['num_unlocks'] 
                              for stats in self.daily_lock_stats.values()])
        avg_screen_time = np.mean([stats['estimated_screen_time'] 
                                  for stats in self.daily_lock_stats.values()])
        avg_lock_duration = np.mean([stats['avg_lock_duration'] 
                                   for stats in self.daily_lock_stats.values()])
        avg_usage_intensity = np.mean([stats['usage_intensity'] 
                                     for stats in self.daily_lock_stats.values()])
        avg_long_periods = np.mean([stats['long_lock_periods'] 
                                  for stats in self.daily_lock_stats.values()])
        avg_short_periods = np.mean([stats['short_lock_periods'] 
                                   for stats in self.daily_lock_stats.values()])
        
        # Temporal patterns
        avg_morning = np.mean([stats['morning_unlocks'] 
                              for stats in self.daily_lock_stats.values()])
        avg_afternoon = np.mean([stats['afternoon_unlocks'] 
                               for stats in self.daily_lock_stats.values()])
        avg_evening = np.mean([stats['evening_unlocks'] 
                             for stats in self.daily_lock_stats.values()])
        avg_night = np.mean([stats['night_unlocks'] 
                           for stats in self.daily_lock_stats.values()])
        
        print("\n=== Phone Lock Usage Summary ===")
        print(f"Total days with data: {total_days}")
        print(f"Average unlocks per day: {avg_unlocks:.2f}")
        print(f"Average screen time per day: {avg_screen_time:.2f} hours")
        print(f"Average lock duration: {avg_lock_duration:.2f} minutes")
        print(f"Average usage intensity: {avg_usage_intensity:.2f} unlocks/hour")
        print(f"Average long lock periods (>30min): {avg_long_periods:.2f}")
        print(f"Average short lock periods (<5min): {avg_short_periods:.2f}")
        print("\n=== Temporal Usage Patterns ===")
        print(f"Morning unlocks (6AM-12PM): {avg_morning:.2f}")
        print(f"Afternoon unlocks (12PM-6PM): {avg_afternoon:.2f}")
        print(f"Evening unlocks (6PM-12AM): {avg_evening:.2f}")
        print(f"Night unlocks (12AM-6AM): {avg_night:.2f}")