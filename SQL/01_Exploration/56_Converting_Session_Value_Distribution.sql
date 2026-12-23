WITH converting_sessions AS (
  SELECT
    totals.totalTransactionRevenue / 1000000 AS session_revenue
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
    AND totals.transactions > 0
    AND totals.totalTransactionRevenue IS NOT NULL
)

SELECT
  COUNT(*) AS converting_sessions,
  ROUND(SUM(session_revenue), 2) AS total_revenue,
  ROUND(AVG(session_revenue), 2) AS avg_revenue_per_converting_session,
  ROUND(MIN(session_revenue), 2) AS min_session_revenue,
  ROUND(APPROX_QUANTILES(session_revenue, 100)[OFFSET(25)], 2) AS approx_p25_session_revenue,
  ROUND(APPROX_QUANTILES(session_revenue, 100)[OFFSET(50)], 2) AS approx_median_session_revenue,
  ROUND(APPROX_QUANTILES(session_revenue, 100)[OFFSET(75)], 2) AS approx_p75_session_revenue,
  ROUND(MAX(session_revenue), 2) AS max_session_revenue
FROM converting_sessions;