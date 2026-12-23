SELECT
  trafficSource.source AS traffic_source,
  COUNT(*) AS sessions,
  COALESCE(SUM(totals.transactions), 0) AS transactions,
  ROUND(
    SAFE_DIVIDE(
      COALESCE(SUM(totals.totalTransactionRevenue), 0),
      1000000
    ),
    2
  ) AS revenue,
  ROUND(
    SAFE_DIVIDE(
      COALESCE(SUM(totals.transactions), 0),
      COUNT(*)
    ) * 100,
    2
  ) AS conversion_rate
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
GROUP BY traffic_source
HAVING COUNT(*) >= 20
ORDER BY revenue DESC;