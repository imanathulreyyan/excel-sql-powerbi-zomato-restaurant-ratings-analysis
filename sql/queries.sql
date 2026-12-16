-- =====================================================================
-- Zomato Bangalore Restaurants: "What makes a restaurant rated well?"
-- Author : Imanathul Reyyan
-- Tool   : SQLite (DB Browser for SQLite)
-- Input  : zomato_clean.csv, the cleaned data exported from Excel
--          (one row per restaurant and location), imported as the
--          table zomato_import
-- Rule   : averages use RATED restaurants only, and rankings need
--          at least 50 rated restaurants per group
-- =====================================================================


-- =====================================================================
-- PART 0. SETUP (run once, in this order)
-- =====================================================================

-- 0.1 Build the working table with tidy snake_case column names
DROP TABLE IF EXISTS zomato;
CREATE TABLE zomato AS
SELECT
    rowid                                          AS id,
    TRIM("Name")                                   AS name,
    "Online Order"                                 AS online_order,
    "Book Table"                                   AS book_table,
    "Rate Raw"                                     AS rate_raw,
    CAST("Votes" AS INTEGER)                       AS votes,
    "Location"                                     AS location,
    "Rest Type"                                    AS rest_type,
    "Cuisines"                                     AS cuisines,
    CAST(NULLIF(TRIM("Rating"), '') AS REAL)       AS rating,
    "Rating Status"                                AS rating_status,
    CAST(NULLIF(TRIM("Cost For Two"), '') AS REAL) AS cost_for_two,
    "Cost Band"                                    AS cost_band,
    "Votes Band"                                   AS votes_band,
    "Primary Cuisine"                              AS primary_cuisine,
    "Main Rest Type"                               AS main_rest_type
FROM zomato_import;

-- 0.2 View of rated restaurants only (used by almost every query)
DROP VIEW IF EXISTS v_rated;
CREATE VIEW v_rated AS
SELECT * FROM zomato WHERE rating IS NOT NULL;


-- =====================================================================
-- PART 1. DATA CHECKS
-- =====================================================================

-- Q1. Preview the table
SELECT * FROM zomato LIMIT 10;

-- Q2. Size of the dataset
SELECT
    COUNT(*)                                  AS records,
    COUNT(DISTINCT name)                      AS unique_names,
    COUNT(DISTINCT location)                  AS locations,
    COUNT(DISTINCT primary_cuisine)           AS primary_cuisines
FROM zomato;

-- Q3. How many restaurants actually have a rating?
SELECT
    rating_status,
    COUNT(*)                                                   AS restaurants,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM zomato), 1) AS pct_of_total
FROM zomato
GROUP BY rating_status
ORDER BY restaurants DESC;


-- =====================================================================
-- PART 2. THE BIG PICTURE
-- =====================================================================

-- Q4. Overall KPIs for rated restaurants
SELECT
    COUNT(*)                                                    AS rated_restaurants,
    ROUND(AVG(rating), 2)                                       AS avg_rating,
    MIN(rating)                                                 AS lowest_rating,
    MAX(rating)                                                 AS highest_rating,
    ROUND(100.0 * SUM(rating >= 4.0) / COUNT(*), 1)             AS pct_rated_4_or_above,
    ROUND(100.0 * SUM(rating < 3.0)  / COUNT(*), 1)             AS pct_rated_below_3,
    (SELECT rating FROM v_rated ORDER BY rating
      LIMIT 1 OFFSET (SELECT COUNT(*) / 2 FROM v_rated))        AS median_rating
FROM v_rated;

-- Q5. Rating distribution (half-star bands)
SELECT
    CASE
        WHEN rating < 3.0 THEN '1. Below 3.0'
        WHEN rating < 3.5 THEN '2. 3.0 to 3.4'
        WHEN rating < 4.0 THEN '3. 3.5 to 3.9'
        WHEN rating < 4.5 THEN '4. 4.0 to 4.4'
        ELSE                   '5. 4.5 and above'
    END                                                          AS rating_band,
    COUNT(*)                                                     AS restaurants,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM v_rated), 1)  AS pct
FROM v_rated
GROUP BY rating_band
ORDER BY rating_band;


-- =====================================================================
-- PART 3. WHAT DRIVES A HIGH RATING?
-- =====================================================================

-- Q6. Online ordering vs rating
SELECT
    online_order,
    COUNT(*)                 AS restaurants,
    ROUND(AVG(rating), 2)    AS avg_rating
FROM v_rated
GROUP BY online_order
ORDER BY online_order;

-- Q7. Table booking vs rating
SELECT
    book_table,
    COUNT(*)                 AS restaurants,
    ROUND(AVG(rating), 2)    AS avg_rating
FROM v_rated
GROUP BY book_table
ORDER BY book_table;

-- Q8. Online ordering and table booking together (2 x 2)
SELECT
    online_order,
    book_table,
    COUNT(*)                 AS restaurants,
    ROUND(AVG(rating), 2)    AS avg_rating
FROM v_rated
GROUP BY online_order, book_table
ORDER BY avg_rating DESC;

-- Q9. Price band vs rating
SELECT
    cost_band,
    COUNT(*)                 AS restaurants,
    ROUND(AVG(rating), 2)    AS avg_rating,
    ROUND(AVG(cost_for_two)) AS avg_cost_for_two
FROM v_rated
WHERE cost_band <> ''
GROUP BY cost_band
ORDER BY cost_band;

-- Q10. Number of votes vs rating
SELECT
    votes_band,
    COUNT(*)                 AS restaurants,
    ROUND(AVG(rating), 2)    AS avg_rating
FROM v_rated
GROUP BY votes_band
ORDER BY votes_band;

-- Q11. Votes quartiles (NTILE) vs rating
WITH ranked AS (
    SELECT rating, votes, NTILE(4) OVER (ORDER BY votes) AS votes_quartile
    FROM v_rated
)
SELECT
    votes_quartile,
    MIN(votes)               AS min_votes,
    MAX(votes)               AS max_votes,
    COUNT(*)                 AS restaurants,
    ROUND(AVG(rating), 2)    AS avg_rating
FROM ranked
GROUP BY votes_quartile
ORDER BY votes_quartile;

-- Q12. Price band and table booking together
SELECT
    cost_band,
    book_table,
    COUNT(*)                 AS restaurants,
    ROUND(AVG(rating), 2)    AS avg_rating
FROM v_rated
WHERE cost_band <> ''
GROUP BY cost_band, book_table
ORDER BY cost_band, book_table;


-- =====================================================================
-- PART 4. CUISINES, LOCATIONS AND RESTAURANT TYPES
-- (only groups with at least 50 rated restaurants)
-- =====================================================================

-- Q13. Top 10 cuisines by average rating
SELECT
    primary_cuisine,
    COUNT(*)                 AS restaurants,
    ROUND(AVG(rating), 2)    AS avg_rating
FROM v_rated
GROUP BY primary_cuisine
HAVING COUNT(*) >= 50
ORDER BY avg_rating DESC
LIMIT 10;

-- Q14. Bottom 10 cuisines by average rating
SELECT
    primary_cuisine,
    COUNT(*)                 AS restaurants,
    ROUND(AVG(rating), 2)    AS avg_rating
FROM v_rated
GROUP BY primary_cuisine
HAVING COUNT(*) >= 50
ORDER BY avg_rating ASC
LIMIT 10;

-- Q15. Top 10 locations by average rating
SELECT
    location,
    COUNT(*)                 AS restaurants,
    ROUND(AVG(rating), 2)    AS avg_rating,
    ROUND(AVG(cost_for_two)) AS avg_cost_for_two
FROM v_rated
GROUP BY location
HAVING COUNT(*) >= 50
ORDER BY avg_rating DESC
LIMIT 10;

-- Q16. Bottom 10 locations by average rating
SELECT
    location,
    COUNT(*)                 AS restaurants,
    ROUND(AVG(rating), 2)    AS avg_rating,
    ROUND(AVG(cost_for_two)) AS avg_cost_for_two
FROM v_rated
GROUP BY location
HAVING COUNT(*) >= 50
ORDER BY avg_rating ASC
LIMIT 10;

-- Q17. Restaurant types ranked by average rating
SELECT
    main_rest_type,
    COUNT(*)                 AS restaurants,
    ROUND(AVG(rating), 2)    AS avg_rating
FROM v_rated
GROUP BY main_rest_type
HAVING COUNT(*) >= 50
ORDER BY avg_rating DESC;


-- =====================================================================
-- PART 5. RESTAURANTS WORTH A CLOSER LOOK
-- =====================================================================

-- Q18. Best known restaurants: the 10 with the most votes
SELECT name, location, main_rest_type, votes, rating, cost_for_two
FROM v_rated
ORDER BY votes DESC
LIMIT 10;

-- Q19. Hidden gems: rated 4.3 or above, affordable (up to 500 for two)
--      and still under 1,000 votes
SELECT name, location, primary_cuisine, votes, rating, cost_for_two
FROM v_rated
WHERE rating >= 4.3
  AND cost_for_two <= 500
  AND votes BETWEEN 100 AND 999
ORDER BY rating DESC, votes DESC
LIMIT 15;

-- Q20. Highest rated restaurant in each of the busiest locations
--      (locations with 50+ rated restaurants, restaurants with 200+ votes)
WITH busy AS (
    SELECT location FROM v_rated GROUP BY location HAVING COUNT(*) >= 50
),
ranked AS (
    SELECT r.location, r.name, r.rating, r.votes,
           RANK() OVER (PARTITION BY r.location
                        ORDER BY r.rating DESC, r.votes DESC) AS rnk
    FROM v_rated r
    JOIN busy b ON b.location = r.location
    WHERE r.votes >= 200
)
SELECT location, name, rating, votes
FROM ranked
WHERE rnk = 1
ORDER BY rating DESC
LIMIT 15;

-- Q21. Restaurant chains: names that appear in the most locations
SELECT
    name,
    COUNT(*)                 AS locations,
    ROUND(AVG(rating), 2)    AS avg_rating
FROM v_rated
GROUP BY name
HAVING COUNT(*) >= 5
ORDER BY locations DESC
LIMIT 10;


-- =====================================================================
-- PART 6. VIEWS FOR POWER BI
-- =====================================================================

-- V1. Every driver in one table (group, restaurants, average rating,
--     and how far each group sits from the overall average)
DROP VIEW IF EXISTS v_driver_summary;
CREATE VIEW v_driver_summary AS
SELECT 'Online order' AS driver, online_order AS grp,
       COUNT(*) AS restaurants, ROUND(AVG(rating), 2) AS avg_rating
FROM v_rated GROUP BY online_order
UNION ALL
SELECT 'Table booking', book_table, COUNT(*), ROUND(AVG(rating), 2)
FROM v_rated GROUP BY book_table
UNION ALL
SELECT 'Price band', cost_band, COUNT(*), ROUND(AVG(rating), 2)
FROM v_rated WHERE cost_band <> '' GROUP BY cost_band
UNION ALL
SELECT 'Votes band', votes_band, COUNT(*), ROUND(AVG(rating), 2)
FROM v_rated GROUP BY votes_band;

-- Q22. Read the driver view with the gap to the overall average
SELECT
    driver,
    grp,
    restaurants,
    avg_rating,
    ROUND(avg_rating - (SELECT AVG(rating) FROM v_rated), 2) AS gap_to_overall
FROM v_driver_summary
ORDER BY driver, grp;

-- V2. Location summary (50+ rated restaurants)
DROP VIEW IF EXISTS v_location_summary;
CREATE VIEW v_location_summary AS
SELECT
    location,
    COUNT(*)                                          AS rated_restaurants,
    ROUND(AVG(rating), 2)                             AS avg_rating,
    ROUND(AVG(cost_for_two))                          AS avg_cost_for_two,
    ROUND(100.0 * SUM(book_table = 'Yes') / COUNT(*), 1) AS pct_book_table,
    ROUND(100.0 * SUM(online_order = 'Yes') / COUNT(*), 1) AS pct_online_order
FROM v_rated
GROUP BY location
HAVING COUNT(*) >= 50;

-- V3. Cuisine summary (50+ rated restaurants)
DROP VIEW IF EXISTS v_cuisine_summary;
CREATE VIEW v_cuisine_summary AS
SELECT
    primary_cuisine,
    COUNT(*)                 AS rated_restaurants,
    ROUND(AVG(rating), 2)    AS avg_rating
FROM v_rated
GROUP BY primary_cuisine
HAVING COUNT(*) >= 50;

-- Q23. Check the location view
SELECT * FROM v_location_summary ORDER BY avg_rating DESC LIMIT 10;
