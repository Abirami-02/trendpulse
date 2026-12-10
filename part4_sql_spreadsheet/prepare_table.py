import pandas as pd
from pathlib import Path

SRC=Path("source_data")
OUT=Path("data")
OUT.mkdir(exist_ok=True)

# 1. LOAD the three country files and tag each row with its country
frames=[]
for code in ["US","GB","IN"]:
    df=pd.read_csv(SRC /f"{code}videos.csv")
    df['country']=code
    frames.append(df)
raw=pd.concat(frames,ignore_index=True)
print("Raw rows:",len(raw))

# 2. CLEAN (same rules as Parts 1-3)

clean=raw.dropna(subset=['likes','comment_count'])
print("After dropping blank likes/comment_count:", len(clean))

clean=clean[clean["video_error_or_removed"]==False]
print("After dropping removed/error videos:", len(clean))

clean=clean.drop_duplicates(subset=['country','video_id','trending_date'])
print("After dropping duplicates:", len(clean))

# 3. FIX TYPES: '17.14.11' is yy.dd.mm -> real date

clean=clean.copy()
clean['trending_date']=pd.to_datetime(clean['trending_date'],format="%y.%d.%m").dt.date
clean['publish_time']=pd.to_datetime(clean['publish_time']).dt.strftime("%y-%m-%d %H:%M:%S")
clean['likes']=clean['likes'].astype(int)
clean['comment_count']=clean['comment_count'].astype(int)

# 4. TABLE 1: categories (lookup file unchanged)
categories=pd.read_csv(SRC /"categories.csv")

# 5. TABLE 2: videos (one row per unique video_id, first occurrence)
videos=(clean.sort_values(['trending_date']).drop_duplicates(subset="video_id",keep="first")
        [['video_id','title','channel_title','category_id','publish_time']]
        .reset_index(drop=True))

# 6. TABLE 3: trending_records (one row per video per day per country)
records=clean[['video_id',"country","trending_date","views","likes","dislikes","comment_count"]].reset_index(drop=True)
records.insert(0,"record_id",range(1, len(records)+1))

# 7. SAVE
categories.to_csv(OUT / "categories.csv", index=False, lineterminator="\n")
videos.to_csv(OUT / "videos.csv", index=False, lineterminator="\n")
records.to_csv(OUT / "trending_records.csv", index=False, lineterminator="\n")

print("\nRow counts:")
print("categories      ", len(categories))
print("videos          ", len(videos))
print("trending_records", len(records))
print("\nRecords per country:")
print(records["country"].value_counts())
