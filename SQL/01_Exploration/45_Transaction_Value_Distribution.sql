WITH transaction_values AS (
  SELECT
    totals.totalTransactionRevenue / 1000000 AS transaction_revenue
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE totals.transactions > 0
    AND totals.totalTransactionRevenue IS NOT NULL
)

SELECT
  COUNT(*) AS total_transactions,
  ROUND(AVG(transaction_revenue), 2) AS average_transaction_value,
  ROUND(MIN(transaction_revenue), 2) AS minimum_transaction_value,
  ROUND(MAX(transaction_revenue), 2) AS maximum_transaction_value,
  ROUND(
    APPROX_QUANTILES(transaction_revenue, 100)[OFFSET(50)],
    2
  ) AS median_transaction_value,
  ROUND(
    APPROX_QUANTILES(transaction_revenue, 100)[OFFSET(25)],
    2
  ) AS p25_transaction_value,
  ROUND(
    APPROX_QUANTILES(transaction_revenue, 100)[OFFSET(75)],
    2
  ) AS p75_transaction_value
FROM transaction_values;