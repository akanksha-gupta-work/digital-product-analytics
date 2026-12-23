WITH customer_activity AS (
  SELECT
    fullVisitorId AS user_id,
    SUM(COALESCE(totals.transactions, 0)) AS transactions,
    ROUND(
      COALESCE(SUM(totals.totalTransactionRevenue), 0) / 1000000,
      2
    ) AS total_revenue
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  GROUP BY user_id
  HAVING transactions > 0
)

SELECT
  user_id,
  transactions,
  total_revenue,
  ROUND(
    SAFE_DIVIDE(total_revenue, transactions),
    2
  ) AS revenue_per_transaction
FROM customer_activity
ORDER BY total_revenue DESC
LIMIT 100;