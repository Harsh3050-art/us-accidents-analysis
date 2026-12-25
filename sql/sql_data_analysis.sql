show global variables like 'local_infile';
set global local_infile=1;
USE accident_analysis;

LOAD DATA LOCAL INFILE
'C:/Users/hp/Downloads/accidents_for_mysql.csv'
INTO TABLE accidents_for_mysql
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;
SELECT COUNT(*) AS total_records
FROM accidents_for_mysql;
SELECT
    SUM(id IS NULL) AS missing_id,
    SUM(severity IS NULL) AS missing_severity,
    SUM(state IS NULL) AS missing_state,
    SUM(weather_condition IS NULL) AS missing_weather,
    SUM(duration_min IS NULL) AS missing_duration
FROM accidents_for_mysql;
SELECT DISTINCT severity
FROM accidents_for_mysql
ORDER BY severity;
SELECT
    ROUND(100 * SUM(distance_mi = 0) / COUNT(*), 1) AS zero_distance_pct,
    SUM(long_duration) AS accidents_over_1_day,
    SUM(year = 2023) AS accidents_in_2023_partial_year
FROM accidents_for_mysql;
-- Analysis 1: Overall accident statistics-- 
SELECT
    COUNT(*) AS total_accidents,
    ROUND(AVG(severity), 2) AS avg_severity,
    ROUND(100 * SUM(severity >= 3) / COUNT(*), 1) AS severe_pct,
    ROUND(AVG(duration_capped), 2) AS avg_duration_min,
    MAX(duration_min) AS maximum_duration
FROM accidents_for_mysql;
-- Analysis 2: Accident distribution by severity
SELECT
    severity,
    COUNT(*) AS accident_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM accidents_for_mysql), 2) AS percentage
FROM accidents_for_mysql
GROUP BY severity
ORDER BY severity;
-- Analysis 3: Accident trend by year 
SELECT
    year,
    COUNT(*) AS total_accidents,
    ROUND(AVG(severity), 2) AS avg_severity,
    ROUND(100 * SUM(severity >= 3) / COUNT(*), 1) AS severe_pct
FROM accidents_for_mysql
GROUP BY year
ORDER BY year;
-- Analysis 4: Accidents by month
SELECT
    month,
    COUNT(*) AS total_accidents,
    ROUND(100 * SUM(severity >= 3) / COUNT(*), 1) AS severe_pct
FROM accidents_for_mysql
GROUP BY month
ORDER BY month;
-- Analysis 5: Accidents by hour
SELECT
    hour,
    COUNT(*) AS total_accidents,
    ROUND(100 * SUM(severity >= 3) / COUNT(*), 1) AS severe_pct
FROM accidents_for_mysql
GROUP BY hour
ORDER BY hour;
-- Analysis 6: Accidents by weekday
SELECT
    weekday,
    COUNT(*) AS total_accidents,
    ROUND(100 * SUM(severity >= 3) / COUNT(*), 1) AS severe_pct
FROM accidents_for_mysql
GROUP BY weekday
ORDER BY FIELD(weekday, 'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday');
-- Analysis 7: Weekday vs weekend accidents
SELECT
    CASE WHEN is_weekend = 1 THEN 'Weekend' ELSE 'Weekday' END AS day_type,
    COUNT(*) AS total_accidents,
    COUNT(DISTINCT CONCAT(year, '-', month, '-', day)) AS days_in_data,
    ROUND(COUNT(*) / COUNT(DISTINCT CONCAT(year, '-', month, '-', day)), 0) AS accidents_per_day,
    ROUND(100 * SUM(severity >= 3) / COUNT(*), 1) AS severe_pct,
    ROUND(100 * SUM(severity = 4) / COUNT(*), 2) AS severity4_pct
FROM accidents_for_mysql
GROUP BY day_type;
-- Analysis 8: Rush-hour vs non-rush-hour accidents
SELECT
    CASE WHEN is_rush_hour = 1 THEN 'Rush Hour' ELSE 'Non Rush Hour' END AS traffic_period,
    COUNT(*) AS total_accidents,
    ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM accidents_for_mysql), 1) AS pct_of_all,
    ROUND(100 * SUM(severity >= 3) / COUNT(*), 1) AS severe_pct,
    ROUND(100 * SUM(severity = 4) / COUNT(*), 2) AS severity4_pct
FROM accidents_for_mysql
GROUP BY traffic_period;
-- Analysis 9: Day vs night accidents
SELECT
    sunrise_sunset,
    COUNT(*) AS total_accidents,
    ROUND(100 * SUM(severity >= 3) / COUNT(*), 1) AS severe_pct,
    ROUND(100 * SUM(severity = 4) / COUNT(*), 2) AS severity4_pct
FROM accidents_for_mysql
GROUP BY sunrise_sunset;
-- Analysis 10: Does weather influence severity?
SELECT
    weather_condition,
    COUNT(*) AS total_accidents,
    ROUND(AVG(severity), 2) AS avg_severity,
    ROUND(100 * SUM(severity >= 3) / COUNT(*), 1) AS severe_pct,
    ROUND(AVG(duration_capped), 2) AS avg_duration
FROM accidents_for_mysql
GROUP BY weather_condition
HAVING COUNT(*) >= 1000
ORDER BY total_accidents DESC
LIMIT 10;
-- Analysis 11: Temperature bands-- 
SELECT
    CASE
        WHEN temperature_f < 32 THEN '1. Below 32F'
        WHEN temperature_f < 50 THEN '2. 32-50F'
        WHEN temperature_f < 70 THEN '3. 50-70F'
        WHEN temperature_f < 90 THEN '4. 70-90F'
        ELSE '5. 90F and above'
    END AS temp_band,
    COUNT(*) AS total_accidents,
    ROUND(AVG(severity), 2) AS avg_severity,
    ROUND(100 * SUM(severity >= 3) / COUNT(*), 1) AS severe_pct
FROM accidents_for_mysql
GROUP BY temp_band
ORDER BY temp_band;
-- Analysis 12: Visibility bands
SELECT
    CASE
        WHEN visibility_mi <= 1 THEN '1. 1 mile or less'
        WHEN visibility_mi <= 3 THEN '2. 1-3 miles'
        WHEN visibility_mi <= 6 THEN '3. 3-6 miles'
        WHEN visibility_mi < 10 THEN '4. 6-10 miles'
        ELSE '5. 10 miles (clear)'
    END AS visibility_band,
    COUNT(*) AS total_accidents,
    ROUND(AVG(severity), 2) AS avg_severity,
    ROUND(100 * SUM(severity >= 3) / COUNT(*), 1) AS severe_pct
FROM accidents_for_mysql
GROUP BY visibility_band
ORDER BY visibility_band;
-- Analysis 13: Does road infrastructure relate to severity?
SELECT 'All accidents' AS road_feature, COUNT(*) AS total_accidents,
       ROUND(100 * SUM(severity >= 3) / COUNT(*), 1) AS severe_pct
FROM accidents_for_mysql

UNION ALL
SELECT 'Junction', COUNT(*), ROUND(100 * SUM(severity >= 3) / COUNT(*), 1)
FROM accidents_for_mysql WHERE junction = 1

UNION ALL
SELECT 'Traffic Signal', COUNT(*), ROUND(100 * SUM(severity >= 3) / COUNT(*), 1)
FROM accidents_for_mysql WHERE traffic_signal = 1

UNION ALL
SELECT 'Crossing', COUNT(*), ROUND(100 * SUM(severity >= 3) / COUNT(*), 1)
FROM accidents_for_mysql WHERE crossing = 1

UNION ALL
SELECT 'Stop Sign', COUNT(*), ROUND(100 * SUM(severity >= 3) / COUNT(*), 1)
FROM accidents_for_mysql WHERE stop = 1

UNION ALL
SELECT 'Railway', COUNT(*), ROUND(100 * SUM(severity >= 3) / COUNT(*), 1)
FROM accidents_for_mysql WHERE railway = 1

UNION ALL
SELECT 'Station', COUNT(*), ROUND(100 * SUM(severity >= 3) / COUNT(*), 1)
FROM accidents_for_mysql WHERE station = 1

ORDER BY total_accidents DESC;
-- Analysis 14: Accident hotspots by count
SELECT
    ROUND(start_lat, 2) AS lat_cell,
    ROUND(start_lng, 2) AS lng_cell,
    COUNT(*) AS total_accidents,
    MIN(city) AS city,
    MIN(state) AS state,
    ROUND(100 * SUM(severity >= 3) / COUNT(*), 1) AS severe_pct
FROM accidents_for_mysql
GROUP BY lat_cell, lng_cell
HAVING COUNT(*) >= 30
ORDER BY total_accidents DESC
LIMIT 10;
