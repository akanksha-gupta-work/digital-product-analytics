SELECT
  trafficSource.source AS traffic_source,
  COALESCE(SUM(totals.transactions), 0) AS transactions,
  ROUND(
    SAFE_DIVIDE(
      COALESCE(SUM(totals.totalTransactionRevenue), 0),
      1000000
    ),
    2
  ) AS revenue,
  ROUND(
    SAFE_DIVIDE(
      COALESCE(SUM(totals.totalTransactionRevenue), 0),
      1000000 * COALESCE(SUM(totals.transactions), 0)
    ),
    2
  ) AS average_order_value
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
GROUP BY traffic_source
HAVING SUM(totals.transactions) > 0
ORDER BY average_order_value DESC;