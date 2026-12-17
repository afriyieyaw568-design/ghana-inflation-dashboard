
# Ghana Inflation Dashboard (2011–June 2026)

Ghana inflation dashboard comparing monthly headline and food inflation with the Bank of Ghana’s 6–10% benchmark band from January 2011 to June 2026, using FAOSTAT data, Excel, Power Query, SQL and Tableau.

![Ghana inflation dashboard preview](P6_Inflation_Dashboard.png)

[Dashboard PDF](P6_Inflation_Dashboard..pdf) · [Case Study](P6_Case_Study.pdf)

## Key findings

- Headline inflation was within the 6–10% band in **48 of 186 months (25.8%)**. It was above the band in 129 months and below it in 9.
- Headline inflation peaked at **52.1% in December 2022** in this dataset.
- The June 2026 headline rate was **5.3%**, or 2.7 percentage points below the 8% benchmark.

## How I built it

- **Excel and Power Query:** Reshaped 594 source rows, matched each month to the same month a year earlier, calculated inflation rates, and built the dashboard.
- **SQLite:** Cross-checked the band classifications and summary counts. See the [SQL queries](P6_SQL_Queries.sql).
- **Tableau:** Built a dashboard that lets you test different inflation targets. See the [packaged workbook](P6_Inflation_Tableau.twbx).

## Project files

[Excel workbook](P6_Inflation_Yaw.xlsx) · [SQLite database](P6_Inflation.db) · [Source CSV](P6_Ghana_CPI.csv) · [Monthly rates](cpi_rates.csv) · [Chart data](infl_long.csv)

## Data and limitations

Source: FAO, [FAOSTAT Consumer Price Indices](https://www.fao.org/faostat/en/#data/CP), Ghana, accessed 12 December 2026. The source data start in January 2010; the year-over-year rates start in January 2011.

I used the same 8% benchmark across all years for comparison, even though historical targets changed. Some recent values were imputed by FAO, and the figures can differ from Ghana Statistical Service releases. See [FAO’s data use terms](https://www.fao.org/contact-us/terms/db-terms-of-use/en/).
