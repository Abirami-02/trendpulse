# trendpulse
# 📈 TrendPulse - Trending YouTube Video Statistics

![Python](https://img.shields.io/badge/Python-pandas%20%7C%20NumPy-3776AB?logo=python&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-SQL%20analysis-4479A1?logo=mysql&logoColor=white)
![Excel](https://img.shields.io/badge/Excel-pivot%20%26%20formulas-217346?logo=microsoftexcel&logoColor=white)
![Type](https://img.shields.io/badge/Project-Data%20Analysis-orange)

**What makes a YouTube video trend, and what does it look like when it does?**
TrendPulse is an end-to-end **data analyst project** that takes raw trending-video data from three countries (**US, GB, IN**) and turns it into clean tables, SQL answers, spreadsheet reports and charts.

🔗 **Live interactive charts:** [Views vs Likes](https://abirami-02.github.io/trendpulse/part3_visualization_eda/charts/06_plotly_views_vs_likes.html) · [Average views by category and country](https://abirami-02.github.io/trendpulse/part3_visualization_eda/charts/07_plotly_avg_views_by_category_country.html)

---

## 🎯 The question we explore
Which videos, categories and countries get the most attention, how long do videos stay on the trending list, and how do the numbers compare across tools (Python, SQL, Excel)?

## 🗂️ Project structure
| Part | Folder | What it covers |
|---|---|---|
| **1** | [`part1_python_foundations`](part1_python_foundations) | Python basics and first steps with the data |
| **2** | [`part2_numpy_pandas`](part2_numpy_pandas) | Data wrangling and cleaning with NumPy and pandas |
| **3** | [`part3_visualization_eda`](part3_visualization_eda) | Exploratory analysis, visualizations, retention and cohort analysis |
| **4** | [`part4_sql_spreadsheet`](part4_sql_spreadsheet) | MySQL database (3 tables, 14 queries) and an Excel workbook (pivot, lookups, formulas), cross-checked against each other |

Each folder has its own detailed README with the steps, code and results.

## 📊 The data at a glance
* **3 countries:** US, GB, IN
* **46,230 raw rows → 45,860 clean records** after removing blanks, removed videos and duplicates
* **14,684 unique videos** across **17 categories** in the lookup file

## 🔍 Highlights
* 🎵 **Music dominates:** it is the only category averaging over 1 million views per record (about 3.2 million).
* 🇬🇧 **GB leads on attention:** about 1.59 million average views per record, ahead of the US (1.01 million) and IN (0.95 million).
* ⚡ **Trending is short-lived:** most videos stay on the list for only 1-2 days.
* 🌍 **Rare crossovers:** just 20 videos trended in all three countries.
* ⚖️ **Average vs median:** the average views per record (about 1.18 million) is far above the median (about 319 thousand), because a few viral videos pull the average up.
* ✅ **Tools agree:** SQL and Excel give identical results on every value cross-checked.

## 🛠️ Tools used
Python (pandas, NumPy) · Data visualization · MySQL · Excel (PivotTables, VLOOKUP, named ranges, conditional formatting) · VS Code · Git and GitHub

## ▶️ How to explore
1. Start with the live charts above for a quick look.
2. Open any part's folder and read its README.
3. For the full pipeline, go in order: Part 1 → Part 2 → Part 3 → Part 4.

---
*Built as a learning project in data analysis.*
