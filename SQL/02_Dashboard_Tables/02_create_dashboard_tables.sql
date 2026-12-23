-- 1. Acquisition (from query 57)
CREATE OR REPLACE TABLE `digital-project-analytics.dashboard_data.acquisition_summary` AS
SELECT
  DATE_TRUNC(PARSE_DATE('%Y%m%d', _TABLE_SUFFIX), MONTH) AS month,
  channelGrouping AS channel,
  trafficSource.source AS traffic_source,
  trafficSource.medium AS traffic_medium,
  device.deviceCategory AS device_category,
  COUNT(*) AS sessions,
  COUNTIF(totals.transactions > 0) AS sessions_with_transaction,
  SUM(COALESCE(totals.transactions, 0)) AS transactions,
  ROUND(SUM(COALESCE(totals.totalTransactionRevenue, 0)) / 1000000, 2) AS revenue,
  COUNTIF(totals.bounces = 1) AS bounces,
  SUM(COALESCE(totals.pageviews, 0)) AS pageviews
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY month, channel, traffic_source, traffic_medium, device_category;

-- 2. Country (from query 59)
CREATE OR REPLACE TABLE `digital-project-analytics.dashboard_data.country_summary` AS
SELECT
  DATE_TRUNC(PARSE_DATE('%Y%m%d', _TABLE_SUFFIX), MONTH) AS month,
  geoNetwork.continent AS continent,
  geoNetwork.country AS country,
  COUNT(*) AS sessions,
  COUNTIF(totals.transactions > 0) AS sessions_with_transaction,
  SUM(COALESCE(totals.transactions, 0)) AS transactions,
  ROUND(SUM(COALESCE(totals.totalTransactionRevenue, 0)) / 1000000, 2) AS revenue
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
GROUP BY month, continent, country;

-- 3. Product performance (from query 51)
CREATE OR REPLACE TABLE `digital-project-analytics.dashboard_data.product_performance` AS
SELECT
  p.v2ProductName AS product_name,
  COUNTIF(h.eCommerceAction.action_type = '2') AS product_detail_views,
  SUM(IF(h.eCommerceAction.action_type = '6', COALESCE(p.productQuantity, 0), 0)) AS units_purchased,
  ROUND(SUM(IF(h.eCommerceAction.action_type = '6', COALESCE(p.productRevenue, 0), 0)) / 1000000, 2) AS product_revenue
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`,
  UNNEST(hits) AS h,
  UNNEST(h.product) AS p
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  AND h.eCommerceAction.action_type IN ('2', '6')
  AND (p.isImpression IS NULL OR p.isImpression = FALSE)
  AND p.v2ProductName IS NOT NULL
GROUP BY product_name;

-- 4. Product view-to-purchase (from query 52)
CREATE OR REPLACE TABLE `digital-project-analytics.dashboard_data.product_view_to_purchase` AS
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
  SUM(IF(viewed = 1 AND purchased = 1, 1, 0)) AS sessions_viewed_and_purchased
FROM product_sessions
GROUP BY product_name
HAVING sessions_viewed >= 100;

-- 5. Page conversion (from query 31_v2)
CREATE OR REPLACE TABLE `digital-project-analytics.dashboard_data.page_conversion` AS
SELECT
  h.page.pagePath AS page_path,
  COUNT(*) AS page_views,
  COUNT(DISTINCT CONCAT(fullVisitorId, '-', CAST(visitId AS STRING))) AS sessions,
  COUNT(DISTINCT IF(totals.transactions > 0,
        CONCAT(fullVisitorId, '-', CAST(visitId AS STRING)), NULL)) AS converting_sessions
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`,
  UNNEST(hits) AS h
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  AND h.type = 'PAGE'
GROUP BY page_path
HAVING page_views >= 20;

-- 6. User engagement segments (from query 53)
CREATE OR REPLACE TABLE `digital-project-analytics.dashboard_data.user_engagement_segments` AS
WITH user_activity AS (
  SELECT
    fullVisitorId,
    COUNT(*) AS session_count,
    COUNTIF(totals.transactions > 0) AS sessions_with_transaction,
    SUM(COALESCE(totals.transactions, 0)) AS transactions,
    SUM(COALESCE(totals.totalTransactionRevenue, 0)) / 1000000 AS revenue
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  GROUP BY fullVisitorId
)
SELECT
  CASE
    WHEN session_count = 1 THEN 'One-Time User'
    WHEN session_count BETWEEN 2 AND 3 THEN 'Occasional User'
    ELSE 'Highly Engaged User'
  END AS engagement_segment,
  COUNT(*) AS users,
  SUM(session_count) AS sessions,
  SUM(sessions_with_transaction) AS sessions_with_transaction,
  SUM(transactions) AS transactions,
  ROUND(SUM(revenue), 2) AS revenue
FROM user_activity
GROUP BY engagement_segment;

-- 7. Customer value segments (from query 54)
CREATE OR REPLACE TABLE `digital-project-analytics.dashboard_data.customer_value_segments` AS
WITH user_activity AS (
  SELECT
    fullVisitorId,
    COUNT(*) AS sessions,
    SUM(COALESCE(totals.transactions, 0)) AS transactions,
    SUM(COALESCE(totals.totalTransactionRevenue, 0)) / 1000000 AS total_revenue
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  GROUP BY fullVisitorId
)
SELECT
  CASE
    WHEN total_revenue = 0 THEN 'No Purchase'
    WHEN total_revenue < 50 THEN 'Low Value'
    WHEN total_revenue <= 200 THEN 'Medium Value'
    ELSE 'High Value'
  END AS customer_value_segment,
  COUNT(*) AS users,
  SUM(sessions) AS sessions,
  SUM(transactions) AS transactions,
  ROUND(SUM(total_revenue), 2) AS revenue
FROM user_activity
GROUP BY customer_value_segment;

-- 8. Revenue concentration (from query 55)
CREATE OR REPLACE TABLE `digital-project-analytics.dashboard_data.revenue_concentration` AS
WITH user_revenue AS (
  SELECT
    fullVisitorId,
    SUM(COALESCE(totals.totalTransactionRevenue, 0)) / 1000000 AS total_revenue
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  GROUP BY fullVisitorId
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
  ROUND(SUM(IF(revenue_rank <= CEIL(total_customers * top_pct / 100), total_revenue, 0)), 2) AS revenue,
  ROUND(SUM(IF(revenue_rank <= CEIL(total_customers * top_pct / 100), total_revenue, 0))
        / MAX(total_business_revenue) * 100, 2) AS revenue_share_pct
FROM ranked_customers,
  UNNEST([1, 5, 10, 20, 50, 100]) AS top_pct
GROUP BY top_pct;

-- 9. Purchase frequency (from query 48)
CREATE OR REPLACE TABLE `digital-project-analytics.dashboard_data.purchase_frequency` AS
WITH customer_purchases AS (
  SELECT
    fullVisitorId,
    SUM(COALESCE(totals.transactions, 0)) AS transactions,
    SUM(COALESCE(totals.totalTransactionRevenue, 0)) / 1000000 AS total_revenue
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  GROUP BY fullVisitorId
  HAVING transactions > 0
)
SELECT
  CASE
    WHEN transactions = 1 THEN '1 Purchase'
    WHEN transactions = 2 THEN '2 Purchases'
    WHEN transactions BETWEEN 3 AND 5 THEN '3-5 Purchases'
    ELSE '6+ Purchases'
  END AS purchase_frequency_segment,
  COUNT(*) AS customers,
  SUM(transactions) AS transactions,
  ROUND(SUM(total_revenue), 2) AS revenue
FROM customer_purchases
GROUP BY purchase_frequency_segment;

-- 10. Repeat users by first channel (from query 58)
CREATE OR REPLACE TABLE `digital-project-analytics.dashboard_data.repeat_users_first_channel` AS
WITH user_summary AS (
  SELECT
    fullVisitorId,
    ARRAY_AGG(channelGrouping ORDER BY visitStartTime LIMIT 1)[OFFSET(0)] AS first_channel,
    COUNT(*) AS sessions,
    COUNTIF(totals.transactions > 0) AS sessions_with_transaction
  FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
  WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  GROUP BY fullVisitorId
)
SELECT
  first_channel,
  COUNT(*) AS users,
  COUNTIF(sessions > 1) AS repeat_users,
  COUNTIF(sessions_with_transaction > 0) AS purchasing_users
FROM user_summary
GROUP BY first_channel;