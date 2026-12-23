WITH user_revenue AS (

  SELECT
    fullVisitorId AS user_id,
    ROUND(
      COALESCE(SUM(totals.totalTransactionRevenue), 0) / 1000000,
      2
    ) AS total_revenue
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  GROUP BY user_id
  HAVING total_revenue > 0

),

ranked_users AS (

  SELECT
    user_id,
    total_revenue,
    ROW_NUMBER() OVER (
      ORDER BY total_revenue DESC
    ) AS revenue_rank,
    SUM(total_revenue) OVER () AS total_business_revenue,
    SUM(total_revenue) OVER (
      ORDER BY total_revenue DESC
      ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_revenue
  FROM user_revenue

)

SELECT
  revenue_rank,
  user_id,
  total_revenue,
  ROUND(
    SAFE_DIVIDE(
      total_revenue,
      total_business_revenue
    ) * 100,
    2
  ) AS individual_revenue_share,
  ROUND(
    SAFE_DIVIDE(
      cumulative_revenue,
      total_business_revenue
    ) * 100,
    2
  ) AS cumulative_revenue_share
FROM ranked_users
ORDER BY revenue_rank
LIMIT 100;