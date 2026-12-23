WITH daily_performance AS (
  SELECT
    PARSE_DATE('%Y%m%d', _TABLE_SUFFIX) AS date,
    FORMAT_DATE(
      '%A',
      PARSE_DATE('%Y%m%d', _TABLE_SUFFIX)
    ) AS day_of_week,
    COUNT(*) AS sessions,
    ROUND(
      COALESCE(SUM(totals.totalTransactionRevenue), 0) / 1000000,
      2
    ) AS revenue
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  GROUP BY date, day_of_week
)

SELECT
  day_of_week,
  SUM(sessions) AS sessions,
  ROUND(SUM(revenue), 2) AS revenue,
  ROUND(
    SAFE_DIVIDE(
      SUM(revenue),
      SUM(sessions)
    ),
    2
  ) AS revenue_per_session
FROM daily_performance
GROUP BY day_of_week
ORDER BY revenue_per_session DESC;