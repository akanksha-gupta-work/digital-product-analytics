SELECT
  trafficSource.source AS traffic_source,
  device.deviceCategory AS device_category,
  COUNT(*) AS sessions,
  COALESCE(SUM(totals.transactions), 0) AS transactions,
  ROUND(
    SAFE_DIVIDE(
      COALESCE(SUM(totals.totalTransactionRevenue), 0),
      1000000
    ),
    2
  ) AS revenue
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_20160801`
GROUP BY traffic_source, device_category
HAVING COUNT(*) >= 20
ORDER BY revenue DESC;