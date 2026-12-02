# Part 3 — Visualization, EDA & Business Thinking

An exploratory analysis of the **Trending YouTube Video Statistics** data for the **US, Great Britain (GB) and India (IN)** (14 November 2017 – 1 February 2018). The notebook profiles and cleans the data, builds Matplotlib and Plotly charts, studies distributions, outliers and correlations, runs a funnel, retention and cohort analysis, and ends with a content-strategy briefing.

## Headline results

- **Entertainment and Music dominate:** 26.7% and 22.4% of the 45,908 cleaned records (about 49% together).
- **Views are heavily right-skewed:** mean 1,180,232 vs median 318,570; about 11% of records are IQR outliers, and they are kept because they are the viral videos.
- **Engagement tracks audience size:** views correlate 0.92 with likes and 0.92 with comments.
- **Funnel:** of 14,688 unique videos, 10.0% have peak views above the 90th percentile, and 98.0% of those also reach 1,000+ comments.
- **Retention:** 62.9% of videos are still trending on day 2 and 9.7% on day 7; Music keeps 28.8% to day 7, News & Politics only 1.0%; GB retains most, India least.

## Contents

1. [Project structure](#project-structure)
2. [Install and run](#install-and-run)
3. [Key terms](#key-terms)
4. [Task 1 – Profile and clean the data](#task-1--profile-and-clean-the-data)
5. [Task 2 – Chart basics (Matplotlib)](#task-2--chart-basics-matplotlib)
6. [Task 3 – Interactive charts (Plotly)](#task-3--interactive-charts-plotly)
7. [Task 4 – Interpretation](#task-4--interpretation)
8. [Task 5 – Distributions and outliers](#task-5--distributions-and-outliers)
9. [Task 6 – Correlation](#task-6--correlation)
10. [Task 7 – Funnel analysis](#task-7--funnel-analysis)
11. [Task 8 – Retention-style analysis](#task-8--retention-style-analysis-trending-lifespan)
12. [Task 9 – Cohort view](#task-9--cohort-view)
13. [Task 10 – Content strategy briefing](#task-10--content-strategy-briefing)
14. [Limitations](#limitations)

## Project structure

```text
part3_visualization_eda/
├── README.md                        <- this file: setup, results and every written interpretation
├── requirements.txt                 <- Python libraries needed
├── part3_visualization_eda.ipynb    <- the analysis notebook (run top to bottom)
├── data/
│   ├── USvideos.csv
│   ├── GBvideos.csv
│   ├── INvideos.csv
│   └── categories.csv
└── charts/                          <- every chart, saved by the notebook (.png, plus .html for Plotly)
```

## Install and run

You need Python 3.9 or newer.

```bash
# 1. Go to this folder
cd part3_visualization_eda

# 2. (Recommended) create and activate a virtual environment
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate

# 3. Install the libraries
pip install -r requirements.txt

# 4. Open the notebook
jupyter notebook part3_visualization_eda.ipynb
```

In Jupyter choose **Kernel → Restart & Run All**. It takes about a minute and recreates every chart in `charts/`.

- The four data files must be in `data/` (they are committed to this repository).
- The two Plotly charts are saved as interactive `.html` files (open them in a browser). Saving them as `.png` needs the optional `kaleido` package and Chrome; if the export is skipped the notebook says so and the HTML files are still saved.

## Key terms

- **Record**: one row of the data = one video on one trending day.
- **Video-country pair**: one video in one country; the unit for retention and cohorts (15,047 pairs).
- **`trending_days`**: number of distinct dates a video appeared on a country's trending list.
- **`days_to_trend`**: days between publishing a video and its first appearance on the trending list.

## Task 1 – Profile and clean the data

**Shape.** The three country files combine into **46,230 rows × 17 columns**. After cleaning the data has **45,908 rows × 18 columns** (the 17 original columns plus `category_name`).

**Cleaning log**

| Step | Rows after step | Rows removed |
|---|---:|---:|
| Raw combined data (US + GB + IN) | 46,230 | – |
| Drop duplicate rows (same `video_id`, `trending_date` and `country`) | 46,000 | 230 |
| Drop records flagged `video_error_or_removed` (videos taken down) | 45,908 | 92 |

Other cleaning steps (no rows removed):

- `trending_date` converted from text such as `17.14.11` to a real date (format `yy.dd.mm`).
- `publish_time` converted to a timezone-aware datetime (UTC).
- `likes` and `comment_count` were floats only because they contain missing values; they were converted to nullable integers (`Int64`).
- `category_name` added by merging `categories.csv` on `category_id`. Every record found a match.

**Missing values (cleaned data).** Only three columns have missing values:

| Column | Missing count | Missing % |
|---|---:|---:|
| `description` | 1,612 | 3.51% |
| `comment_count` | 36 | 0.08% |
| `likes` | 12 | 0.03% |

*How they are handled:* the missing values are left as they are. Pandas skips them when computing means, medians, quantiles and correlations, and `description` is not used in this analysis. (The notebook also prints the missing-value table for the raw data, before cleaning.)

**Data types (cleaned data).** Text: `video_id`, `title`, `channel_title`, `tags`, `thumbnail_link`, `description`, `country`, `category_name`. Integers: `category_id`, `views`, `dislikes`. Nullable integers: `likes`, `comment_count`. Dates: `trending_date` (date), `publish_time` (datetime, UTC). Booleans: `comments_disabled`, `ratings_disabled`, `video_error_or_removed`.

## Task 2 – Chart basics (Matplotlib)

### 2.1 Bar chart – records per category

![Records per category](charts/01_records_per_category.png)

**What it shows.** Entertainment (12,244 records) and Music (10,286) dominate the trending list: together they make up about 49% of all 45,908 records. The next tier is much smaller (People & Blogs 3,797, Comedy 3,251, News & Politics 2,420) and Travel & Events is the smallest with 708. Each record is one video on one trending day, so a bar reflects both how many videos of that category trend and how long they stay.

**Why a bar chart.** Category is a nominal (unordered) variable and we compare one count per category, so separate bars sorted from tallest to shortest are the clearest encoding.

### 2.2 Histogram – views (log10 scale)

![Histogram of views](charts/02_views_histogram_log.png)

**What it shows.** After a log10 transform the views are spread roughly symmetrically around 10^5.5, i.e. about 320,000 views (the median is 318,570), so a typical trending record has a few hundred thousand views. The log scale is needed because views span several orders of magnitude: on a plain linear axis about 97.7% of records (44,875 of 45,908) fall into the first of 50 equal-width bins and the shape is invisible. The far right of the axis holds the few viral videos, the largest with roughly 360 million views.

**Why a histogram.** Views is a continuous numeric variable and a histogram shows how its values are spread; the log10 transform makes a variable that spans many powers of ten readable.

### 2.3 Scatter plot – views vs likes

![Views vs likes](charts/03_views_vs_likes_scatter.png)

**What it shows.** Likes grow with views: on log–log axes the points form a broad upward band, consistent with the strong correlation of r = 0.92 found in Task 6. The band has real width, so two videos with similar views can still receive noticeably different numbers of likes. Records with zero likes cannot be drawn on a log axis and are left out of this chart (the notebook prints how many).

**Why a scatter plot.** Both variables are continuous and we want to see how one changes with the other; log axes and semi-transparent points stop the dense cluster of lower-view videos from hiding the pattern.

### 2.4 Line chart – trending records per day

![Trending records per day](charts/04_daily_trending_records.png)

**What it shows.** The list holds about 600 records per day (200 videos in each of the three countries) from 14 November 2017 until 27 January 2018, then drops to about 200 per day from 28 January (200, 200, 200, 199 and 200 on the last five days). This is a change in data coverage rather than a real fall in trending activity, and the per-country lines show which countries stop reporting. Late-January records therefore need careful handling in the retention and cohort analyses (Tasks 8 and 9).

**Why a line chart.** The x-axis is time and we follow one count through it, so a line makes both the stable level and the sudden break easy to see.

### 2.5 Box plot – views by category

![Views by category](charts/05_views_by_category_boxplot.png)

**What it shows.** Music has by far the highest typical view count (median 916,774), about 2.6 times Entertainment (354,637), the next highest; Travel & Events has the lowest median (104,042). Every category has a long run of high outliers above its whiskers, so each category contains a few videos that are far more popular than its typical video. The log axis is what makes the boxes comparable: on a linear axis the extreme Music and Entertainment videos would squash every box flat.

**Why a box plot.** A box plot summarises the median, spread and outliers of a numeric variable, so it lets us compare the distributions of 14 categories side by side.

## Task 3 – Interactive charts (Plotly)

The interactive versions are in `charts/06_plotly_views_vs_likes.html` and `charts/07_plotly_avg_views_by_category_country.html` (open them in a browser). The images below are static previews.

### 3.1 Scatter plot – views vs likes by category (video title on hover)

![Plotly scatter](charts/06_plotly_views_vs_likes.png)

**What it shows.** Hover over any point to see the video title, country, views and likes, and click a category in the legend to hide or isolate it. Views and likes rise together (the same positive relationship as in the Matplotlib scatter plot), the cloud is densest at lower views and likes, and a few high-view videos stand out well above the rest. The relationship is not perfectly tight: videos with similar views can have quite different like counts.

**Why this chart.** A scatter plot suits two continuous variables, colour separates the categories, and the interactivity (hover title, legend filtering) lets us identify individual videos instead of seeing anonymous dots.

### 3.2 Grouped bar chart – average views per category across countries

![Plotly grouped bar](charts/07_plotly_avg_views_by_category_country.png)

**What it shows.** Music has by far the highest average views in every country: GB 3.73 million, US 2.87 million and IN 2.45 million. Every other category averages under 1 million views in every country. The country ranking changes by category: India has the highest average for Comedy, Education and Entertainment, for example, while GB leads only in Music and Film & Animation. Averages are pulled upwards by viral videos (the mean is far above the median, see Task 5), so they exaggerate the typical video.

**Why a grouped bar chart.** We compare one numeric summary (average views) across two categorical variables (category and country); bars placed side by side let us compare the countries within each category.

## Task 4 – Interpretation

Every chart in this notebook is followed by a short interpretation (**What it shows**, 2–4 sentences) and a sentence on **why that chart type fits** the variables. The interpretations are listed here for navigation:

| Chart | Task / section |
|---|---|
| 1. Records per category (bar) | 2.1 |
| 2. Views histogram, log scale | 2.2 |
| 3. Views vs likes (scatter) | 2.3 |
| 4. Trending records per day (line) | 2.4 |
| 5. Views by category (box plot) | 2.5 |
| 6. Views vs likes, interactive | 3.1 |
| 7. Average views by category and country, interactive | 3.2 |
| 8. Box plots of views and likes | 5.3 |
| 9. Correlation heatmap | 6.3 |
| 10. Video funnel | 7 |
| 11–12. Retention curves | 8.2 |
| 13. Weekly cohorts | 9 |

## Task 5 – Distributions and outliers

**Mean, median and mode** (all 45,908 records; a video that trends for several days appears several times):

| Statistic | Views | Likes |
|---|---:|---:|
| Mean | 1,180,231.96 | 45,873.44 |
| Median | 318,570 | 10,213 |
| Mode | no single mode: 23 tied values (smallest 16,000) | 0 |

**Views are right-skewed.** The mean (1,180,232) is about 3.7 times the median (318,570), which means a small number of very popular videos pull the mean upwards. The mode is not informative for views because 23 different values tie, each occurring only a few times, but 21 of those 23 lie below the median, so the ordering **mode < median < mean** holds for almost all of them.

**Likes are right-skewed.** The ordering is clear: **mode (0) < median (10,213) < mean (45,873)**. The mean is about 4.5 times the median, again because a few videos with a very large number of likes stretch the right tail. Both distributions therefore have a long right tail and no left tail.


**IQR outliers** (outliers lie outside [Q1 − 1.5×IQR, Q3 + 1.5×IQR]):

| | Views | Likes |
|---|---:|---:|
| Q1 | 129,578.50 | 3,656.00 |
| Q3 | 823,935.75 | 28,989.25 |
| IQR | 694,357.25 | 25,333.25 |
| Lower fence | −911,957.38 | −34,343.88 |
| Upper fence | 1,865,471.63 | 66,989.13 |
| **Outliers** | **5,073 (11.05%)** | **5,255 (11.45%)** |

The lower fences are negative, so every outlier lies above the upper fence.

**Decision: keep the outliers.** (1) More than one record in nine is flagged, far too many to be data errors: they are the natural heavy right tail of a skewed variable. (2) They are the genuinely viral videos, which is exactly what a trending-content analysis is about. (3) Removing them would make every category look more alike and would hide the very differences (for example Music's very high views) that the business questions are about. Instead of deleting them, the analysis uses medians and log scales, which stay readable with a heavy tail.


![Box plots of views and likes](charts/08_views_likes_boxplots.png)

**What it shows.** On the log axis the middle 50% of records (the box) is compact: 129,579 to 823,936 views and 3,656 to 28,989 likes. A long run of points above the upper whisker shows the right-hand outliers counted by the IQR rule above. Records with zero likes cannot be placed on a log axis and are left out of the likes box only.

**Why a box plot.** It displays the quartiles and the outliers explicitly, which are exactly the quantities used by the IQR rule.

## Task 6 – Correlation

Two time-based columns were created for each video in each country:

- **`days_to_trend`**: days between the publish date and the **first** day the video appeared on the trending list (negative values caused by time zones are set to 0). It answers *"how quickly do videos reach trending?"*
- **`trending_days`**: number of distinct dates the video appeared on the trending list. It answers *"how long do videos stay?"* and is used for retention and cohorts.


![Correlation heatmap](charts/09_correlation_heatmap.png)

**What it shows.** Views, likes, dislikes and comment count form one block of very strong positive correlations (every pair is at least 0.81), while `trending_days` is only weakly to moderately related to each of them (about 0.24 to 0.30). In other words, big audiences produce more of every kind of reaction, but staying on the list longer is much less tied to size.

**Why a heatmap.** A correlation matrix is a grid of numbers; colouring the grid lets us spot the strong block and the weak entries at a glance.

**The two strongest correlations** (largest absolute off-diagonal coefficients):

1. **Views and likes, r = 0.9209.** A very strong positive relationship: videos that are watched more also collect more likes, so the like-to-view ratio stays fairly stable across videos.
2. **Views and comment count, r = 0.9156.** Also very strong: videos with bigger audiences attract proportionally more comments.

The next pairs (dislikes with comment count, and views with dislikes, both about 0.889) are close behind, confirming that all engagement counts largely track audience size.

**Correlation is not causation.** Likes and views move together, but this does not prove that likes cause views: both are driven by a common factor (how many people the video reaches, helped by recommendations), and the effect could also run the other way, because a video that many people have already watched has more viewers who can like it.


## Task 7 – Funnel analysis

The funnel uses **unique videos** (`video_id`, 14,688 in total). Each video is represented by its peak views and peak comment count across all days and countries. (The 15,047 video-country pairs used in Tasks 8 and 9 are more numerous because 359 videos trended in more than one country.)

| Stage | Videos | Overall conversion | Stage-to-stage conversion |
|---|---:|---:|---:|
| 1. All videos that ever trended | 14,688 | 100.0% | – |
| 2. Peak views above the median (265,290) | 7,344 | 50.0% | 50.0% |
| 3. Peak views above the 90th percentile (1,646,844.8) | 1,469 | 10.0% | 20.0% |
| 4. Stage 3 videos with 1,000+ comments | 1,440 | 9.8% | 98.0% |


![Video funnel](charts/10_video_funnel.png)

**What it shows.** The funnel narrows sharply at stage 3: only 20% of the above-median videos also clear the 90th percentile of peak views, so the **largest drop-off (by conversion rate) is between stage 2 and stage 3**, where 5,875 videos fall out. In raw numbers stage 1 to stage 2 loses more videos (7,344), but that step is exactly 50% by definition. Almost nothing is lost at stage 4: 98.0% of the top-10% videos also reached 1,000 comments.

**Why a funnel of horizontal bars.** The stages are ordered and each is a subset of the previous one, so bars of decreasing length show how the group shrinks from stage to stage.

**What the drop-off suggests.** Stages 2 and 3 are percentile cut-offs, so the 50% and 20% pass-through rates are partly built in; what the shape really shows is how skewed popularity is: going from "popular" to "very popular" is far harder than going from "average" to "popular", and views at the top end are concentrated in a small elite. Once a video is in the top 10% for views, 1,000 comments follow almost automatically (98.0%), so the comment threshold hardly filters anything and audience size and discussion clearly go together (Task 6). Because the data only contains videos that trended, it cannot tell us what makes a video reach the top.


## Task 8 – Retention-style analysis (trending lifespan)

**Method.** Each *video-country pair* (15,047 in total) is one video in one country. Its first trending date is **day 1**. A video counts as *still on the list on day k* if it appeared on at least *k* distinct dates. Retention on day *k* is the percentage of videos that reached day *k*. (Day 1 is always 100%.)


**Retention, percentage of videos still on the trending list**

| Group | Videos | Day 2 | Day 3 | Day 5 | Day 7 |
|---|---:|---:|---:|---:|---:|
| **All videos** | 15,047 | 62.88% | 41.64% | 19.17% | 9.68% |
| GB | 4,112 | 69.02% | 49.20% | 25.78% | 14.20% |
| US | 5,064 | 64.89% | 43.50% | 20.10% | 10.76% |
| IN | 5,871 | 56.84% | 34.73% | 13.73% | 5.59% |
| Music | 1,932 | 79.97% | 64.91% | 42.86% | 28.83% |
| Entertainment | 3,465 | 70.01% | 50.65% | 26.32% | 13.16% |
| Comedy | 1,166 | 64.84% | 41.94% | 16.81% | 6.78% |
| People & Blogs | 1,364 | 62.54% | 41.35% | 15.69% | 6.67% |
| News & Politics | 1,405 | 40.43% | 16.09% | 3.70% | 1.00% |

(Categories shown are the five with the most videos.)


![Retention by country](charts/11_retention_by_country.png)

**What it shows.** GB videos stay on the list longest (69.02% reach day 2 and 14.20% reach day 7), the US is in the middle (64.89% and 10.76%) and India has the fastest turnover (56.84% and 5.59%). Overall, 37.1% of videos appear for a single day only and fewer than one in ten (9.68%) are still there on day 7.

**Why a retention curve.** Retention is a share that falls over an ordered time scale, so one line per country makes the speed of decay easy to compare.

![Retention by category](charts/12_retention_by_category.png)

**What it shows.** Music is by far the stickiest category: 79.97% of Music videos reach day 2 and 28.83% are still trending on day 7, about three times the overall day-7 rate. News & Politics is at the other end: 59.6% disappear after a single day and only 1.00% reach day 7. Entertainment sits above the average, while Comedy and People & Blogs stay close to the overall pattern.

**Why a retention curve.** The same chart type as above, with one line per category, shows which categories decay slowly and which drop immediately.

**Which videos stay and which vanish.** Videos that stay are mostly music and entertainment content, which stays relevant for days and can be re-watched; videos that disappear after one day are mostly time-sensitive content, above all News & Politics (59.6% gone after day one), and also Travel & Events (about 50% gone after day one). These are associations, not proof of cause.

**Caveats.** (1) *Lifespan counts distinct dates*, not necessarily consecutive days; the notebook prints how many videos have gaps. (2) Videos that first trended near the end of the window had less time to reach day 5 or 7, so the headline retention is a conservative estimate; the notebook (section 8.3) also shows retention for videos that could be observed for a full 7 days.


## Task 9 – Cohort view

**Cohort** = all videos whose first trending date falls in the same week (weeks start on Monday). **Metric** = average `trending_days`. **Unit** = video-country pair.

| Week starting | Videos | Average trending days |
|---|---:|---:|
| 2017-11-13 | 1,607 | 3.20 |
| 2017-11-20 | 1,326 | 3.20 |
| 2017-11-27 | 1,318 | 3.11 |
| 2017-12-04 | 1,323 | 3.24 |
| 2017-12-11 | 1,327 | 3.08 |
| 2017-12-18 | 1,375 | 3.15 |
| 2017-12-25 | 1,297 | 3.15 |
| 2018-01-01 | 1,349 | 3.12 |
| 2018-01-08 | 1,356 | 3.14 |
| 2018-01-15 | 1,320 | 3.02 |
| **2018-01-22** | **1,196** | **2.32** |
| **2018-01-29** | **253** | **1.69** |


![Weekly cohorts](charts/13_cohort_weekly.png)

**What it shows.** The first ten weekly cohorts are very similar, averaging between 3.02 and 3.24 trending days. The last two cohorts look different (2.32 and 1.69 days), but this is mostly an observation-window effect: a video that first trended in the last weeks could only be observed for a few days before the data ends, and the daily record count drops sharply after 27 January (Task 2.4). The last cohort is also tiny (253 videos against roughly 1,300 in a typical week), so its average is noisy as well as biased; the 22 January cohort (1,196 videos) is large enough that its lower average cannot be blamed on small size, only on the shortened window. The first cohort is a little larger (1,607) most likely because videos that were already trending when the data starts on 14 November are all counted as "new".

**Why this chart.** A line shows how the average changes from cohort to cohort and the bars underneath show how much data stands behind each point, which is what we need to judge whether a difference is real.

## Task 10 – Content strategy briefing

Entertainment (12,244 records, 26.7%) and Music (10,286 records, 22.4%) dominate the trending list, together making up about 49% of all 45,908 records. Videos reach the list quickly: the median video first trended One day(s) after it was published. What separates videos that stay from those that vanish is largely the category: 28.8% of Music videos were still trending on day 7, against 13.2% of Entertainment videos and just 1.0% of News & Politics videos, of which 59.6% disappeared after a single day. Countries differ in turnover: GB keeps videos longest (69.0% on day 2, 14.2% on day 7), the US is in the middle (64.9% and 10.8%) and India churns fastest (56.8% and 5.6%). Views, likes and comments rise together (r = 0.92 for views with likes and for views with comments), and 98% of the top-10% videos by peak views also passed 1,000 comments, so trending hits are big conversations as well as big audiences. A team that wants long trending runs should therefore prioritise music and entertainment formats, and plan for news-style content to be a one-day spike. One honest limitation is that the data only contains videos that did trend, over a fixed window (14 November 2017 to 1 February 2018, with daily records falling from about 600 to 200 after 27 January), so it cannot explain why other videos never trended and the lifespans of late-entering videos are cut short.


## Limitations

- **Only videos that trended.** The data cannot say why other videos never made the list, so nothing here proves what *causes* trending.
- **Fixed time window.** 14 November 2017 to 1 February 2018. Records drop from about 600 to 200 per day after 27 January, and videos that first trended late have less time to accumulate trending days.
- **Left edge.** Videos already trending on 14 November are counted as if they started that day.
- **Records vs videos.** Tasks 2 and 5 count records (a video appears once per trending day); Tasks 7–9 count videos.
- **Distinct dates, not consecutive days.** `trending_days` counts distinct trending dates.
