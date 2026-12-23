SELECT
  _TABLE_SUFFIX AS date,

  COUNT(*) AS sessions,

  COUNT(DISTINCT fullVisitorId) AS unique_users,

  COALESCE(SUM(totals.transactions), 0) AS transactions,

  ROUND(
    COALESCE(SUM(totals.totalTransactionRevenue), 0) / 1000000,
    2
  ) AS revenue,

  ROUND(
    SAFE_DIVIDE(
      COALESCE(SUM(totals.transactions), 0),
      COUNT(*)
    ) * 100,
    2
  ) AS conversion_rate

FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`

GROUP BY date

ORDER BY date;