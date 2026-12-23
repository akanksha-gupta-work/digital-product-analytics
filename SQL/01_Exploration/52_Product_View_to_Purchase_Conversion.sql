WITH product_sessions AS (
  SELECT
    p.v2ProductName AS product_name,
    CONCAT(fullVisitorId, '-', CAST(visitId AS STRING)) AS session_id,
    MAX(IF(h.eCommerceAction.action_type = '2', 1, 0)) AS viewed,
    MAX(IF(h.eCommerceAction.action_type = '6', 1, 0)) AS purchased
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`,
    UNNEST(hits) AS h,
    UNNEST(h.product) AS p
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
    AND h.eCommerceAction.action_type IN ('2', '6')
    AND (p.isImpression IS NULL OR p.isImpression = FALSE)
    AND p.v2ProductName IS NOT NULL
  GROUP BY product_name, session_id
)

SELECT
  product_name,
  SUM(viewed) AS sessions_viewed,
  SUM(IF(viewed = 1 AND purchased = 1, 1, 0)) AS sessions_viewed_and_purchased,
  ROUND(SAFE_DIVIDE(
      SUM(IF(viewed = 1 AND purchased = 1, 1, 0)),
      SUM(viewed)
  ) * 100, 2) AS view_to_purchase_rate
FROM product_sessions
GROUP BY product_name
HAVING sessions_viewed >= 100
ORDER BY view_to_purchase_rate DESC
LIMIT 20;