SELECT
  p.v2ProductName AS product_name,
  COUNTIF(h.eCommerceAction.action_type = '2') AS product_detail_views,
  SUM(IF(h.eCommerceAction.action_type = '6',
         COALESCE(p.productQuantity, 0), 0)) AS units_purchased,
  ROUND(SUM(IF(h.eCommerceAction.action_type = '6',
         COALESCE(p.productRevenue, 0), 0)) / 1000000, 2) AS product_revenue,
  ROUND(SAFE_DIVIDE(
      SUM(IF(h.eCommerceAction.action_type = '6', COALESCE(p.productRevenue, 0), 0)),
      1000000 * SUM(IF(h.eCommerceAction.action_type = '6', COALESCE(p.productQuantity, 0), 0))
  ), 2) AS revenue_per_unit
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`,
  UNNEST(hits) AS h,
  UNNEST(h.product) AS p
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  AND h.eCommerceAction.action_type IN ('2', '6')
  AND (p.isImpression IS NULL OR p.isImpression = FALSE)
  AND p.v2ProductName IS NOT NULL
GROUP BY product_name
ORDER BY product_revenue DESC;