WITH ranked_apps as (
    select *,
    ROW_NUMBER() OVER(partition by app_name order by last_updated DESC, category) as rank_num
    from {{ ref('stg_googleplaystore') }}
)
SELECT
a.app_name,
a.category,
a.rating,
a.installs,
COUNT(r.app) as total_reviews,
COUNTIF(r.sentiment = 'Positive') AS positive_reviews,
COUNTIF(r.sentiment = 'Negative') AS negative_reviews,
COUNTIF(r.sentiment = 'Neutral') AS neutral_reviews,
AVG(r.Sentiment_Polarity)as avg_sentiment_polarity,
AVG(r.Sentiment_Subjectivity)as avg_sentiment_subjectivity
FROM ranked_apps as a
LEFT JOIN {{ ref('stg_googleplaystore_user_reviews') }} as r
on a.app_name=r.app
WHERE rank_num=1
GROUP BY a.app_name,
a.category,
a.rating,
a.installs
