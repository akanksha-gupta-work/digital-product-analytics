SELECT
  trafficSource.source AS traffic_source,

  COUNT(*) AS sessions,

  COALESCE(SUM(totals.transactions), 0) AS transactions,

  ROUND(
    COALESCE(SUM(totals.totalTransactionRevenue), 0) / 1000000,
    2
  ) AS revenue,

  ROUND(
    SAFE_DIVIDE(
      COALESCE(SUM(totals.totalTransactionRevenue), 0) / 1000000,
      COUNT(*)
    ),
    2
  ) AS revenue_per_session

FROM `bigquery-public-data.google_analytics_sample.ga_sessions_20160801`

GROUP BY traffic_source

HAVING COUNT(*) >= 20

ORDER BY revenue_per_session DESC;