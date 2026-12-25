# US Traffic Accidents Analytics

End-to-end analysis of **497,837 US traffic accidents (2016-2023)** using Python, MySQL and Power BI, to find when, where and under what conditions accidents have the largest traffic impact.

> **Important:** Severity (levels 1-4) in this dataset measures the effect of an accident on **traffic (delay)**, not the injury level of the people involved. "Severe" in this project means Severity 3 or 4.

---

## Problem statement

Authorities have limited budgets, so they need evidence on when, where and under which conditions accidents have the largest impact. This project asks:

> Which combinations of time, weather, location and road features are associated with higher-impact traffic accidents, and where and when should interventions be prioritised?

## Dataset

- **Source:** US Accidents (2016-2023), Moosavi et al., Kaggle - [add link here]
- **Licence:** CC BY-NC-SA 4.0 (non-commercial, attribution required)
- **Used here:** a 500,000-row sample; 497,837 rows and 49 states after cleaning
- **Not included in this repository** (file size and licence). Download it from Kaggle and follow *How to reproduce* below.

## Tools

| Stage | Tools |
|---|---|
| Cleaning and EDA | Python (Pandas, NumPy, Matplotlib, Seaborn) in Google Colab |
| Database and analysis | MySQL |
| Dashboard | Power BI |

## Dashboard (Power BI, 5 pages)

| Page | Name | What it shows |
|---|---|---|
| 1 | Executive Intro and Global Filter Hub | Baseline KPIs, navigation, and global filters (year, quarter, state, severity, day/night, rush hour, weekend, timezone) |
| 2 | Time, Seasonality and Rush Hours | Hour-by-weekday heatmap, monthly seasonality, rush-hour share, weekday severity mix |
| 3 | Geographic and Hotspot Analysis | Top states, hotspot table by city and street, distance affected vs duration by state |
| 4 | Weather and Environmental Impact | Weather conditions, temperature, visibility, wind direction, average weather KPIs |
| 5 | Road Features and Severity Deep-Dive | Accidents by road feature, severity mix per feature, duration by severity, overall severity distribution |

![Page 1 - Intro and filters](powerbi/screenshots/page1_intro.png)
![Page 2 - Time](powerbi/screenshots/page2_time.png)
![Page 3 - Geography](powerbi/screenshots/page3_geography.png)
![Page 4 - Weather](powerbi/screenshots/page4_weather.png)
![Page 5 - Road features](powerbi/screenshots/page5_road_features.png)

Full export: [`powerbi/US_Accidents_Dashboard.pdf`](powerbi/US_Accidents_Dashboard.pdf)

## SQL analysis

All queries are in [`sql/sql_data_analysis.sql`](sql/sql_data_analysis.sql), each with a heading comment.

| # | Question |
|---|---|
| Checks | Row count, missing values, severity values, known data limits |
| 1 | Overall statistics (total, average severity, severe share, duration) |
| 2 | Distribution by severity |
| 3 | Trend by year |
| 4 | Accidents by month |
| 5 | Accidents by hour |
| 6 | Accidents by weekday |
| 7 | Weekday vs weekend (accidents per day) |
| 8 | Rush hour vs non-rush hour |
| 9 | Day vs night |
| 10 | Weather conditions (top 10) |
| 11 | Temperature bands |
| 12 | Visibility bands |
| 13 | Road features (junction, signal, crossing, stop, railway, station) |
| 14 | Accident hotspots (1 km grid cells with 30+ accidents) |

## Key findings

1. **Severity is highly imbalanced:** Severity 2 is 79.6% of accidents; Severity 4 is only 2.6%. About 19.5% of accidents are severe (Severity 3-4).
2. **Timing:** accidents peak at 7-8 AM and 4-5 PM. The six weekday rush hours (6-9 AM, 3-6 PM) hold 37.8% of accidents but are slightly less severe (18.7% severe vs 20.1% outside rush hour).
3. **Weekends:** about 111 accidents per day against about 230 on weekdays, but a higher severe share (21.5% vs 19.2%).
4. **Night:** most accidents (69%) happen in daylight, but Severity 4 is about 1.6x more common at night (3.46% vs 2.20%).
5. **Season:** accidents are highest in November-January (December is the peak month) and lowest in summer.
6. **Weather has a weak effect:** the severe share stays between 18% and 20% across temperature bands, and low visibility is not clearly more severe. About 81% of accidents occur at full visibility (10 miles), and Fair is the most common condition.
7. **Junctions stand out:** 27.2% of junction accidents are severe, against 19.5% overall. Traffic signals (9.6%), crossings (7.1%) and stop signs (6.2%) are common but far less severe.
8. **Geography:** California has the most accidents (about 22.7%), followed by Florida and Texas.
9. **Hotspots:** the busiest 1 km cell is International Drive, Orlando (268 accidents, 5.6% severe), showing that frequency and severity hotspots are different things.

## Repository structure

```
us-accidents-analysis/
├── README.md
├── .gitignore
├── notebooks/
│   └── cleaning_and_eda.ipynb
├── sql/
│   ├── 00_create_database_and_table.sql
│   └── sql_data_analysis.sql
├── powerbi/
│   ├── US_Accidents_Dashboard.pdf
│   ├── US_Accidents_Dashboard.pbit      (template without data; optional)
│   └── screenshots/
├── report/
│   └── report.pdf
└── data/
    └── README.md                        (where to download the dataset)
```

## How to reproduce

1. **Get the data:** download the US Accidents dataset from Kaggle and take a 500,000-row sample.
2. **Clean it:** run `notebooks/cleaning_and_eda.ipynb` in Google Colab. It produces `accidents_for_mysql.csv`.
3. **Create the database and table:** run `sql/00_create_database_and_table.sql` in MySQL (8.0 or later).
4. **Load the CSV:** edit the file path in the `LOAD DATA LOCAL INFILE` statement of `sql/sql_data_analysis.sql`, then run the load, the data-quality checks and the analyses in order. Check that the row count is **497,837**.
5. **Dashboard:** open the Power BI file and point the data source to your MySQL table or the cleaned CSV.

## Data cleaning summary

- Fixed mixed timestamp formats; created year, month, quarter, day, hour, weekday, weekend and rush-hour columns.
- Set impossible weather values (for example temperatures above 134 F) to missing, then filled missing numeric weather values with medians.
- Capped accident duration at 24 hours (`duration_capped`) and added a `long_duration` flag; the raw duration is kept in `duration_min`.
- Dropped columns that were redundant, almost entirely missing or not needed (for example description, zipcode, end coordinates).

## Limitations

- **US data only.** It was collected from traffic APIs, so it may miss some accidents, and it cannot be applied to Indian roads without validation.
- **Severity is traffic impact,** not injury. Findings are associations, not proof of cause.
- **Year-on-year severity trends are not reliable:** the share of severe accidents falls from about 34% (2016) to 7% (2022), which most likely reflects changes in data coverage and how severity was recorded, not safer roads. 2023 covers January-March only.
- **Some fields are limited by how they were recorded:** 42.9% of accidents have zero affected distance, and 2,163 accidents have durations over 24 hours (likely incidents never closed in the source).
- **Counts show where accidents are recorded, not risk per driver,** because the dataset has no traffic volume or population data.
