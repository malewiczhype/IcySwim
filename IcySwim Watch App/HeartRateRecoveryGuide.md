# Heart Rate Recovery Feature

## Overview

The Heart Rate Recovery feature automatically attempts to recover missing heart rate data for your cold exposure sessions. This is particularly useful when your Apple Watch was out of range of your iPhone during or after a workout, causing the direct sync to fail while the data was still saved to Apple Health.

## How It Works

### When Data Goes Missing

1. **During Workout**: Your Apple Watch collects heart rate data and saves it to HealthKit
2. **Sync Issue**: If the watch is out of range, the direct data transfer to the iPhone app fails
3. **Result**: The session saves with duration, temperature, and location, but without heart rate data
4. **HealthKit Still Has Data**: The workout data remains in Apple Health

### Recovery Process

The recovery system:

1. **Identifies Missing Data**: Scans your sessions for those missing heart rate information
2. **Queries HealthKit**: Searches Apple Health for heart rate data from the time period of your session
3. **Filters Relevant Data**: Removes invalid readings and focuses on workout-related heart rate samples
4. **Calculates Statistics**: Computes min, max, and average heart rate for the session
5. **Creates Time Series**: Builds a timeline of heart rate samples for detailed analysis
6. **Updates Session**: Saves the recovered data back to your session

### Data Quality Assurance

The system applies several filters to ensure data accuracy:

- **Range Validation**: Removes readings outside 40-220 BPM range
- **Workout Context**: Prioritizes heart rate data associated with workout sessions
- **Statistical Outlier Detection**: Identifies and handles extreme readings that don't fit the pattern
- **Time Window Matching**: Only considers data from your actual session timeframe (±1 minute)

## Using the Feature

### Automatic Detection

- When you have sessions missing heart rate data, a red "HR" button appears in the top-right corner of your History screen
- The button shows a progress indicator while recovery is in progress

### Manual Trigger

1. Tap the red "HR" button in the History view header
2. The system will automatically scan and attempt recovery for all sessions missing heart rate data
3. You'll see an alert showing the progress and results

### What Gets Recovered

For each successfully recovered session:
- **Minimum Heart Rate**: Lowest reading during the session
- **Average Heart Rate**: Mean of all readings
- **Maximum Heart Rate**: Highest reading during the session  
- **Heart Rate Timeline**: Detailed samples for graphing and analysis

## Troubleshooting

### Recovery Fails

If heart rate recovery doesn't work:

1. **Check HealthKit Permissions**: Ensure the app has permission to read heart rate data
2. **Verify Data Exists**: Open the Apple Health app and confirm heart rate data exists for the time period
3. **Wait and Retry**: Sometimes there's a delay in HealthKit data availability
4. **Check Session Timing**: The recovery looks within ±1 minute of your recorded session time

### Partial Recovery

Sometimes only some sessions can be recovered:
- **Different Apps**: Heart rate data from other workout apps may not be recoverable
- **Time Gaps**: If there were breaks in heart rate monitoring during your session
- **Data Quality**: Sessions with very poor or inconsistent readings may be filtered out

### Privacy & Permissions

The heart rate recovery feature:
- Only accesses data from your own Apple Health app
- Requires explicit permission for heart rate reading
- Never sends data outside your device
- Works entirely offline using on-device HealthKit APIs

## Technical Details

### Time Window Matching

The system searches for heart rate data within a specific window around your session:
- **Start Time**: 1 minute before your recorded session start
- **End Time**: 1 minute after your recorded session end
- **Precision**: Matches data to the nearest second for timeline accuracy

### Data Filtering Pipeline

1. **Basic Validation**: Remove readings outside physiological ranges
2. **Workout Association**: Prefer data linked to workout sessions
3. **Statistical Analysis**: Remove outliers using 3-sigma rule
4. **Timeline Construction**: Build chronological samples with proper timestamps

### Performance

- Recovery typically completes within 2-5 seconds per session
- Batch processing handles multiple sessions efficiently
- Minimal battery impact using optimized HealthKit queries
- Results are cached to avoid repeated processing

## Best Practices

### Preventing Future Data Loss

1. **Stay in Range**: Keep your iPhone nearby during workouts when possible
2. **Sync After Workouts**: Allow a few minutes after your session for data to sync
3. **Check Immediately**: Review your session data right after completing it
4. **Regular Recovery**: Run heart rate recovery periodically to catch any missed sessions

### Using Recovered Data

- Recovered heart rate data is identical in quality to directly captured data
- All charts, statistics, and analysis features work normally with recovered data
- The app doesn't distinguish between originally captured and recovered data in the UI

## Limitations

- Can only recover data that was actually recorded by your Apple Watch
- Limited to sessions where HealthKit permissions allow data access
- May not work with very old sessions if HealthKit data has been purged
- Requires the session timing to be reasonably accurate for proper matching