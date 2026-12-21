SELECT DISTINCT
App as app_name,
Category as category,
SAFE_CAST(Rating as Float64) as rating,
SAFE_CAST(Reviews as int64) as reviews,
CASE 
WHEN Size like '%M' THEN SAFE_CAST(REPLACE(Size,'M', '')as Float64)
WHEN Size like '%k' THEN SAFE_CAST(REPLACE(Size,'k', '')as Float64)/1000
Else Null
END as size_mb,
SAFE_CAST(REGEXP_REPLACE(Installs, r'[^0-9]', '') AS INT64) AS installs,
Type as type,
SAFE_CAST(REPLACE(Price,'$', '') as Float64) as price,
Content_Rating as content_rating,
Genres as genres,
SAFE.PARSE_DATE('%B %d, %Y', Last_Updated) AS last_updated,
NULLIF(Current_Ver,'Varies with device')as current_ver,
NULLIF(Android_Ver, 'Varies with device') as android_ver

FROM {{source('bronze','extracted_googleplaystore')}}
WHERE NOT (
    App = 'Life Made WI-Fi Touchscreen Photo Frame'
    AND SAFE_CAST(Category AS FLOAT64) IS NOT NULL
)