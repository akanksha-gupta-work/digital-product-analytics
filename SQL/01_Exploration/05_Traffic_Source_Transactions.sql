SELECT
  trafficSource.source AS traffic_source,
  COUNT(*) AS sessions,
  SUM(totals.transactions) AS transactions
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_20160801`
GROUP BY traffic_source
ORDER BY transactions DESC;