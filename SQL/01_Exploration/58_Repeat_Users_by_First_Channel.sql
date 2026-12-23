WITH user_sessions AS (
  SELECT
    fullVisitorId,
    channelGrouping AS channel,
    visitStartTime,
    totals.transactions AS transactions
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
),

user_summary AS (
  SELECT
    fullVisitorId,
    ARRAY_AGG(channel ORDER BY visitStartTime LIMIT 1)[OFFSET(0)] AS first_channel,
    COUNT(*) AS sessions,
    COUNTIF(transactions > 0) AS sessions_with_transaction
  FROM user_sessions
  GROUP BY fullVisitorId
)

SELECT
  first_channel,
  COUNT(*) AS users,
  COUNTIF(sessions > 1) AS repeat_users,
  ROUND(SAFE_DIVIDE(COUNTIF(sessions > 1), COUNT(*)) * 100, 2) AS repeat_user_rate,
  COUNTIF(sessions_with_transaction > 0) AS purchasing_users,
  ROUND(SAFE_DIVIDE(COUNTIF(sessions_with_transaction > 0), COUNT(*)) * 100, 2) AS purchasing_user_rate
FROM user_summary
GROUP BY first_channel
ORDER BY users DESC;