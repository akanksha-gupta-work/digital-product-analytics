SELECT
  trafficSource.source AS traffic_source,
  COUNT(*) AS sessions
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_20160801`
GROUP BY traffic_source
ORDER BY sessions DESC;