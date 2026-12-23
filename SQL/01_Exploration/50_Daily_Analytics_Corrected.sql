SELECT
    _TABLE_SUFFIX AS date,
    COUNT(*) AS sessions,
    COUNT(DISTINCT fullVisitorId) AS unique_users,
    SUM(COALESCE(totals.transactions, 0)) AS transactions,
    COUNTIF(COALESCE(totals.transactions, 0) > 0) AS sessions_with_transactions,
    ROUND(
        SUM(COALESCE(totals.totalTransactionRevenue, 0)) / 1000000,
        2
    ) AS revenue,
    ROUND(
        SAFE_DIVIDE(
            COUNTIF(COALESCE(totals.transactions, 0) > 0),
            COUNT(*)
        ) * 100,
        2
    ) AS conversion_rate,
    ROUND(
        SAFE_DIVIDE(
            COUNTIF(totals.bounces = 1),
            COUNT(*)
        ) * 100,
        2
    ) AS bounce_rate

FROM
    `bigquery-public-data.google_analytics_sample.ga_sessions_*`

WHERE
    _TABLE_SUFFIX BETWEEN '20160801' AND '20170801'

GROUP BY
    date

ORDER BY
    date;