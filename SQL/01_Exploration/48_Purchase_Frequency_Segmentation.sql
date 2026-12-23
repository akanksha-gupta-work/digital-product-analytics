WITH customer_purchases AS (
  SELECT
    fullVisitorId AS user_id,
    SUM(COALESCE(totals.transactions, 0)) AS transactions,
    ROUND(
      COALESCE(SUM(totals.totalTransactionRevenue), 0) / 1000000,
      2
    ) AS total_revenue
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  GROUP BY user_id
  HAVING transactions > 0
),

purchase_segments AS (
  SELECT
    user_id,
    transactions,
    total_revenue,
    CASE
      WHEN transactions = 1 THEN '1 Purchase'
      WHEN transactions = 2 THEN '2 Purchases'
      WHEN transactions BETWEEN 3 AND 5 THEN '3-5 Purchases'
      ELSE '6+ Purchases'
    END AS purchase_frequency_segment
  FROM customer_purchases
)

SELECT
  purchase_frequency_segment,
  COUNT(*) AS customers,
  SUM(transactions) AS total_transactions,
  ROUND(SUM(total_revenue), 2) AS total_revenue,
  ROUND(
    SAFE_DIVIDE(
      SUM(total_revenue),
      COUNT(*)
    ),
    2
  ) AS revenue_per_customer
FROM purchase_segments
GROUP BY purchase_frequency_segment
ORDER BY
  CASE purchase_frequency_segment
    WHEN '1 Purchase' THEN 1
    WHEN '2 Purchases' THEN 2
    WHEN '3-5 Purchases' THEN 3
    WHEN '6+ Purchases' THEN 4
  END;