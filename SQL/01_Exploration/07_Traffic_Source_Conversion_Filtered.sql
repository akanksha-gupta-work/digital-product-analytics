SELECT
    trafficSource.source AS traffic_source,
    COUNT(*) AS sessions,
    SUM(COALESCE(totals.transactions, 0)) AS transactions,
    ROUND(
        SAFE_DIVIDE(
            COUNTIF(totals.transactions > 0),
            COUNT(*)
        ) * 100,
        2
    ) AS conversion_rate

FROM
    `bigquery-public-data.google_analytics_sample.ga_sessions_20160801`

GROUP BY
    traffic_source

HAVING
    COUNT(*) >= 20

ORDER BY
    conversion_rate DESC;