SELECT
app_name,
category,
rating,
installs,
total_reviews,
positive_reviews,
negative_reviews,
neutral_reviews,
avg_sentiment_polarity,
avg_sentiment_subjectivity
FROM {{ref ('int_app_review_metrics') }}