SELECT
app_name,
category,
total_reviews,
positive_reviews,
negative_reviews,
neutral_reviews,
SAFE_DIVIDE(positive_reviews,total_reviews)*100 as positive_review_percentage,
SAFE_DIVIDE(negative_reviews,total_reviews)*100 as negative_review_percentage,
SAFE_DIVIDE(neutral_reviews,total_reviews)*100 as neutral_review_percentage
FROM {{ ref('int_app_review_metrics') }}