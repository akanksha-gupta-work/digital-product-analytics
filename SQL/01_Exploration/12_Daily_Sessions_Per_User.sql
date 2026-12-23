SELECT
  _TABLE_SUFFIX AS date,
  COUNT(*) AS sessions,
  COUNT(DISTINCT fullVisitorId) AS unique_users,
  ROUND(
    SAFE_DIVIDE(
      COUNT(*),
      COUNT(DISTINCT fullVisitorId)
    ),
    2
  ) AS sessions_per_user
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
GROUP BY date
ORDER BY date;