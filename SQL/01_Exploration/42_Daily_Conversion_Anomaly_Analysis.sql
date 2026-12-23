WITH daily_performance AS (

  SELECT
    _TABLE_SUFFIX AS date,
    COUNT(*) AS sessions,
    COUNTIF(totals.transactions > 0) AS sessions_with_transaction,
    ROUND(
      SAFE_DIVIDE(
        COUNTIF(totals.transactions > 0),
        COUNT(*)
      ) * 100,
      2
    ) AS conversion_rate
    FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  GROUP BY date

),

performance_baseline AS (

  SELECT
    date,
    sessions,
    sessions_with_transaction,
    conversion_rate,
    ROUND(
      AVG(conversion_rate) OVER (),
      2
    ) AS average_conversion_rate
  FROM daily_performance

)

SELECT
  date,
  sessions,
  sessions_with_transaction,
  conversion_rate,
  average_conversion_rate,
  ROUND(
    conversion_rate - average_conversion_rate,
    2
  ) AS conversion_rate_difference,
  CASE
    WHEN conversion_rate >= average_conversion_rate * 1.5
      THEN 'High Conversion'
    WHEN conversion_rate <= average_conversion_rate * 0.5
      THEN 'Low Conversion'
    ELSE 'Normal'
  END AS performance_status
FROM performance_baseline
ORDER BY date;