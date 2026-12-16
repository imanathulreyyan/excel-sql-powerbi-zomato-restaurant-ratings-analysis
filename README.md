# 🍽️ Zomato Bangalore Restaurants Analysis: What Makes a Restaurant Rated Well?

![Excel](https://img.shields.io/badge/Excel-Data%20Cleaning%20%26%20Pivots-217346?logo=microsoftexcel&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-SQLite%20%7C%20DB%20Browser-003B57?logo=sqlite&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi&logoColor=black)
![Status](https://img.shields.io/badge/Status-Complete-brightgreen)

An end-to-end project by **Imanathul Reyyan** that cleans the Zomato Bangalore restaurant listings in **Excel**, analyses them with **SQL**, and presents the findings in a **Power BI** dashboard.

![Dashboard](powerbi/Zomato_Restaurants_Dashboard.png) 

## 🎯 Business Question

> **What makes a restaurant rated well on Zomato in Bangalore?**
> Do table booking, online ordering, price, popularity, cuisine, location or restaurant type go together with higher ratings?

## 🔑 Key Findings

All figures are from **9,187 rated restaurants** (12,106 unique restaurants after cleaning).

| # | Finding | Evidence |
|---|---------|----------|
| 1 | Overall rating is moderate | Average **3.63**, median 3.7; **23.0%** rated 4.0 or above, **6.4%** below 3.0 |
| 2 | Table booking goes with higher ratings | **4.11** (921 restaurants) vs **3.58** (8,266), a gap of **+0.54 stars** |
| 3 | Online ordering makes little difference | 3.65 with online order vs 3.59 without |
| 4 | Premium pricing goes with higher ratings | Average rating by price band: 3.55, 3.56, 3.66 and **3.99** (premium), a gap of +0.44 |
| 5 | Popular places rate higher | Average rating by votes band: 3.42, 3.68, 3.90 and **4.27** for the most-voted group |
| 6 | Fine Dining and Pubs lead the restaurant types | Fine Dining **4.14**, Pub **4.05**; Quick Bites 3.53, Food Court 3.43 |
| 7 | Asian and American cuisines rate highest | Asian **4.08**, American **4.02** (groups of 50+ rated restaurants) |
| 8 | Lavelle Road is the top-rated area | **4.07** across 51 rated restaurants |

> These are **associations, not causes**. Premium restaurants are more likely to take bookings and attract votes, so the factors overlap.

## 🛠️ Tools Used

| Tool | Used for |
|------|----------|
| **Microsoft Excel** | Data cleaning, helper columns, 7 PivotTables and charts, Insights sheet, Cleaning Log |
| **SQL (SQLite, DB Browser)** | 23 queries: CTEs, window functions (`NTILE`, `RANK`), views |
| **Power BI** | Interactive dashboard with KPI cards, 7 charts and 3 slicers |

## 📦 Dataset

- **Source:** [Zomato Bangalore Restaurants on Kaggle](https://www.kaggle.com/datasets/himanshupoddar/zomato-bangalore-restaurants) (`zomato.csv`)
- **Raw size:** 56,236 rows
- The raw file is **not stored in this repo**. Download it from Kaggle and check the licence on the dataset page.

## 🧹 Data Cleaning (Excel)

| Step | Action | Result |
|------|--------|--------|
| 1 | Removed text-heavy and unused columns (reviews, menu, url, phone, address, dish liked, listed-in fields) | 9 columns kept |
| 2 | Removed stale empty columns | Clean structure |
| 3 | Removed 4,519 rows corrupted by line breaks in review text | 56,236 → 51,717 rows |
| 4 | Renamed headers to clear business names | Consistent schema |
| 5 | Repaired text encoding (é, è, ñ, â, ê, û, °) | 269 rows, 65 names fixed |
| 6 | Replaced blanks with `Unknown` | Location 21, Rest Type 227, Cuisines 45 |
| 7 | Removed exact duplicate rows | 51,717 → 22,947 rows |
| 8 | Second pass: kept the highest-voted row per Name + Location | 22,947 → **12,106 rows** |
| 9 | Deleted the Power Query link and pointed all pivots at the clean table | Refresh no longer overwrites cleaning |
| 10 | Converted `4.1 /5` text to a numeric Rating and added Rating Status | **9,187 rated** |
| 11 | Converted Cost For Two to numeric (removed thousands commas) | 9,148 rated rows with cost |
| 12 | Added Cost Band, Votes Band, Primary Cuisine, Main Rest Type | Analysis-ready groups |
| 13 | Analysis rule: groups need **50+ rated restaurants**; averages use rated rows only | Avoids tiny-sample rankings |

## 📊 Stage 1: Excel

- Table `tblZomato`, 7 PivotTables with charts, an Insights sheet and a Cleaning Log sheet
- Workbook: [Zomato_Restaurants_Analysis.xlsx](excel/Zomato_Restaurants_Analysis.xlsx)

## 🗄️ Stage 2: SQL

All queries are in [`sql/queries.sql`](sql/queries.sql). Import the cleaned CSV as `zomato_import` (tick **Column names in first line**), then run **PART 0** to build the `zomato` table and the `v_rated` view.

| Query | Question | Screenshot |
|-------|----------|-----------|
| Q4 | Overall KPIs: rated count, average, share 4+ and below 3 | [view](sql/images/q04_overall_kpis.png) |
| Q7 | Does table booking go with higher ratings? | [view](sql/images/q07_table_booking.png) |
| Q9 | Rating by price band | [view](sql/images/q09_price_band.png) |
| Q10 | Rating by votes band | [view](sql/images/q10_votes_band.png) |
| Q13 | Top 10 cuisines (50+ rated) | [view](sql/images/q13_top_cuisines.png) |
| Q15 | Top 10 locations (50+ rated) | [view](sql/images/q15_top_locations.png) |
| Q17 | Rating by restaurant type | [view](sql/images/q17_restaurant_types.png) |
| Q19 | Hidden gems: rating 4.3+, cost up to 500, 100 to 999 votes | [view](sql/images/q19_hidden_gems.png) |

The file also covers rating distribution, online order, online × booking, price × booking, votes quartiles (`NTILE`), best restaurant per busy location (`RANK`), chains by number of locations, and summary views for drivers, locations and cuisines.

## 📈 Stage 3: Power BI

- **5 KPI cards, 7 charts, 3 slicers** (Location, Restaurant Type, Online Order)
- Comparison charts start their axis at **3.0** to make differences readable; this is stated in the chart subtitles.
- Measures are in the `.pbix` file. Example:

```DAX
Rated 4 Plus % =
DIVIDE (
    CALCULATE ( [Rated Restaurants], Zomato[Rating] >= 4 ),
    [Rated Restaurants]
)
```

## 📁 Repo Structure

```
excel-sql-powerbi-zomato-restaurant-ratings-analysis/
├── excel/
│   └── Zomato_Restaurants_Analysis.xlsx
├── sql/
│   ├── queries.sql
│   └── images/              # 8 query result screenshots
├── data/                    # download zomato.csv from Kaggle (not stored here)              
└── powerbi/
    ├── Zomato_Restaurants_Analysis.pbix
    ├── Zomato_Restaurants_Dashboard.pdf
    └── Zomato_Restaurants_Dashboard.png
```

## 🔁 How to Reproduce

1. Download `zomato.csv` from Kaggle and follow the 13 steps in the Cleaning Log.
2. Import the cleaned CSV into DB Browser for SQLite as `zomato_import` and run `sql/queries.sql`.
3. Open the Power BI file and refresh against the cleaned data.

## ⚠️ Limitations

- About **24%** of listings (2,919) have no usable rating, so averages describe rated restaurants only.
- The address column was removed, so branches of the same chain in one locality are merged into one row.
- Findings are associations, not proof of cause.
- The data is a single Kaggle snapshot and may not reflect Zomato today.

## 👩‍💻 Author

**Imanathul Reyyan**, BSc Applied Data Analytics, University of Colombo
🔗 GitHub: [imanathulreyyan](https://github.com/imanathulreyyan) | 🌐 Portfolio: [imanathulreyyan.github.io](https://imanathulreyyan.github.io)

*Project 18 of 19 in my data analytics portfolio (Excel → SQL → Power BI → combined projects).*
