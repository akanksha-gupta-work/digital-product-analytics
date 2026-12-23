SELECT
  trafficSource.source AS traffic_source,

  COUNT(*) AS sessions,

  COALESCE(SUM(totals.pageviews), 0) AS pageviews,

  ROUND(
    SAFE_DIVIDE(
      COALESCE(SUM(totals.pageviews), 0),
      COUNT(*)
    ),
    2
  ) AS avg_pages_per_session,

  ROUND(
    SAFE_DIVIDE(
      COALESCE(SUM(totals.bounces), 0),
      COUNT(*)
    ) * 100,
    2
  ) AS bounce_rate

FROM `bigquery-public-data.google_analytics_sample.ga_sessions_20160801`

GROUP BY traffic_source

HAVING COUNT(*) >= 20

ORDER BY avg_pages_per_session DESC;