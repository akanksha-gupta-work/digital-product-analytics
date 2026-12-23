WITH user_revenue AS (
  SELECT
    fullVisitorId AS user_id,
    SUM(COALESCE(totals.totalTransactionRevenue, 0)) / 1000000 AS total_revenue
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  GROUP BY user_id
  HAVING total_revenue > 0
),

ranked_customers AS (
  SELECT
    total_revenue,
    ROW_NUMBER() OVER (ORDER BY total_revenue DESC) AS revenue_rank,
    COUNT(*) OVER () AS total_customers,
    SUM(total_revenue) OVER () AS total_business_revenue
  FROM user_revenue
)

SELECT
  top_pct AS top_customers_pct,
  COUNTIF(revenue_rank <= CEIL(total_customers * top_pct / 100)) AS customers,
  ROUND(SUM(IF(revenue_rank <= CEIL(total_customers * top_pct / 100),
               total_revenue, 0)), 2) AS revenue,
  ROUND(SUM(IF(revenue_rank <= CEIL(total_customers * top_pct / 100),
               total_revenue, 0)) / MAX(total_business_revenue) * 100, 2) AS revenue_share_pct
FROM ranked_customers,
  UNNEST([1, 5, 10, 20, 50, 100]) AS top_pct
GROUP BY top_pct
ORDER BY top_pct;