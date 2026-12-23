SELECT
  trafficSource.source AS traffic_source,
  COUNT(*) AS sessions,
  COALESCE(SUM(totals.transactions), 0) AS transactions,
  ROUND(
    SAFE_DIVIDE(
      COALESCE(SUM(totals.transactions), 0),
      COUNT(*)
    ) * 100,
    2
  ) AS conversion_rate,
  ROUND(
    SAFE_DIVIDE(
      COALESCE(SUM(totals.totalTransactionRevenue), 0),
      1000000
    ),
    2
  ) AS revenue
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_20160801`
WHERE device.deviceCategory = 'desktop'
GROUP BY traffic_source
HAVING COUNT(*) >= 20
ORDER BY conversion_rate DESC;