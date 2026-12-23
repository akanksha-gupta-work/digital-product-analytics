-- Check: why do customer counts differ (9,996 vs 10,022)?
SELECT
  COUNTIF(tx > 0) AS users_with_transactions,
  COUNTIF(rev > 0) AS users_with_revenue,
  COUNTIF(tx > 0 AND (rev IS NULL OR rev = 0)) AS transactions_but_no_revenue,
  COUNTIF(rev > 0 AND (tx IS NULL OR tx = 0)) AS revenue_but_no_transactions
FROM (
  SELECT
    fullVisitorId,
    SUM(totals.transactions) AS tx,
    SUM(totals.totalTransactionRevenue) / 1e6 AS rev
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  GROUP BY fullVisitorId
)