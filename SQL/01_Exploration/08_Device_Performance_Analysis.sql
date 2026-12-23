SELECT
  device.deviceCategory AS device_category,
  COUNT(*) AS sessions,
  SUM(totals.transactions) AS transactions,
  ROUND(
    SAFE_DIVIDE(SUM(totals.transactions), COUNT(*)) * 100,
    2
  ) AS conversion_rate
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_20160801`
GROUP BY device_category
ORDER BY conversion_rate DESC;