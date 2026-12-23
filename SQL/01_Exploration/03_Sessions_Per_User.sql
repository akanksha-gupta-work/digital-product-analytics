SELECT
  COUNT(*) AS total_sessions,
  COUNT(DISTINCT fullVisitorId) AS unique_users,
  COUNT(*) / COUNT(DISTINCT fullVisitorId) AS sessions_per_user
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_20160801`;