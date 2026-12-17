-- =====================================================================
-- Project 6: Ghana inflation vs the Bank of Ghana target (FAOSTAT CPI)
-- Tool: DB Browser for SQLite. Database: P6_Inflation.db
-- Tables (CSV files you export from your Excel file on Day 6):
--   cpi_rates  (186 rows)  one row per month, Jan 2011 to Jun 2026
--   infl_long  (372 rows)  the Unpivot result: 2 rows per month (Headline, Food)
-- Run ONE query at a time: click inside it, then press Cmd + Return
-- (or Shift + F5, "Execute current line").
-- =====================================================================

-- Q0. Create the two empty tables FIRST, with the right types.
--     Select all of Q0 (both CREATE TABLE statements) and press Cmd + Return
--     (or click the big Execute all button). Then Write Changes (Cmd + S).
--     REAL = a number with decimals, INTEGER = a whole number, TEXT = words.
--     Why: if the numbers were imported as TEXT, "9.1" > "10" would be TRUE,
--     because text is compared letter by letter. Typed columns compare as numbers.
CREATE TABLE cpi_rates (
  Date             TEXT,
  Date_ISO         TEXT,
  Year             INTEGER,
  Month_No         INTEGER,
  Month            TEXT,
  General_Index    REAL,
  General_Index_LY REAL,
  Headline_Infl    REAL,
  Food_Index       REAL,
  Food_Index_LY    REAL,
  Food_Calc        REAL,
  Food_Infl_pct    REAL,
  Variance_pp      REAL,
  Status           TEXT
);
CREATE TABLE infl_long (
  Date      TEXT,
  Date_ISO  TEXT,
  Year      INTEGER,
  Measure   TEXT,
  Rate_pct  REAL
);

-- Q1. Look at the first 10 rows (always look before you count).
--     Check: Headline_Infl shows 9.1 for 2011-01-01, and Q1b says "real".
SELECT *
FROM cpi_rates
LIMIT 10;

-- Q1b. Did the numbers arrive as numbers?  Expect: real | real | integer
SELECT typeof(Headline_Infl), typeof(Food_Infl_pct), typeof(Year)
FROM cpi_rates
LIMIT 1;

-- Q2. How many months, and the first and last date?
--     Expect 186 | 2011-01-01 | 2026-06-01
--     Date_ISO is written year-month-day, so text order = date order.
SELECT COUNT(*)      AS months,
       MIN(Date_ISO) AS first_month,
       MAX(Date_ISO) AS last_month
FROM cpi_rates;

-- Q3. The latest month.  Expect 2026-06-01 | 5.3 | 3.9 | -2.7 | Below band
SELECT Date_ISO, Headline_Infl, Food_Infl_pct, Variance_pp, Status
FROM cpi_rates
ORDER BY Date_ISO DESC
LIMIT 1;

-- Q4. CASE WHEN: work out the band status again, in SQL, and count.
--     Expect Above band 129 | Below band 9 | Within band 48
SELECT
  CASE
    WHEN Headline_Infl > 10 THEN 'Above band'
    WHEN Headline_Infl < 6  THEN 'Below band'
    ELSE 'Within band'
  END       AS sql_status,
  COUNT(*)  AS months
FROM cpi_rates
GROUP BY sql_status
ORDER BY sql_status;

-- Q5. Does SQL agree with Power Query's Status column?  Expect 0
SELECT COUNT(*) AS months_that_differ
FROM cpi_rates
WHERE CASE
        WHEN Headline_Infl > 10 THEN 'Above band'
        WHEN Headline_Infl < 6  THEN 'Below band'
        ELSE 'Within band'
      END <> Status;

-- Q6. Date filtering: average inflation in 2022.  Expect 12 | 30.9 | 33.7
SELECT COUNT(*)                      AS months,
       ROUND(AVG(Headline_Infl), 1)  AS avg_headline,
       ROUND(AVG(Food_Infl_pct), 1)  AS avg_food
FROM cpi_rates
WHERE Date_ISO BETWEEN '2022-01-01' AND '2022-12-01';

-- Q7. Date filtering: every month from January 2025.  Expect 18 rows.
--     Then count the Within band ones by eye: 3 (Sep, Oct, Nov 2025).
SELECT Date_ISO, Headline_Infl, Food_Infl_pct, Status
FROM cpi_rates
WHERE Date_ISO >= '2025-01-01'
ORDER BY Date_ISO;

-- Q8. Yearly averages with the months above, within and below the band.
--     Expect 16 rows. 2022: 12 | 30.9 | 33.7 | 12 | 0 | 0
--                     2026:  6 |  3.8 |  3.0 |  0 | 0 | 6
SELECT Year,
       COUNT(*)                                                AS months,
       ROUND(AVG(Headline_Infl), 1)                            AS avg_headline,
       ROUND(AVG(Food_Infl_pct), 1)                            AS avg_food,
       SUM(CASE WHEN Status = 'Above band'  THEN 1 ELSE 0 END) AS above,
       SUM(CASE WHEN Status = 'Within band' THEN 1 ELSE 0 END) AS within,
       SUM(CASE WHEN Status = 'Below band'  THEN 1 ELSE 0 END) AS below
FROM cpi_rates
GROUP BY Year
ORDER BY Year;

-- Q9. HAVING: years whose average inflation was above the 10% upper edge.
--     Expect 10 rows: 2012-2017 and 2022-2025.
SELECT Year, ROUND(AVG(Headline_Infl), 1) AS avg_headline
FROM cpi_rates
GROUP BY Year
HAVING AVG(Headline_Infl) > 10
ORDER BY Year;

-- Q10. Subquery: which month had the highest inflation?
--      Expect 2022-12-01 | 52.1
SELECT Date_ISO, Headline_Infl
FROM cpi_rates
WHERE Headline_Infl = (SELECT MAX(Headline_Infl) FROM cpi_rates);

-- Q11. Subquery: how many months were above the overall average?
--      Expect 15.37 | 69
SELECT
  (SELECT ROUND(AVG(Headline_Infl), 2) FROM cpi_rates) AS overall_avg,
  COUNT(*)                                             AS months_above_avg
FROM cpi_rates
WHERE Headline_Infl > (SELECT AVG(Headline_Infl) FROM cpi_rates);

-- Q12. Months when food prices rose faster than prices in general.
--      Expect 63 of 186
SELECT SUM(CASE WHEN Food_Infl_pct > Headline_Infl THEN 1 ELSE 0 END) AS food_above,
       COUNT(*)                                                       AS months
FROM cpi_rates;

-- Q13. The Unpivot in SQL.  First the table Power Query made:
--      Expect Food 186 | 2417.4   and   Headline 186 | 2859.0
SELECT Measure, COUNT(*) AS rows_, ROUND(SUM(Rate_pct), 1) AS total
FROM infl_long
GROUP BY Measure
ORDER BY Measure;

-- Q13b. ...and the same thing built from cpi_rates with UNION ALL
--       (stack one SELECT under another).  Expect the same two rows.
SELECT Measure, COUNT(*) AS rows_, ROUND(SUM(Rate_pct), 1) AS total
FROM (
  SELECT 'Headline' AS Measure, Headline_Infl AS Rate_pct FROM cpi_rates
  UNION ALL
  SELECT 'Food'     AS Measure, Food_Infl_pct AS Rate_pct FROM cpi_rates
) AS stacked
GROUP BY Measure
ORDER BY Measure;
