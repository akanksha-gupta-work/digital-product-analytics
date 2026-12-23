CREATE OR REPLACE TABLE `digital-project-analytics.dashboard_data.daily_performance` AS
SELECT
  PARSE_DATE('%Y%m%d', _TABLE_SUFFIX) AS date,
  COUNT(*) AS sessions,
  COUNT(DISTINCT fullVisitorId) AS unique_users,
  COUNTIF(totals.transactions > 0) AS sessions_with_transaction,
  SUM(COALESCE(totals.transactions, 0)) AS transactions,
  ROUND(SUM(COALESCE(totals.totalTransactionRevenue, 0)) / 1000000, 2) AS revenue,
  COUNTIF(totals.bounces = 1) AS bounces,
  SUM(COALESCE(totals.pageviews, 0)) AS pageviews
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY date;