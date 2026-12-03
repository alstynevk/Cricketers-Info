# Global Cricket Talent & Data Quality Analytics (SQL • Excel • Power BI)

## Project Overview
An end-to-end analytics project evaluating **17,385 international and domestic cricket player profiles** across **90 countries** and **6 continents**. Using **MS SQL Server (T-SQL)**, **Microsoft Excel**, and **Power BI (DAX)**, this project audits raw sports API data quality, standardizes inconsistent player role taxonomies, and uncovers global talent distribution, tactical skill mixes, and women's cricket representation gaps.

---

## Business Objectives
1. **Data Quality Governance:** Identify and isolate corrupted dates, placeholder birthdates, missing skill attributes, and default profile imagery before downstream reporting.
2. **Global Talent Mapping:** Quantify player volume across regions and nations to distinguish established Test nations from emerging T10/Associate markets.
3. **Tactical Scouting Mix:** Analyze batting handedness, pace vs. spin ratios, and standardized role balance (Bowler, Batsman, Allrounder, Wicketkeeper).
4. **Inclusion Benchmarking:** Measure female player representation across continents and major cricket boards to highlight high-impact development markets.

---

## Key Analytical Findings
* **Critical Data Quality Discovery (35.0% Placeholder DOBs):** Exactly **6,081 records (35.0%)** use default `01-01-2000` through `01-01-2004` dates of birth—concentrated heavily in Europe (**47.3%**)—alongside **25 unparseable dates** (e.g., `0000-00-00`, `0992-12-03`). Isolating these anomalies yields an accurate mean player age of **33.7 years** (median **33.1 years**, *n* = 11,252).
* **Profile Completeness Gaps:** `battingstyle` is missing in **42.1%** (7,322 rows), `bowlingstyle` is missing in **54.7%** (9,502 rows), and **76.4%** (13,282 rows) rely on a generic `placeholder.png` photo.
* **Europe Surpasses Asia in Volume:** **Europe leads globally with 8,226 players (47.3%)**, driven by European Cricket Series (ECS) associate rosters (Germany: 1,040; Italy: 936; Spain: 785; Sweden: 672), ahead of **Asia (6,939 players; 39.9%)**, even though **India is the #1 individual nation (3,179 players; 18.3%)**.
* **Women's Cricket Representation Gap:** Only **6.36% (1,105 players)** are female globally. **Oceania leads at 25.0%** (New Zealand: **34.6%**, Australia: **22.7%**), followed by England (**21.1%**), whereas major European associate nations (Germany, Italy, Spain, Sweden) record **0.0%** female profiles and India stands at **3.1%** in this database.
* **Tactical Skill Distribution:** Among populated profiles, **82.5%** bat right-handed vs. **17.5%** left-handed; **67.9%** bowl pace/seam vs. **32.1%** spin.

---

## Dashboard & Analysis Previews

### 1. SQL Server (T-SQL) Data Quality & Completeness Audit
![SQL Data Quality Audit](images/screenshot_1_sql_audit.png)

### 2. MS Excel Executive Dashboard
![MS Excel Dashboard](images/screenshot_2_excel_dashboard.png)

### 3. Power BI Executive Report
![Power BI Dashboard](images/screenshot_3_powerbi_dashboard.png)

---

## Technical Stack & Skills Demonstrated
| **MS SQL Server (T-SQL)** | Schema staging, `TRY_CONVERT` date parsing, anomaly flagging, `CASE` role normalization, CTEs, Window Functions (`DENSE_RANK`, `SUM() OVER`), KPI aggregation |
| **Microsoft Excel** | Power Query ETL, `XLOOKUP`, `COUNTIFS`, dynamic KPI cards, multi-sheet Pivot Tables, Pivot Charts, interactive Slicers |
| **Power BI & DAX** | Star Schema modeling, calculated columns, `CALCULATE` / `DIVIDE` DAX measures, combo visuals, cross-filtering, executive dark-mode UI |

---

## Strategic Recommendations
1. **Enforce API Ingestion Validation:** Reject `0000-00-00` and bulk `01-01-YYYY` default dates at ingestion; require `battingstyle` and `bowlingstyle` for active league squads.
2. **Prioritize Associate Market Enrichment:** Target Germany, Italy, Spain, and Sweden—which collectively hold **3,433 players** but <30% attribute completeness—for automated profile enrichment.
3. **Expand Women's Data Coverage:** Partner with regional boards in Asia and Europe to close the female roster visibility gap relative to Oceania's 25.0% benchmark.