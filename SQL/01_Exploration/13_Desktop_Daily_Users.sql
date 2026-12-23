SELECT
  _TABLE_SUFFIX AS date,
  COUNT(*) AS sessions,
  COUNT(DISTINCT fullVisitorId) AS unique_users
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE device.deviceCategory = 'desktop'
GROUP BY date
ORDER BY date;