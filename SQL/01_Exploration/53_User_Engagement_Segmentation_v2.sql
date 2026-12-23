WITH user_activity AS (
  SELECT
    fullVisitorId AS user_id,
    COUNT(*) AS session_count,
    COUNTIF(totals.transactions > 0) AS sessions_with_transaction,
    SUM(COALESCE(totals.transactions, 0)) AS transactions,
    SUM(COALESCE(totals.totalTransactionRevenue, 0)) / 1000000 AS revenue
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  GROUP BY user_id
),

user_segments AS (
  SELECT
    *,
    CASE
      WHEN session_count = 1 THEN 'One-Time User'
      WHEN session_count BETWEEN 2 AND 3 THEN 'Occasional User'
      ELSE 'Highly Engaged User'
    END AS engagement_segment
  FROM user_activity
)

SELECT
  engagement_segment,
  COUNT(*) AS users,
  SUM(session_count) AS sessions,
  SUM(sessions_with_transaction) AS sessions_with_transaction,
  SUM(transactions) AS transactions,
  ROUND(SUM(revenue), 2) AS revenue,
  ROUND(SAFE_DIVIDE(SUM(sessions_with_transaction), SUM(session_count)) * 100, 2) AS conversion_rate,
  ROUND(SAFE_DIVIDE(SUM(revenue), COUNT(*)), 2) AS revenue_per_user
FROM user_segments
GROUP BY engagement_segment
ORDER BY conversion_rate DESC;