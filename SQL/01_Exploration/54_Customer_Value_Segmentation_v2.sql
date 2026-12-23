WITH user_activity AS (
  SELECT
    fullVisitorId AS user_id,
    COUNT(*) AS sessions,
    SUM(COALESCE(totals.transactions, 0)) AS transactions,
    SUM(COALESCE(totals.totalTransactionRevenue, 0)) / 1000000 AS total_revenue
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  GROUP BY user_id
),

user_segments AS (
  SELECT
    *,
    CASE
      WHEN total_revenue = 0 THEN 'No Purchase'
      WHEN total_revenue < 50 THEN 'Low Value'
      WHEN total_revenue <= 200 THEN 'Medium Value'
      ELSE 'High Value'
    END AS customer_value_segment
  FROM user_activity
)

SELECT
  customer_value_segment,
  COUNT(*) AS users,
  SUM(sessions) AS sessions,
  SUM(transactions) AS transactions,
  ROUND(SUM(total_revenue), 2) AS revenue,
  ROUND(SUM(total_revenue) / SUM(SUM(total_revenue)) OVER () * 100, 2) AS revenue_share_pct,
  ROUND(SAFE_DIVIDE(SUM(total_revenue), COUNT(*)), 2) AS avg_revenue_per_user
FROM user_segments
GROUP BY customer_value_segment
ORDER BY revenue DESC;