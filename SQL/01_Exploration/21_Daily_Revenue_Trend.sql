SELECT
  _TABLE_SUFFIX AS date,
  COUNT(*) AS sessions,
  COALESCE(SUM(totals.transactions), 0) AS transactions,
  ROUND(
    SAFE_DIVIDE(
      COALESCE(SUM(totals.totalTransactionRevenue), 0),
      1000000
    ),
    2
  ) AS revenue
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
GROUP BY date
ORDER BY date;