SELECT
  product.v2ProductName AS product_name,

  SUM(COALESCE(product.productQuantity, 0)) AS units_purchased,

  ROUND(
    COALESCE(SUM(product.productRevenue), 0) / 1000000,
    2
  ) AS product_revenue

FROM `bigquery-public-data.google_analytics_sample.ga_sessions_20160801`,
UNNEST(hits) AS hits,
UNNEST(hits.product) AS product

WHERE hits.eCommerceAction.action_type = '6'
  AND product.v2ProductName IS NOT NULL

GROUP BY product_name

HAVING product_revenue > 0

ORDER BY product_revenue DESC

LIMIT 20;