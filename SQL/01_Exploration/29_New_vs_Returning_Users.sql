SELECT
  CASE
    WHEN totals.newVisits = 1 THEN 'New User'
    ELSE 'Returning User'
  END AS user_type,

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

GROUP BY user_type

ORDER BY revenue DESC;