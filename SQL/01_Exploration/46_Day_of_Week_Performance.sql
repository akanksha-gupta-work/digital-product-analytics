WITH daily_performance AS (
  SELECT
    PARSE_DATE('%Y%m%d', _TABLE_SUFFIX) AS date,
    FORMAT_DATE('%A', PARSE_DATE('%Y%m%d', _TABLE_SUFFIX)) AS day_of_week,
    COUNT(*) AS sessions,
    COUNTIF(totals.transactions > 0) AS sessions_with_transaction,
    ROUND(
      COALESCE(SUM(totals.totalTransactionRevenue), 0) / 1000000,
      2
    ) AS revenue
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  GROUP BY date, day_of_week
)

SELECT
  day_of_week,
  SUM(sessions) AS sessions,
  SUM(sessions_with_transaction) AS sessions_with_transaction,
  ROUND(SUM(revenue), 2) AS revenue,
  ROUND(
    SAFE_DIVIDE(
      SUM(sessions_with_transaction),
      SUM(sessions)
    ) * 100,
    2
  ) AS conversion_rate,
  ROUND(
    SAFE_DIVIDE(
      SUM(revenue),
      SUM(sessions)
    ),
    2
  ) AS revenue_per_session
FROM daily_performance
GROUP BY day_of_week
ORDER BY conversion_rate DESC;