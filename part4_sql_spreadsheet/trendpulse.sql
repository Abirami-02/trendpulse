DROP DATABASE IF EXISTS trendpulse;
CREATE DATABASE trendpulse
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE trendpulse;

-- Table 1: lookup of category ids -> names
CREATE TABLE categories (
    category_id   INT          NOT NULL,
    category_name VARCHAR(50)  NOT NULL,
    PRIMARY KEY (category_id),
    UNIQUE KEY uq_category_name (category_name)
) ENGINE=InnoDB;

LOAD DATA LOCAL INFILE "C:/Users/yourname/part4_sql_spreedsheet/data/categories.csv"
INTO TABLE categories
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(category_id, category_name);

-- Table 2: one row per unique video ->
CREATE TABLE videos (
    video_id      VARCHAR(20)  CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    title         VARCHAR(300) NOT NULL,
    channel_title VARCHAR(150) NOT NULL,
    category_id   INT          NOT NULL,
    publish_time  DATETIME     NOT NULL,
    PRIMARY KEY (video_id),
    KEY idx_videos_category (category_id),
    KEY idx_videos_channel  (channel_title),
    CONSTRAINT fk_videos_category
        FOREIGN KEY (category_id) REFERENCES categories (category_id)
) ENGINE=InnoDB;

LOAD DATA LOCAL INFILE "C:/Users/yourname/part4_sql_spreedsheet/data/videos.csv"
INTO TABLE videos
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(video_id, title, channel_title, category_id, publish_time);

-- Table 3: one row per video per day per country
CREATE TABLE trending_records (
    record_id     INT          NOT NULL AUTO_INCREMENT,
    video_id      VARCHAR(20)  CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    country       CHAR(2)      NOT NULL,
    trending_date DATE         NOT NULL,
    views         BIGINT       NOT NULL,
    likes         BIGINT       NOT NULL,
    dislikes      BIGINT       NOT NULL,
    comment_count BIGINT       NOT NULL,
    PRIMARY KEY (record_id),
    UNIQUE KEY uq_video_country_date (video_id, country, trending_date),
    KEY idx_records_country (country),
    CONSTRAINT fk_records_video
        FOREIGN KEY (video_id) REFERENCES videos (video_id)
) ENGINE=InnoDB;

LOAD DATA LOCAL INFILE "C:/Users/yourname/part4_sql_spreedsheet/data/trending_records.csv"
INTO TABLE trending_records
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(record_id, video_id, country, trending_date, views, likes, dislikes, comment_count);



-- Check category id with non exist value 999 -->
INSERT INTO videos VALUES ('abc','t','c',999,'2017-01-01 00:00:00');

-- Connecting the local file to SQL workbench comments  ->
SET GLOBAL local_infile = 1;
SHOW VARIABLES LIKE 'local_infile';

-- ===== Record the row counts =====
SELECT 'categories' AS table_name, COUNT(*) AS row_count FROM categories
UNION ALL SELECT 'videos', COUNT(*) FROM videos
UNION ALL SELECT 'trending_records', COUNT(*) FROM trending_records;

-- Q1 -->
SELECT video_id, trending_date, views AS record_views
FROM trending_records
WHERE country = 'US'
ORDER BY views DESC
LIMIT 10;

-- Q2 -->
SELECT DISTINCT country FROM trending_records ORDER BY country;

-- Q3 ->
SELECT country,
       COUNT(*)                 AS records,
       COUNT(DISTINCT video_id) AS unique_videos,
       ROUND(AVG(views))        AS avg_views,
       MAX(views)               AS max_views
FROM trending_records
GROUP BY country
ORDER BY records DESC;

-- Q4 -->
SELECT country, ROUND(AVG(likes)) AS avg_likes
FROM trending_records
GROUP BY country
HAVING AVG(likes) > 40000;

-- Q5 -->
SELECT channel_title,COUNT(*) AS trending_videos FROM videos GROUP BY channel_title HAVING count(*)>=5
ORDER BY trending_videos DESC LIMIT 10 ;

-- Q6 -->
SELECT t.trending_date, v.title, c.category_name, t.views
FROM trending_records AS t
INNER JOIN videos AS v     ON t.video_id = v.video_id
INNER JOIN categories AS c ON v.category_id = c.category_id
WHERE t.country = 'US'
ORDER BY t.views DESC
LIMIT 10;
 
 

-- Q6 which categories average more than 1M views per record? ->
SELECT c.category_name, COUNT(*) AS records, ROUND(AVG(t.views)) AS avg_views
FROM trending_records AS t
INNER JOIN videos AS v     ON t.video_id = v.video_id
INNER JOIN categories AS c ON v.category_id = c.category_id
GROUP BY c.category_name
HAVING AVG(t.views) > 1000000
ORDER BY avg_views DESC;

-- Q8 -->
SELECT c.category_id, c.category_name
FROM categories AS c
LEFT JOIN videos AS v ON c.category_id = v.category_id WHERE v.video_id IS NULL 
 ORDER BY c.category_id;

--  Q9 videos per category, including zeros ->
SELECT c.category_name, COUNT(v.video_id) AS videos
FROM videos AS v
RIGHT JOIN categories AS c ON v.category_id = c.category_id
GROUP BY c.category_name
ORDER BY videos DESC, c.category_name;

-- Q10 -->
SELECT v.title, c.category_name, MAX(t.views) AS peak_views
FROM trending_records AS t
INNER JOIN videos AS v     ON t.video_id = v.video_id
INNER JOIN categories AS c ON v.category_id = c.category_id
GROUP BY t.video_id, v.title, c.category_name
HAVING COUNT(DISTINCT t.country) = 3
ORDER BY peak_views DESC
LIMIT 10;

-- Q11 Subquery: how many days does a video stay on a country's trending list?
SELECT lifespan_days, COUNT(*) AS videos
FROM (SELECT video_id, country, COUNT(*) AS lifespan_days
      FROM trending_records
      GROUP BY video_id, country) AS life
GROUP BY lifespan_days
ORDER BY lifespan_days LIMIT 12;

--  Q12 IN / BETWEEN -->
SELECT c.category_name, COUNT(*) AS records, ROUND(AVG(t.views)) AS avg_views
FROM trending_records AS t
INNER JOIN videos AS v     ON t.video_id = v.video_id
INNER JOIN categories AS c ON v.category_id = c.category_id
WHERE t.country = 'US'
  AND c.category_name IN ('Music', 'Gaming')
  AND t.views BETWEEN 1000000 AND 2000000
GROUP BY c.category_name;

-- Q13 Cross checking both SQL and workbook ans  -->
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

-- Q14 -->
SELECT country, ROUND(AVG(views), 2) AS avg_views, SUM(likes) AS total_likes
FROM trending_records
WHERE country = 'US'
GROUP BY country;