-- Compare MMP installs with network-reported downloads

CREATE OR REPLACE TABLE
    `blix-marketing-analysis.marts.attribution_comparison` AS

WITH network_daily AS (
    SELECT
        reported_date AS day,
        channel,
        campaign,
        COUNT(*) AS reported_downloads,
        COUNTIF(advertising_id IS NULL) AS downloads_without_id
    FROM `blix-marketing-analysis.staging.stg_ad_network_downloads`
    WHERE reported_date BETWEEN DATE '2026-01-01' AND DATE '2026-11-30'
    GROUP BY day, channel, campaign
),

mmp_daily AS (
    SELECT
        day,
        channel,
        campaign,
        installs AS mmp_installs,
        spend_pln
    FROM `blix-marketing-analysis.marts.daily_channel_performance`
    WHERE channel != 'Organic'
)

SELECT
    day,
    channel,
    campaign,
    COALESCE(m.mmp_installs, 0) AS mmp_installs,
    COALESCE(n.reported_downloads, 0) AS reported_downloads,
    COALESCE(n.downloads_without_id, 0) AS downloads_without_id,
    m.spend_pln
FROM mmp_daily m
FULL OUTER JOIN network_daily n USING (day, channel, campaign);

-- Calculate attribution discrepancies

SELECT
    channel,
    SUM(mmp_installs) AS mmp_installs,
    SUM(reported_downloads) AS reported_downloads,
    SUM(reported_downloads) - SUM(mmp_installs) AS difference,

    ROUND(
        100 * SAFE_DIVIDE(
            SUM(reported_downloads) - SUM(mmp_installs),
            SUM(mmp_installs)
        ), 2
    ) AS difference_pct,

    ROUND(
        SAFE_DIVIDE(SUM(spend_pln), SUM(mmp_installs)), 2
    ) AS mmp_cpi,

    ROUND(
        SAFE_DIVIDE(SUM(spend_pln), SUM(reported_downloads)), 2
    ) AS cost_per_reported_download

FROM `blix-marketing-analysis.marts.attribution_comparison`
GROUP BY channel
ORDER BY difference_pct DESC;

-- Identify advertising IDs reported by multiple networks

WITH advertising_ids AS (
    SELECT
        advertising_id,
        COUNT(DISTINCT channel) AS network_count
    FROM `blix-marketing-analysis.staging.stg_ad_network_downloads`
    WHERE advertising_id IS NOT NULL
        AND reported_date BETWEEN DATE '2026-01-01' AND DATE '2026-11-30'
    GROUP BY advertising_id
)

SELECT
    COUNT(*) AS unique_advertising_ids,
    COUNTIF(network_count > 1) AS shared_advertising_ids,
    ROUND(
        100 * SAFE_DIVIDE(COUNTIF(network_count > 1), COUNT(*)), 2
    ) AS shared_ids_pct
FROM advertising_ids;