SELECT DISTINCT
App as app,
Translated_Review as translated_review,
Sentiment as sentiment,
SAFE_CAST(Sentiment_Polarity as Float64) as sentiment_polarity,
SAFE_CAST(Sentiment_Subjectivity as Float64)as sentiment_subjectivity
FROM {{source('bronze','extracted_googleplaystore_user_reviews')}}
WHERE Translated_Review IS NOT NULL