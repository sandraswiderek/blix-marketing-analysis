-- Check row counts and date ranges

SELECT
    'installs' AS table_name,
    COUNT(*) AS row_count,
    MIN(DATE(TIMESTAMP_SECONDS(install_time), 'Europe/Warsaw')) AS first_date,
    MAX(DATE(TIMESTAMP_SECONDS(install_time), 'Europe/Warsaw')) AS last_date
FROM `blix-marketing-analysis.raw.installs`

UNION ALL

SELECT
    'events',
    COUNT(*),
    MIN(DATE(TIMESTAMP_SECONDS(event_time), 'Europe/Warsaw')),
    MAX(DATE(TIMESTAMP_SECONDS(event_time), 'Europe/Warsaw'))
FROM `blix-marketing-analysis.raw.events`

UNION ALL

SELECT
    'ad_network_downloads',
    COUNT(*),
    MIN(DATE(TIMESTAMP_SECONDS(reported_at), 'Europe/Warsaw')),
    MAX(DATE(TIMESTAMP_SECONDS(reported_at), 'Europe/Warsaw'))
FROM `blix-marketing-analysis.raw.ad_network_downloads`

UNION ALL

SELECT
    'spend',
    COUNT(*),
    MIN(day),
    MAX(day)
FROM `blix-marketing-analysis.raw.spend`;

-- Check installation identifiers

SELECT
    COUNT(*) AS total_installs,
    COUNT(DISTINCT install_id) AS unique_install_ids,
    COUNT(DISTINCT device_key) AS unique_device_keys,
    COUNTIF(device_key IS NULL OR device_key IN ('', '000000'))
        AS invalid_device_keys,
    COUNTIF(ad_id IS NULL) AS missing_ad_ids,
    COUNTIF(ad_id = '000000') AS placeholder_ad_ids
FROM `blix-marketing-analysis.raw.installs`;

-- Check missing and invalid event identifiers

SELECT
    COUNT(*) AS total_events,
    COUNTIF(user_ref IS NULL) AS missing_user_refs,
    COUNTIF(user_ref = '000000') AS placeholder_user_refs
FROM `blix-marketing-analysis.raw.events`;

-- Check exact duplicate events

SELECT
    COUNT(*) - (
        SELECT COUNT(*)
        FROM (
            SELECT DISTINCT *
            FROM `blix-marketing-analysis.raw.events`
        )
    ) AS duplicate_events
FROM `blix-marketing-analysis.raw.events`;

-- Check exact duplicate network downloads

SELECT
    COUNT(*) - (
        SELECT COUNT(*)
        FROM (
            SELECT DISTINCT *
            FROM `blix-marketing-analysis.raw.ad_network_downloads`
        )
    ) AS duplicate_downloads
FROM `blix-marketing-analysis.raw.ad_network_downloads`;

-- Check event attribution and observation window

SELECT
    COUNTIF(i.device_key IS NULL) AS unmatched_events,       -- Can the event be attributed to the installation?
    COUNTIF(e.event_time < i.install_time) AS events_before_install,   -- Did the event occur on or after installation?
    COUNTIF(e.event_time >= i.install_time + 7 * 24 * 60 * 60) -- Is it within 7 days of installation?
        AS events_outside_7_days
FROM `blix-marketing-analysis.raw.events` e
LEFT JOIN `blix-marketing-analysis.raw.installs` i
    ON e.user_ref = i.device_key
WHERE e.user_ref IS NOT NULL
    AND e.user_ref NOT IN ('', '000000');

-- Check installations without events

SELECT
    COUNTIF(e.user_ref IS NULL) AS installs_without_events
FROM `blix-marketing-analysis.raw.installs` i
LEFT JOIN (
    SELECT DISTINCT user_ref
    FROM `blix-marketing-analysis.raw.events`
) e
    ON i.device_key = e.user_ref
WHERE i.device_key IS NOT NULL
    AND i.device_key NOT IN ('', '000000');

-- Check advertising costs

SELECT
    COUNTIF(cost_pln IS NULL) AS missing_costs,
    COUNTIF(cost_pln <= 0) AS non_positive_costs,
    SUM(cost_pln) AS total_spend
FROM `blix-marketing-analysis.raw.spend`;

-- Check uniqueness of daily campaign spend

SELECT
    day,
    channel,
    campaign,
    COUNT(*) AS row_count
FROM `blix-marketing-analysis.raw.spend`
GROUP BY day, channel, campaign
HAVING COUNT(*) > 1;

-- Check network advertising identifiers

SELECT
    network,
    COUNT(*) AS reported_downloads,
    COUNTIF(advertising_id IS NULL) AS missing_advertising_ids,
    COUNTIF(advertising_id = '000000') AS placeholder_advertising_ids
FROM `blix-marketing-analysis.raw.ad_network_downloads`
GROUP BY network;

-- Calculate the percentage of invalid advertising IDs

SELECT
    COUNT(*) AS total_installs,
    COUNTIF(ad_id IS NULL OR ad_id IN ('', '000000'))
        AS invalid_ad_ids,
    ROUND(
        100 * SAFE_DIVIDE(
            COUNTIF(ad_id IS NULL OR ad_id IN ('', '000000')),
            COUNT(*)
        ), 2
    ) AS invalid_ad_ids_pct
FROM `blix-marketing-analysis.raw.installs`;