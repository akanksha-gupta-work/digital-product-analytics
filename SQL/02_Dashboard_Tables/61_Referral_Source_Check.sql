-- 61_Referral_Source_Check
-- Purpose: check whether the Referral channel's revenue (about 40% of total)
-- really comes from referring websites.
-- Result (Aug 2016 - Aug 2017): about 95% of Referral revenue has source "(direct)";
-- most of the rest comes from Google-owned domains (mail.google.com, sites.google.com).

SELECT
  trafficSource.source AS source,
  COUNT(*) AS sessions,
  COUNTIF(totals.transactions > 0) AS converting_sessions,
  ROUND(SUM(totals.totalTransactionRevenue) / 1e6, 2) AS revenue
FROM `bigquery-public-data.google_analytics_sample.ga_sessions_*`
WHERE _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'
  AND channelGrouping = 'Referral'
GROUP BY source
ORDER BY revenue DESC
LIMIT 10;
