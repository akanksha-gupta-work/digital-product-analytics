SELECT
  geoNetwork.country AS country,
  COUNT(*) AS sessions,
  COALESCE(SUM(totals.transactions), 0) AS transactions,
  ROUND(
    SAFE_DIVIDE(
      COALESCE(SUM(totals.transactions), 0),
      COUNT(*)
    ) * 100,
    2
  ) AS conversion_rate
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_20160801`
GROUP BY country
HAVING COUNT(*) >= 20
ORDER BY sessions DESC;