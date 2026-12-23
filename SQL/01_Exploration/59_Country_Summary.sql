SELECT
  FORMAT_DATE('%Y-%m', PARSE_DATE('%Y%m%d', _TABLE_SUFFIX)) AS month,
  geoNetwork.continent AS continent,
  geoNetwork.country AS country,
  COUNT(*) AS sessions,
  COUNTIF(totals.transactions > 0) AS sessions_with_transaction,
  SUM(COALESCE(totals.transactions, 0)) AS transactions,
  ROUND(SUM(COALESCE(totals.totalTransactionRevenue, 0)) / 1000000, 2) AS revenue
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY month, continent, country
ORDER BY month, revenue DESC;