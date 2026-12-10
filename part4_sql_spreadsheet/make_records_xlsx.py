import pandas as pd

v   = pd.read_csv("data/videos.csv")
t   = pd.read_csv("data/trending_records.csv", parse_dates=["trending_date"])
cat = pd.read_csv("data/categories.csv")

rec = t.merge(v[["video_id", "title", "category_id"]], on="video_id", how="inner")
rec = rec[["record_id", "video_id", "title", "country", "trending_date",
           "category_id", "views", "likes", "dislikes", "comment_count"]]
rec.insert(6, "category_name", "")          # column G, to be filled by VLOOKUP in Excel
rec = rec.sort_values("record_id")

with pd.ExcelWriter("trendpulse_data.xlsx", engine="openpyxl",
                    datetime_format="yyyy-mm-dd", date_format="yyyy-mm-dd") as xw:
    rec.to_excel(xw, sheet_name="Records", index=False)
    cat.to_excel(xw, sheet_name="Lookup", index=False)
print(rec.shape, cat.shape)
print(list(rec.columns))