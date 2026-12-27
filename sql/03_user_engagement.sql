-- Calculate user engagement within 7 days of installation

CREATE OR REPLACE TABLE `blix-marketing-analysis.marts.user_engagement` AS
SELECT
    i.install_id,
    i.device_key,
    i.install_date,
    i.channel,
    i.campaign,

    MAX(IF(e.event_name = 'install', e.system, NULL)) AS system,
    MAX(IF(e.event_name = 'install', e.app_version, NULL)) AS app_version,

    COUNTIF(e.event_name = 'install') AS install_event_count,
    COUNTIF(e.event_name = 'onboarding_finished') > 0 AS onboarding_completed,
    COUNTIF(e.event_name = 'search_completed') AS searches,
    COUNTIF(e.event_name = 'content_view') AS content_views,

    COUNTIF(e.event_name IN ('search_completed', 'content_view')) > 0
        AS is_engaged

FROM `blix-marketing-analysis.staging.stg_installs` i
LEFT JOIN `blix-marketing-analysis.staging.stg_events` e
    ON i.device_key = e.user_ref
    AND e.event_ts >= i.install_ts
    AND e.event_ts < TIMESTAMP_ADD(i.install_ts, INTERVAL 7 DAY)

WHERE i.device_key IS NOT NULL
    AND i.install_date <= DATE '2026-11-23'

GROUP BY
    i.install_id,
    i.device_key,
    i.install_date,
    i.channel,
    i.campaign;

-- Validate user engagement table

SELECT
    COUNT(*) AS total_installs,
    COUNT(DISTINCT install_id) AS unique_installs,
    COUNTIF(install_event_count != 1) AS invalid_install_event_counts,
    COUNTIF(is_engaged) AS engaged_users
FROM `blix-marketing-analysis.marts.user_engagement`;

-- Compare engagement across acquisition channels

SELECT
    channel,
    COUNT(*) AS eligible_installs,
    COUNTIF(is_engaged) AS engaged_users,
    ROUND(100 * SAFE_DIVIDE(COUNTIF(is_engaged), COUNT(*)), 2)
        AS engagement_rate_pct
FROM `blix-marketing-analysis.marts.user_engagement`
GROUP BY channel
ORDER BY engagement_rate_pct DESC;