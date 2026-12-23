SELECT
  device.deviceCategory AS device_category,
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
WHERE trafficSource.source = 'youtube.com'
GROUP BY device_category
ORDER BY conversion_rate DESC;