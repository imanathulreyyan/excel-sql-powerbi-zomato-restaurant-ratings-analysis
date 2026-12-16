# 🍽️ Zomato Bangalore Restaurants Analysis: What Makes a Restaurant Rated Well?

![Excel](https://img.shields.io/badge/Excel-Cleaning%20%26%20Pivots-217346?logo=microsoftexcel&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-SQLite%20%7C%2023%20Queries-003B57?logo=sqlite&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Ratings%20Dashboard-F2C811?logo=powerbi&logoColor=black)
![Dataset](https://img.shields.io/badge/Data-Zomato%20Bangalore%20Restaurants%20(Kaggle)-E23744)

A combined **Excel + SQL + Power BI** project that answers one business question: **which factors go together with a high Zomato rating in Bangalore, and where are the best restaurants?** The same numbers are produced in every tool, so each stage can be checked against the others.

![Dashboard](powerbi/Zomato_Dashboard.png)

---

## 🎯 Business Question

Most Zomato ratings sit in the middle, so a rating alone does not tell a diner or a restaurant owner much. This project finds:

- 📅 How ratings are spread, and how rare a 4.0 or above really is
- 🪑 Whether table booking and online ordering go together with higher ratings
- 💰 Whether price and popularity (votes) go together with higher ratings
- 🍜 Which restaurant types, cuisines and areas rate best
- 💎 Which affordable restaurants are rated highly but are not yet famous (hidden gems)

---

## 🔑 Key Findings

All figures use **9,187 rated restaurants** out of 12,106 unique restaurants.

| # | Finding | Evidence |
|---|---|---|
| 1 | **A 4.0 rating is uncommon** | Average **3.63**, median 3.7; only **23.0%** are rated 4.0 or above and **6.4%** are below 3.0 |
| 2 | **Table booking goes with higher ratings** | **4.11** with booking (921 restaurants) against **3.58** without (8,266): **+0.54 stars** |
| 3 | **Online ordering makes little difference** | 3.65 with online ordering (5,594) against 3.59 without (3,593): +0.06 |
| 4 | **Premium prices go with higher ratings** | By cost for two: 3.55, 3.56, 3.66 and **3.99** for Premium, above 800 (1,154 restaurants): +0.44 |
| 5 | **Popular places rate higher** | By votes: 3.42, 3.68, 3.90 and **4.27** for 1,000+ votes (477 restaurants): +0.85 |
| 6 | **Fine Dining and Pubs lead the restaurant types** | Fine Dining **4.14** (90), Pub **4.05** (90); Quick Bites 3.53 (3,497) and Food Court 3.43 (165) are lowest |
| 7 | **Asian and American cuisines rate highest** | Asian **4.08** (60), American **4.02** (66), Continental 3.89 (284) |
| 8 | **Lavelle Road is the top-rated area** | **4.07** across 51 rated restaurants, ahead of Koramangala 5th Block (3.92) and Church Street (3.90) |
| 9 | **Hidden gems exist** | Belgian Waffle Factory (4.9, cost for two 400), Taaza Thindi (4.7, cost 100) and Natural Ice Cream, Indiranagar (4.6, cost 200) are rated 4.3+, cost 500 or less and have under 1,000 votes |
| 10 | **A quarter of listings have no usable rating** | 2,919 of 12,106 listings (24%), so every average describes rated restaurants only |

**Recommendation:** treat table booking and premium pricing as quality signals when ranking or suggesting places, but test them before relying on them. Give hidden gems more visibility, and do not expect online ordering alone to lift ratings.

> ⚠️ These are **associations, not causes**. Premium restaurants are more likely to take bookings and gather votes, so the factors overlap.

---

## 🧰 Tools and Workflow

| Stage | Tool | What was done |
|---|---|---|
| 1️⃣ Clean and explore | **Microsoft Excel** | 13-step Cleaning Log, Excel Table `tblZomato`, helper columns, seven PivotTables with charts, an Insights sheet |
| 2️⃣ Query | **SQL (SQLite, DB Browser)** | 23 queries with `GROUP BY`, `CASE WHEN`, CTEs, `NTILE`, `RANK` and three views |
| 3️⃣ Visualise | **Power BI Desktop** | One-page ratings dashboard (see Stage 3) |

---

## 📦 Dataset

- **Source:** [Zomato Bangalore Restaurants on Kaggle](https://www.kaggle.com/datasets/himanshupoddar/zomato-bangalore-restaurants) (licence: see the dataset page on Kaggle)
- **File used:** `zomato.csv`
- **Raw size:** 56,236 rows
- **Final size:** 12,106 unique restaurants, of which 9,187 have a rating

The raw file is not stored in this repository. Download it from Kaggle and place it in `data/`.

Nine columns were kept from the original file:

| Column | Meaning |
|---|---|
| `Name` | Restaurant name |
| `Online Order` | Yes or No: orders can be placed online |
| `Book Table` | Yes or No: tables can be booked |
| `Rate Raw` | Original rating text, such as `4.1 /5` |
| `Votes` | Number of votes (reviews) |
| `Location` | Bangalore locality |
| `Rest Type` | Restaurant type (can list more than one) |
| `Cuisines` | Cuisines served (comma separated) |
| `Cost Raw` | Approximate cost for two people, as text |

Helper columns added in Excel: `Rating`, `Rating Status`, `Cost For Two`, `Cost Band`, `Votes Band`, `Primary Cuisine` and `Main Rest Type`.

---

## 🧹 Data Cleaning

Every step is recorded in [`excel/Zomato_Cleaning_Log.csv`](excel/Zomato_Cleaning_Log.csv) and in the `Cleaning_Log` sheet of the workbook.

| Step | Action | Result |
|---|---|---|
| 1 | Removed text-heavy and unused columns (`reviews_list`, `menu_item`, `url`, `phone`, `address`, `dish_liked`, `listed_in(type)`, `listed_in(city)`) | 9 columns kept |
| 2 | Removed stale empty columns left by the export | Clean structure |
| 3 | Removed rows corrupted by line breaks inside review text | 4,519 removed, 56,236 → 51,717 |
| 4 | Renamed headers to clear business names | Consistent schema |
| 5 | Repaired text encoding (é, è, ñ, â, ê, û, °) with wildcard replace | 269 rows, 65 names |
| 6 | Replaced blanks with `Unknown` | Location 21, Rest Type 227, Cuisines 45 |
| 7 | Removed exact duplicate rows | 28,770 removed, 51,717 → 22,947 |
| 8 | Second pass: sorted by Votes and kept one row per Name + Location | 10,841 removed, 22,947 → **12,106** |
| 9 | Deleted the Power Query link and pointed every pivot at `tblZomato` | Refresh no longer overwrites the cleaning |
| 10 | Converted `4.1 /5` text into a numeric `Rating` and added `Rating Status` | **9,187 rated** |
| 11 | Converted `Cost For Two` to a number (removed thousands commas) | 9,148 rated rows with a cost |
| 12 | Added `Cost Band`, `Votes Band`, `Primary Cuisine`, `Main Rest Type` | Analysis-ready groups |
| 13 | Analysis rule: ranked groups need **50+ rated restaurants**; averages use rated rows only | No tiny-sample rankings |

Decisions and checks:

- **Exact-duplicate removal was not enough.** The same restaurant appears several times with slightly different vote counts, so step 7 still left 22,947 rows for about 12,100 restaurants. Step 8 keeps the highest-voted row per Name + Location. The ranking charts were refreshed after this change.
- **Not every listing has a rating.** The raw file holds text such as `NEW`, `-` or blank. These stay in the data as *not rated* and are left out of every average.
- **A 50-restaurant rule protects the rankings.** A cuisine or area with only a handful of rated restaurants can top a list by luck, so only groups with 50+ rated restaurants are ranked.
- **Power BI and SQL use the cleaned file.** The Excel cleaning is the single source, so all three stages return the same numbers.

---

## 📊 Stage 1: Excel

File: [`excel/Zomato_Restaurants_Analysis.xlsx`](excel/Zomato_Restaurants_Analysis.xlsx)

The data is an Excel Table named `tblZomato` on the `zomato_clean_raw` sheet. Seven PivotTables with charts sit on the analysis sheets, an `Insights` sheet holds the conclusions and a `Cleaning_Log` sheet holds the 13 steps.

| PivotTable | Question |
|---|---|
| Online ordering | Does online ordering go with a higher rating? |
| Table booking | Does table booking go with a higher rating? |
| Price band | Rating by cost band |
| Votes band | Rating by number of votes |
| Cuisines | Top cuisines (50+ rated restaurants only) |
| Locations | Top locations (50+ rated restaurants only) |
| Restaurant types | Rating by restaurant type (50+ rated restaurants only) |

- The cuisine, location and restaurant type pivots use a **Value Filter** (count of rated restaurants of 50 or more) before sorting.
- Chart titles show the key result, for example `Table booking: 4.11 vs 3.58`.
- A Power Query link left behind by *Data, From Text/CSV* was deleted so that **Refresh All** cannot replace the cleaned data with the raw file.
- Every pivot was repointed to `tblZomato`, because each PivotChart had a hidden second pivot with its own old data source.

---

## 🗄️ Stage 2: SQL

Files: [`sql/queries.sql`](sql/queries.sql) and the result screenshots in [`sql/images/`](sql/images/)

`sql/queries.sql` contains all 23 queries in six parts. Result screenshots are included for the 8 key queries (4, 7, 9, 10, 13, 15, 17 and 19), which are linked in the table below.

Export the cleaned sheet as CSV and import it into DB Browser for SQLite as `zomato_import` with **Column names in first line** ticked. Then run **PART 0**, which builds the typed table `zomato` and the view `v_rated` (rated restaurants only). Part 6 creates three views for Power BI.

| # | Query | What it answers |
|---|---|---|
| 1 | Preview | First rows of the table |
| 2 | Size | Rows, locations, cuisines |
| 3 | Rating status | How many restaurants have a rating |
| 4 | Overall KPIs | [Screenshot](sql/images/q04_overall_kpis.png) |
| 5 | Rating distribution | Half-star bands |
| 6 | Online ordering vs rating | Average rating with and without |
| 7 | Table booking vs rating | [Screenshot](sql/images/q07_table_booking.png) |
| 8 | Online ordering and booking together | 2 x 2 comparison |
| 9 | Price band vs rating | [Screenshot](sql/images/q09_price_band.png) |
| 10 | Votes band vs rating | [Screenshot](sql/images/q10_votes_band.png) |
| 11 | Votes quartiles | `NTILE(4)` quartiles against rating |
| 12 | Price band and table booking | Do booking and price overlap? |
| 13 | Top 10 cuisines | [Screenshot](sql/images/q13_top_cuisines.png) |
| 14 | Bottom 10 cuisines | Lowest rated cuisines (50+ rated) |
| 15 | Top 10 locations | [Screenshot](sql/images/q15_top_locations.png) |
| 16 | Bottom 10 locations | Lowest rated areas (50+ rated) |
| 17 | Restaurant types | [Screenshot](sql/images/q17_restaurant_types.png) |
| 18 | Best known restaurants | The 10 with the most votes |
| 19 | Hidden gems | [Screenshot](sql/images/q19_hidden_gems.png) |
| 20 | Best restaurant in each busy area | `RANK() OVER (PARTITION BY ...)` |
| 21 | Chains | Names found in the most locations |
| 22 | Driver summary view | Each factor with its gap to the overall average |
| 23 | Location view check | Reads `v_location_summary` |

```sql
-- Q7: table booking vs rating
SELECT book_table,
       COUNT(*)              AS restaurants,
       ROUND(AVG(rating), 2) AS avg_rating
FROM v_rated
GROUP BY book_table;
```

### ⭐ How ratings are spread

| Rating band | Restaurants | Share of rated |
|---|---|---|
| Below 3.0 | 591 | 6.4% |
| 3.0 to 3.4 | 2,460 | 26.8% |
| 3.5 to 3.9 | 4,022 | 43.8% |
| 4.0 to 4.4 | 1,915 | 20.8% |
| 4.5 and above | 199 | 2.2% |

Overall: average **3.63**, median 3.7, lowest 1.8, highest 4.9.

### 🪑 Booking, price and votes against rating

| Factor | Group | Restaurants | Average rating |
|---|---|---|---|
| Table booking | No | 8,266 | 3.58 |
| Table booking | Yes | 921 | **4.11** |
| Online ordering | No | 3,593 | 3.59 |
| Online ordering | Yes | 5,594 | 3.65 |
| Cost for two | Budget (up to 300) | 3,193 | 3.55 |
| Cost for two | Moderate (301 to 500) | 2,913 | 3.56 |
| Cost for two | Upscale (501 to 800) | 1,888 | 3.66 |
| Cost for two | Premium (above 800) | 1,154 | **3.99** |
| Votes | Under 50 | 4,432 | 3.42 |
| Votes | 50 to 199 | 2,500 | 3.68 |
| Votes | 200 to 999 | 1,778 | 3.90 |
| Votes | 1,000+ | 477 | **4.27** |

### 🍽️ Restaurant types (all 15 with 50+ rated restaurants)

| Restaurant type | Rated restaurants | Average rating |
|---|---|---|
| Fine Dining | 90 | **4.14** |
| Pub | 90 | 4.05 |
| Lounge | 75 | 3.88 |
| Bar | 143 | 3.87 |
| Dessert Parlor | 509 | 3.82 |
| Cafe | 535 | 3.79 |
| Casual Dining | 2,209 | 3.72 |
| Beverage Shop | 272 | 3.66 |
| Sweet Shop | 130 | 3.59 |
| Bakery | 284 | 3.57 |
| Kiosk | 50 | 3.56 |
| Delivery | 540 | 3.56 |
| Quick Bites | 3,497 | 3.53 |
| Takeaway | 449 | 3.51 |
| Food Court | 165 | 3.43 |

### 🍜 Top 10 cuisines and 📍 top 10 areas (50+ rated restaurants)

| Cuisine | Rated | Avg | | Area | Rated | Avg |
|---|---|---|---|---|---|---|
| Asian | 60 | **4.08** | | Lavelle Road | 51 | **4.07** |
| American | 66 | 4.02 | | Koramangala 5th Block | 242 | 3.92 |
| Continental | 284 | 3.89 | | Church Street | 54 | 3.90 |
| Finger Food | 92 | 3.85 | | Koramangala 4th Block | 102 | 3.84 |
| Italian | 119 | 3.83 | | Residency Road | 71 | 3.83 |
| Desserts | 351 | 3.82 | | Richmond Road | 63 | 3.82 |
| Seafood | 67 | 3.79 | | MG Road | 78 | 3.81 |
| Cafe | 531 | 3.79 | | Indiranagar | 438 | 3.79 |
| Ice Cream | 209 | 3.77 | | Jayanagar | 292 | 3.76 |
| Healthy Food | 87 | 3.72 | | Koramangala 7th Block | 129 | 3.75 |

### 💎 Hidden gems (Q19)

Rated 4.3 or above, cost for two up to 500, and between 100 and 999 votes.

| Restaurant | Area | Cuisine | Votes | Rating | Cost for two |
|---|---|---|---|---|---|
| Belgian Waffle Factory | Koramangala 5th Block | Desserts | 201 | 4.9 | 400 |
| Belgian Waffle Factory | Vasanth Nagar | Desserts | 392 | 4.8 | 400 |
| Belgian Waffle Factory | Kalyan Nagar | Desserts | 265 | 4.8 | 400 |
| Taaza Thindi | Banashankari | South Indian | 651 | 4.7 | 100 |
| Natural Ice Cream | Indiranagar | Ice Cream | 945 | 4.6 | 200 |
| Kurtoskalacs | Koramangala 5th Block | Desserts | 342 | 4.6 | 400 |
| Corner House Ice Cream | Koramangala 5th Block | Ice Cream | 283 | 4.6 | 400 |
| Mugful Of Stories | Kalyan Nagar | Desserts | 274 | 4.6 | 300 |
| The Blue Wagon - Kitchen | Jayanagar | Cafe | 256 | 4.6 | 400 |
| Apsara Ice Cream | Indiranagar | Ice Cream | 206 | 4.6 | 200 |

The query returns 15 rows; the full list is in `sql/queries.sql` output.

---

## 📉 Stage 3: Power BI

Files: [`powerbi/Zomato_Restaurants.pbix`](powerbi/Zomato_Restaurants.pbix), [`powerbi/Zomato_Dashboard.pdf`](powerbi/Zomato_Dashboard.pdf), [`powerbi/Zomato_Dashboard.png`](powerbi/Zomato_Dashboard.png) and the canvas image [`powerbi/Zomato_Dashboard_Background.png`](powerbi/Zomato_Dashboard_Background.png)

A one-page dashboard built on the cleaned data (12,106 restaurants, 9,187 rated) with a custom dark red and black canvas.

- **5 KPI cards:** rated restaurants (9,187), average rating (3.63), rated 4.0 or above (23.0%), table booking lift (+0.54) and premium price lift (+0.44)
- **7 visuals:** rating distribution, table booking, price band, votes band, top 10 cuisines, top 10 locations and restaurant types
- **3 slicers:** Location, Restaurant Type and Online Order
- **Key Business Insights** strip with three plain-language findings: table booking goes with higher ratings, popular places rate higher, and where to look
- Comparison charts start their axis at **3.0** so the differences are readable. The chart subtitles say so.
- Cuisine, location and type rankings only include groups with 50+ rated restaurants.

### 🧮 DAX measure

```dax
Rated 4 Plus % =
DIVIDE (
    CALCULATE ( [Rated Restaurants], Zomato[Rating] >= 4 ),
    [Rated Restaurants]
)
```

The denominator is rated restaurants, not all listings: 2,114 of 9,187 is **23.0%**. Dividing by all 12,106 listings would wrongly give 17.5%, because unrated restaurants cannot be 4.0 or above.

The other measures (average rating, rated restaurants, the booking and price lifts) are in the `.pbix` file.

---

## 🗂️ Repository Structure

```
excel-sql-powerbi-zomato-restaurant-ratings-analysis/
├── README.md
├── .gitignore
├── excel/
│   ├── Zomato_Restaurants_Analysis.xlsx
│   └── Zomato_Cleaning_Log.csv
├── sql/
│   ├── queries.sql
│   └── images/            (8 query result screenshots)
├── data/                  (raw CSV is not stored, see Dataset)
└── powerbi/
    ├── Zomato_Restaurants.pbix
    ├── Zomato_Dashboard.pdf
    ├── Zomato_Dashboard.png
    └── Zomato_Dashboard_Background.png
```

## ▶️ How to Reproduce

1. Download `zomato.csv` from the Kaggle dataset page and put it in `data/`.
2. **Excel:** keep the 9 columns, follow the 13 steps in the Cleaning Log, convert the range to a Table named `tblZomato`, add the helper columns and build the seven PivotTables.
3. **SQL:** export the cleaned sheet as CSV. In DB Browser for SQLite, import it as `zomato_import` (first line as column names), then run `sql/queries.sql` from PART 0.
4. **Power BI:** open the `.pbix`, or load the cleaned CSV, add the measures, and set `powerbi/Zomato_Dashboard_Background.png` as the canvas background.

---

## ⚠️ Limitations

- **Association, not cause.** Premium restaurants are also more likely to take bookings and gather votes. The results show what goes together with a high rating, not what produces it.
- **About 24% of listings have no usable rating** (2,919 of 12,106). Every average describes rated restaurants only, and unrated places may differ.
- **The address column was removed**, so two branches of one chain in the same locality count as one restaurant.
- **Votes and ratings move together.** A restaurant with few votes can have an extreme rating, so the under-50-votes band is less reliable than the 1,000+ band.
- **Prices are the listed cost for two**, not what each diner pays.
- **One Kaggle snapshot.** It does not show how ratings or restaurants have changed, and it may not match Zomato today.
- **The chart axes start at 3.0** to show differences clearly, which makes gaps look larger than they would on a zero-based axis. The values are printed on the charts.

---

## 👩‍💻 Author

**Imanathul Reyyan**
BSc Applied Data Analytics, University of Colombo

🔗 [LinkedIn](https://www.linkedin.com/in/imanathul-reyyan) · 🌐 [Portfolio](https://imanathulreyyan.github.io)

*Data: Zomato Bangalore Restaurants, Kaggle.*
