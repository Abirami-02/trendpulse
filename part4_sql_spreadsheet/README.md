# Part 4 - SQL & Spreadsheet Analysis (TrendPulse)

This part analyses YouTube trending-video data for three countries (US, GB, IN) using two tools:

* **MySQL** - a 3-table relational database, loaded from CSV files and queried with SQL.
* **Excel** - a workbook with a pivot table, lookups, formulas, filters, sorting, conditional formatting and named ranges.

At the end, values from both tools are compared to show that they agree.

## Contents
1. [Folder structure](#folder-structure)
2. [Tools and how to run](#tools-and-how-to-run)
3. [How the tables were prepared (pandas)](#how-the-tables-were-prepared-pandas)
4. [Schema design decisions](#schema-design-decisions)
5. [Row counts after loading](#row-counts-after-loading)
6. [SQL queries and outputs](#sql-queries-and-outputs)
7. [Clause coverage](#clause-coverage)
8. [The Excel workbook](#the-excel-workbook)
9. [Cross-check: SQL vs Excel](#cross-check-sql-vs-excel)

---

## Folder structure
```
part4_sql_spreadsheet/
├── trendpulse.sql              # creates the database, tables, loads data, all queries
├── trendpulse_briefing.xlsx    # Excel workbook (Summary, Records, Lookup, Pivot)
├── README.md                   # this file
└── data/
    ├── categories.csv
    ├── videos.csv
    └── trending_records.csv
```

## Tools and how to run
* **Python 3 + pandas** - prepares the three tables (`data/categories.csv`, `data/videos.csv`, `data/trending_records.csv`).
* **MySQL Workbench** - runs the SQL script.
* **Excel** - the workbook `trendpulse_briefing.xlsx`.

**Run order**
1. **Prepare the CSVs** (pandas) so that the three files exist in `data/`.
2. **Run the SQL.** In MySQL Workbench, open `trendpulse.sql` (File -> Open SQL Script) and run it. It creates the database `trendpulse`, the three tables, loads the CSVs and runs the queries.
   * If the load step uses `LOAD DATA LOCAL INFILE` and fails, enable `OPT_LOCAL_INFILE=1` in the connection's *Advanced* tab, or load each CSV with the **Table Data Import Wizard** instead.
   * Load order matters: parents first (`categories` -> `videos` -> `trending_records`) so the foreign keys hold.
3. **Open the workbook** `trendpulse_briefing.xlsx`.

**How the Excel records sheet was built:** a small Python script (`make_records_xlsx.py`) joined the three CSVs into one flat table (45,860 rows x 11 columns) and wrote it with the lookup table to `trendpulse_data.xlsx`. That file was opened in Excel and saved as `trendpulse_briefing.xlsx`, and all the Excel work below was done by hand in Excel.

---

## How the tables were prepared (pandas)
The raw data is three files (US, GB, IN) with 46,230 rows in total, plus a category lookup file. The same cleaning rules were used as in Parts 1-3:

| Step | Rule | Rows after |
|---|---|---|
| Start | US + GB + IN combined | 46,230 |
| 1 | Drop rows with blank `likes` or `comment_count` | 46,182 |
| 2 | Drop videos marked `video_error_or_removed` | 46,090 |
| 3 | Drop duplicates on (`country`, `video_id`, `trending_date`) | 45,860 |

The cleaned data was then split into three tables:

* **`categories`** - the lookup file, unchanged (17 rows).
* **`videos`** - one row per unique `video_id` (first occurrence), holding title, channel, category and publish time. A video can trend in several countries, so it is stored once.
* **`trending_records`** - one row per video per day per country, with a new surrogate key `record_id`.

## Schema design decisions
```
categories (category_id PK, category_name UNIQUE)
     |  1
     |             videos (video_id PK, title, channel_title, category_id FK, publish_time)
     |  many            |  1
     +------------------+
                        |  many
          trending_records (record_id PK, video_id FK, country, trending_date,
                            views, likes, dislikes, comment_count;
                            UNIQUE (video_id, country, trending_date))
```

* **Three tables, two foreign keys.** A video's title, channel and category are stored once in `videos` instead of on every trending day, so there is no repeated data (normalisation).
* **Primary keys:** `category_id`, `video_id`, `record_id`.
* **Foreign keys:** `videos.category_id` -> `categories.category_id` and `trending_records.video_id` -> `videos.video_id`. They stop a record from pointing to a video or category that does not exist.
* **`UNIQUE (video_id, country, trending_date)`** puts the duplicate rule from the cleaning step into the database itself, so the same video cannot be stored twice for the same country and day.
* **`video_id` uses a binary collation (`utf8mb4_bin`)** because YouTube IDs are case-sensitive. The foreign key column in `trending_records` must use the same collation.
* **Numeric columns** (`views`, `likes`, `dislikes`, `comment_count`) are `BIGINT` because view counts exceed 100 million.
* **`record_id` is a surrogate key** created during data preparation. Its exact numbers depend on the sort order before numbering, but `video_id`, `trending_date` and `views` do not.

## Row counts after loading
| table_name | row_count |
|---|---|
| categories | 17 |
| videos | 14,684 |
| trending_records | 45,860 |

Records per country: US 15,952, GB 14,954, IN 14,954.

---

## SQL queries and outputs
All queries run on the `trendpulse` database. Each query shows its SQL and its output.

### Q1 - SELECT / WHERE / ORDER BY / LIMIT / alias: the 10 most-viewed US records
```sql
SELECT video_id, trending_date, views AS record_views
FROM trending_records
WHERE country = 'US'
ORDER BY views DESC
LIMIT 10;
```
```
+-------------+---------------+--------------+
| video_id    | trending_date | record_views |
+-------------+---------------+--------------+
| HPG-bd_JLxn | 2018-01-11    |    129229245 |
| yd4LMLxXzWE | 2018-01-06    |    119711498 |
| HPG-bd_JLxn | 2018-01-10    |    109129467 |
| Nc1MUQvmyWO | 2017-12-18    |     97553795 |
| yd4LMLxXzWE | 2018-01-05    |     97342335 |
| HPG-bd_JLxn | 2018-01-09    |     90679797 |
| Nc1MUQvmyWO | 2017-12-17    |     83611280 |
| h5eHGd1GiiS | 2017-12-11    |     82623566 |
| yd4LMLxXzWE | 2018-01-04    |     80368655 |
| HPG-bd_JLxn | 2018-01-08    |     70261074 |
+-------------+---------------+--------------+
```
`WHERE` keeps only US rows, `ORDER BY ... DESC` puts the largest first, `LIMIT 10` keeps ten rows, and `AS record_views` renames the column.

### Q2 - DISTINCT: which countries are in the data
```sql
SELECT DISTINCT country FROM trending_records ORDER BY country;
```
```
+---------+
| country |
+---------+
| GB      |
| IN      |
| US      |
+---------+
```
A second check, `SELECT DISTINCT category_id FROM videos ORDER BY category_id;`, returns 14 values: 1, 2, 10, 15, 17, 19, 20, 22, 23, 24, 25, 26, 27, 28. So only 14 of the 17 categories are used by any video.

### Q3 - Aggregates with aliases: size of each country's data
```sql
SELECT country,
       COUNT(*)                 AS records,
       COUNT(DISTINCT video_id) AS unique_videos,
       ROUND(AVG(views))        AS avg_views,
       MAX(views)               AS max_views
FROM trending_records
GROUP BY country
ORDER BY records DESC;
```
```
+---------+---------+---------------+-----------+-----------+
| country | records | unique_videos | avg_views | max_views |
+---------+---------+---------------+-----------+-----------+
| US      |   15952 |          5064 |   1014684 | 129229245 |
| GB      |   14954 |          4111 |   1585219 | 360760164 |
| IN      |   14954 |          5868 |    953066 | 123208090 |
+---------+---------+---------------+-----------+-----------+
```

### Q4 - WHERE vs HAVING: countries whose average likes per record exceed 40,000
```sql
SELECT country, ROUND(AVG(likes)) AS avg_likes
FROM trending_records
GROUP BY country
HAVING AVG(likes) > 40000;
```
```
+---------+-----------+
| country | avg_likes |
+---------+-----------+
| GB      |     65326 |
+---------+-----------+
```
`WHERE` filters individual rows **before** grouping; `HAVING` filters whole groups **after** the average is calculated. Only GB passes the 40,000 limit.

### Q5 - GROUP BY + HAVING: channels with at least 5 distinct trending videos
```sql
SELECT channel_title, COUNT(*) AS trending_videos
FROM videos
GROUP BY channel_title
HAVING COUNT(*) >= 5
ORDER BY trending_videos DESC, channel_title
LIMIT 10;
```
```
+-----------------------+-----------------+
| channel_title         | trending_videos |
+-----------------------+-----------------+
| UltimateUnboxing65    |             522 |
| QuietChallenge75      |             466 |
| OfficialReview41      |             457 |
| InsaneReaction46      |             321 |
| Brand NewChallenge45  |             302 |
| UltimateSpeech20      |             292 |
| CrazyTrailer91        |             283 |
| WildHighlights7       |             245 |
| UltimateVlog96        |             233 |
| SurprisingChallenge82 |             215 |
+-----------------------+-----------------+
```
Without `LIMIT 10`, 362 channels have 5 or more videos.

### Q6 - INNER JOIN (3 tables): top 10 most-viewed US records with title and category
```sql
SELECT t.trending_date, v.title, c.category_name, t.views
FROM trending_records AS t
INNER JOIN videos AS v     ON t.video_id = v.video_id
INNER JOIN categories AS c ON v.category_id = c.category_id
WHERE t.country = 'US'
ORDER BY t.views DESC
LIMIT 10;
```
```
+---------------+---------------------------------------+---------------+-----------+
| trending_date | title                                 | category_name | views     |
+---------------+---------------------------------------+---------------+-----------+
| 2018-01-11    | Lena Ortiz - Guitar (Official Video)! | Music         | 129229245 |
| 2018-01-06    | Rook & Vale - Football (Lyric Video)  | Music         | 119711498 |
| 2018-01-10    | Lena Ortiz - Guitar (Official Video)! | Music         | 109129467 |
| 2017-12-18    | Sunny Park - Cats (Official Video)    | Music         |  97553795 |
| 2018-01-05    | Rook & Vale - Football (Lyric Video)  | Music         |  97342335 |
| 2018-01-09    | Lena Ortiz - Guitar (Official Video)! | Music         |  90679797 |
| 2017-12-17    | Sunny Park - Cats (Official Video)    | Music         |  83611280 |
| 2017-12-11    | Sunny Park - Minecraft (Lyric Video)  | Music         |  82623566 |
| 2018-01-04    | Rook & Vale - Football (Lyric Video)  | Music         |  80368655 |
| 2018-01-08    | Lena Ortiz - Guitar (Official Video)! | Music         |  70261074 |
+---------------+---------------------------------------+---------------+-----------+
```
**Why INNER JOIN:** we only want records that have a matching video *and* a matching category. The foreign keys guarantee both exist, so no rows are lost, and an inner join expresses "only complete rows".

### Q7 - INNER JOIN + GROUP BY + HAVING: categories whose average views per record exceed 1,000,000
```sql
SELECT c.category_name, COUNT(*) AS records, ROUND(AVG(t.views)) AS avg_views
FROM trending_records AS t
INNER JOIN videos AS v     ON t.video_id = v.video_id
INNER JOIN categories AS c ON v.category_id = c.category_id
GROUP BY c.category_name
HAVING AVG(t.views) > 1000000
ORDER BY avg_views DESC;
```
```
+---------------+---------+-----------+
| category_name | records | avg_views |
+---------------+---------+-----------+
| Music         |   10274 |   3195081 |
+---------------+---------+-----------+
```
**Why INNER JOIN:** only categories that actually have records can have an average, so unmatched rows are not needed here.

### Q8 - LEFT JOIN: categories that have NO video in the data
```sql
SELECT c.category_id, c.category_name
FROM categories AS c
LEFT JOIN videos AS v ON c.category_id = v.category_id
WHERE v.video_id IS NULL
ORDER BY c.category_id;
```
```
+-------------+-----------------------+
| category_id | category_name         |
+-------------+-----------------------+
|          29 | Nonprofits & Activism |
|          30 | Movies                |
|          43 | Shows                 |
+-------------+-----------------------+
```
**Why LEFT JOIN:** we start from *all* categories and keep the ones with no match (the NULL side). An INNER JOIN would drop exactly the rows we are looking for.

### Q9 - RIGHT JOIN: number of videos per category, including categories with zero videos
```sql
SELECT c.category_name, COUNT(v.video_id) AS videos
FROM videos AS v
RIGHT JOIN categories AS c ON v.category_id = c.category_id
GROUP BY c.category_name
ORDER BY videos DESC, c.category_name;
```
```
+-----------------------+--------+
| category_name         | videos |
+-----------------------+--------+
| Entertainment         |   3383 |
| Music                 |   1882 |
| News & Politics       |   1377 |
| People & Blogs        |   1330 |
| Comedy                |   1128 |
| Film & Animation      |    827 |
| Sports                |    797 |
| Gaming                |    767 |
| Howto & Style         |    742 |
| Science & Technology  |    660 |
| Education             |    653 |
| Autos & Vehicles      |    415 |
| Pets & Animals        |    395 |
| Travel & Events       |    328 |
| Movies                |      0 |
| Nonprofits & Activism |      0 |
| Shows                 |      0 |
+-----------------------+--------+
```
**Why RIGHT JOIN:** `categories` is written on the right and is the table whose every row must survive. `COUNT(v.video_id)` ignores NULLs, so categories without videos show 0 (`COUNT(*)` would wrongly show 1). It is the mirror image of `categories LEFT JOIN videos`.

### Q10 - GROUP BY + HAVING: videos that trended in all three countries
```sql
SELECT v.title, c.category_name, MAX(t.views) AS peak_views
FROM trending_records AS t
INNER JOIN videos AS v     ON t.video_id = v.video_id
INNER JOIN categories AS c ON v.category_id = c.category_id
GROUP BY t.video_id, v.title, c.category_name
HAVING COUNT(DISTINCT t.country) = 3
ORDER BY peak_views DESC
LIMIT 10;
```
```
+--------------------------------------+------------------+------------+
| title                                | category_name    | peak_views |
+--------------------------------------+------------------+------------+
| KAIRO - CRICKET (OFFICIAL VIDEO)     | Music            |    1354615 |
| Wild Paris Prank                     | Comedy           |    1151191 |
| Perfect Robots Finale MUST           | Sports           |     569881 |
| Official Cricket Trailer EXCLUSIVE   | Sports           |     551025 |
| SHOCKING WINTER FINALE               | People & Blogs   |     528439 |
| Incredible Robots Mystery            | Entertainment    |     396258 |
| Incredible Election Secret           | Entertainment    |     358451 |
| Epic Election Speech                 | Pets & Animals   |     285404 |
| Official Cars Secret!                | Film & Animation |     251686 |
| Brand New Bangalore Challenge LEAKED | People & Blogs   |     227586 |
+--------------------------------------+------------------+------------+
```
20 videos trended in all three countries; the top 10 are shown. Every non-aggregated column in the `SELECT` is also listed in `GROUP BY`.

### Q11 - Subquery: how many days videos stay on the trending list
```sql
SELECT lifespan_days, COUNT(*) AS videos
FROM (SELECT video_id, country, COUNT(*) AS lifespan_days
      FROM trending_records
      GROUP BY video_id, country) AS life
GROUP BY lifespan_days
ORDER BY lifespan_days
LIMIT 12;
```
```
+---------------+--------+
| lifespan_days | videos |
+---------------+--------+
|             1 |   5588 |
|             2 |   3199 |
|             3 |   2013 |
|             4 |   1362 |
|             5 |    840 |
|             6 |    588 |
|             7 |    384 |
|             8 |    252 |
|             9 |    191 |
|            10 |    165 |
|            11 |    114 |
|            12 |     91 |
+---------------+--------+
```
The inner query counts the days each video spent trending in each country; the outer query counts how many video-country pairs have each length. Most videos trend for only 1 or 2 days.

### Q12 - IN / BETWEEN: Music or Gaming US records with 1M to 2M views
```sql
SELECT c.category_name, COUNT(*) AS records, ROUND(AVG(t.views)) AS avg_views
FROM trending_records AS t
INNER JOIN videos AS v     ON t.video_id = v.video_id
INNER JOIN categories AS c ON v.category_id = c.category_id
WHERE t.country = 'US'
  AND c.category_name IN ('Music', 'Gaming')
  AND t.views BETWEEN 1000000 AND 2000000
GROUP BY c.category_name;
```
```
+---------------+---------+-----------+
| category_name | records | avg_views |
+---------------+---------+-----------+
| Gaming        |      58 |   1346134 |
| Music         |     572 |   1430014 |
+---------------+---------+-----------+
```

### Q13 - Cross-check figures for the spreadsheet
```sql
SELECT 'US records' AS metric, COUNT(*) AS value
FROM trending_records
WHERE country = 'US'
UNION ALL
SELECT 'Overall average views', ROUND(AVG(views), 2)
FROM trending_records
UNION ALL
SELECT 'Music average views', ROUND(AVG(t.views), 2)
FROM trending_records AS t
INNER JOIN videos AS v     ON t.video_id = v.video_id
INNER JOIN categories AS c ON v.category_id = c.category_id
WHERE c.category_name = 'Music';
```
```
+-----------------------+------------+
| metric                | value      |
+-----------------------+------------+
| US records            |   15952.00 |
| Overall average views | 1180631.71 |
| Music average views   | 3195081.39 |
+-----------------------+------------+
```

### Q14 - Extra cross-check: US average views and total likes
```sql
SELECT country, ROUND(AVG(views), 2) AS avg_views, SUM(likes) AS total_likes
FROM trending_records
WHERE country = 'US'
GROUP BY country;
```
```
+---------+------------+-------------+
| country | avg_views  | total_likes |
+---------+------------+-------------+
| US      | 1014684.39 |   631223967 |
+---------+------------+-------------+
```

---

## Clause coverage
| Required | Where |
|---|---|
| `SELECT` / `WHERE` | Q1, Q4, Q6, Q12 |
| `ORDER BY` / `LIMIT` | Q1, Q5, Q6, Q10, Q11 |
| `DISTINCT` | Q2 (and `COUNT(DISTINCT ...)` in Q3, Q10) |
| Aliases | Every query (`AS records`, `AS t`, ...) |
| `GROUP BY` + `HAVING` | Q4, Q5, Q7, Q10 |
| `INNER JOIN` | Q6, Q7, Q10, Q12, Q13 |
| `LEFT JOIN` | Q8 |
| `RIGHT JOIN` | Q9 |
| `IN` / `BETWEEN` | Q12 |
| Subquery | Q11 |

---

## The Excel workbook
File: `trendpulse_briefing.xlsx`. Sheets: **Summary**, **Records** (45,860 rows), **Lookup** (17 rows), **Pivot**.

**Records columns:** A `record_id`, B `video_id`, C `title`, D `country`, E `trending_date`, F `category_id`, G `category_name` (filled by VLOOKUP), H `views`, I `likes`, J `dislikes`, K `comment_count`.

### (f) Named ranges
Created in Formulas -> Name Manager -> New. They make formulas readable (`ViewsCol` instead of `Records!$H$2:$H$45861`).

| Name | Refers to |
|---|---|
| `CategoryLookup` | `Lookup!$A$2:$B$18` |
| `RecordIdCol` | `Records!$A$2:$A$45861` |
| `CountryCol` | `Records!$D$2:$D$45861` |
| `CatNameCol` | `Records!$G$2:$G$45861` |
| `ViewsCol` | `Records!$H$2:$H$45861` |
| `LikesCol` | `Records!$I$2:$I$45861` |

### (b) Lookup (VLOOKUP / XLOOKUP)
`Records!G2` holds `=VLOOKUP(F2,CategoryLookup,2,FALSE)` and is filled down to `G45861`. It finds each `category_id` in the Lookup sheet and returns the category name. `FALSE` means exact match.

* Row 2 (`category_id` 28) shows *Science & Technology*.
* Checks: `=COUNTBLANK(G2:G45861)` = 0 (no failed lookups) and `=COUNTIF(G2:G45861,"Music")` = 10,274 (same as the SQL record count for Music in Q7).
* The Excel 365 equivalent is `=XLOOKUP(F2,Lookup!$A$2:$A$18,Lookup!$B$2:$B$18)`.

### (c) Formulas (Summary sheet)
| Cell | Label | Formula | Result |
|---|---|---|---|
| B3 | Total records | `=COUNTA(RecordIdCol)` | 45,860 |
| B4 | Total views | `=SUM(ViewsCol)` | 54,143,770,136 |
| B5 | Average views | `=AVERAGE(ViewsCol)` | 1,180,631.71 |
| B6 | Median views | `=MEDIAN(ViewsCol)` | 318,700.5 |
| B7 | Records with 1M+ views | `=COUNTIF(ViewsCol,">=1000000")` | 9,654 |
| B8 | Music average views | `=AVERAGEIF(CatNameCol,"Music",ViewsCol)` | 3,195,081.39 |

The median (318,700.5) is far below the average (1,180,631.71) because a few viral videos pull the average up.

Per-country table (rows 12-14, country code in column A; formulas written in row 12 and filled down):

| Column | Formula (row 12) |
|---|---|
| B Records | `=COUNTIF(CountryCol,A12)` |
| C Average views | `=AVERAGEIF(CountryCol,A12,ViewsCol)` |
| D Total likes | `=SUMIF(CountryCol,A12,LikesCol)` |

| Country | Records | Average views | Total likes |
|---|---|---|---|
| GB | 14,954 | 1,585,219.48 | 976,881,536 |
| IN | 14,954 | 953,066.25 | 496,270,621 |
| US | 15,952 | 1,014,684.39 | 631,223,967 |

The three record counts add up to 45,860, matching B3.

### (a) Pivot table
Sheet `Pivot`: a PivotTable built on `Records!$A$1:$K$45861` with **Rows** = `category_name`, **Columns** = `country`, **Values** = **Average of `views`** (changed from Sum; number format `#,##0`; grand totals on). It is the spreadsheet version of `GROUP BY category, country`.

* 14 category rows appear. Movies, Nonprofits & Activism and Shows are absent because they have no videos (see Q8, Q9).
* Music row: GB 3,733,341, IN 2,449,297, US 2,872,035, Grand Total 3,195,081.
* Grand Total row: GB 1,585,219, IN 953,066, US 1,014,684, overall 1,180,632.

### (d) Filters and sorting
* **Filter:** Data -> Filter on the `Records` header row. Filtering `country` = US shows **15,952 of 45,860** records. The filter was then cleared.
* **Sort:** Data -> Sort by `views`, Largest to Smallest, with "My data has headers" ticked so whole rows move together. The first row shows **360,760,164** views (a GB record).
* **Freeze:** View -> Freeze Panes -> Freeze Top Row keeps the headers visible while scrolling.

### (e) Conditional formatting
`Records!H2:H45861` -> Home -> Conditional Formatting -> Top/Bottom Rules -> **Top 10%**, with red fill and dark-red bold text. Because the data is sorted from largest to smallest, the red block runs from row 2 to row 4587, which is **4,586 cells** (10% of 45,860). The cutoff, checked with `=PERCENTILE(ViewsCol,0.9)`, is **2,026,787.3** views.

---

## Cross-check: SQL vs Excel
| Metric | Excel (Summary sheet) | MySQL | Difference |
|---|---|---|---|
| US records | 15,952 (B14) | 15,952 (Q13) | 0 |
| Overall average views | 1,180,631.71 (B5) | 1,180,631.71 (Q13) | 0 |
| Music average views (all countries) | 3,195,081.39 (B8) | 3,195,081.39 (Q13) | 0 |
| US average views | 1,014,684.39 (C14) | 1,014,684.39 (Q14) | 0 |
| US total likes | 631,223,967 (D14) | 631,223,967 (Q14) | 0 |

All values agree because both tools work from the same cleaned data (45,860 records). If the numbers ever differ, the usual causes are different cleaning rules (for example, duplicates not removed) or a join that dropped rows.

*Note on number format:* Excel on a computer set to Indian regional settings groups digits as 10,14,684.39. It is the same number as 1,014,684.39, and this README uses the standard comma style throughout.
