-- ============================================================
-- 25. SQL AND PYTHON DATA RECONCILIATION
-- STEP 2: BIGQUERY SUMMARY TOTALS
-- ============================================================

SELECT
    COUNT(*) AS total_sessions,

    SUM(COALESCE(totals.transactions, 0))
        AS total_transactions,

    COUNTIF(
        COALESCE(totals.transactions, 0) > 0
    ) AS sessions_with_transactions,

    ROUND(
        SUM(COALESCE(totals.totalTransactionRevenue, 0)) / 1000000,
        2
    ) AS total_revenue

FROM
    `bigquery-public-data.google_analytics_sample.ga_sessions_*`

WHERE
    _TABLE_SUFFIX BETWEEN '20160801' AND '20170801';