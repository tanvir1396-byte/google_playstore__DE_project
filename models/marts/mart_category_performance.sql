SELECT
category,
COUNT(app_name) as total_apps,
AVG(rating)as avg_rating,
SUM(installs)as total_installs,
SUM(total_reviews) as total_reviews,
SUM(positive_reviews) as positive_reviews,
SUM(negative_reviews) as negative_reviews,
SUM(neutral_reviews)as neutral_reviews
FROM {{ ref('int_app_review_metrics') }}
GROUP BY category
