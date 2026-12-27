-- table stg_installs

-- Clean installation data

CREATE OR REPLACE TABLE `blix-marketing-analysis.staging.stg_installs` AS
SELECT
    install_id,
    CASE
        WHEN device_key IN ('', '000000') THEN NULL
        ELSE device_key
    END AS device_key,
    CASE
        WHEN ad_id IN ('', '000000') THEN NULL
        ELSE ad_id
    END AS ad_id,
    TIMESTAMP_SECONDS(install_time) AS install_ts,
    DATE(TIMESTAMP_SECONDS(install_time), 'Europe/Warsaw') AS install_date,
    channel,
    campaign
FROM `blix-marketing-analysis.raw.installs`;

-- table stg_events

-- Remove duplicate events and invalid device identifiers

CREATE OR REPLACE TABLE `blix-marketing-analysis.staging.stg_events` AS
SELECT DISTINCT
    user_ref,
    TIMESTAMP_SECONDS(event_time) AS event_ts,
    DATE(TIMESTAMP_SECONDS(event_time), 'Europe/Warsaw') AS event_date,
    event_name,
    system,
    app_version
FROM `blix-marketing-analysis.raw.events`
WHERE user_ref IS NOT NULL
    AND user_ref NOT IN ('', '000000');

-- table stg_ad_network_downloads

-- Clean network-reported download data

CREATE OR REPLACE TABLE
    `blix-marketing-analysis.staging.stg_ad_network_downloads` AS
SELECT
    network AS channel,
    campaign_name AS campaign,
    CASE
        WHEN advertising_id IN ('', '000000') THEN NULL
        ELSE advertising_id
    END AS advertising_id,
    TIMESTAMP_SECONDS(reported_at) AS reported_ts,
    DATE(TIMESTAMP_SECONDS(reported_at), 'Europe/Warsaw') AS reported_date
FROM (
    SELECT DISTINCT *
    FROM `blix-marketing-analysis.raw.ad_network_downloads`
);

-- table stg_spend

-- Prepare advertising spend data

CREATE OR REPLACE TABLE `blix-marketing-analysis.staging.stg_spend` AS
SELECT
    day AS spend_date,
    channel,
    campaign,
    cost_pln
FROM `blix-marketing-analysis.raw.spend`;



-- Validate staging row counts

SELECT 'installs' AS table_name, COUNT(*) AS row_count
FROM `blix-marketing-analysis.staging.stg_installs`

UNION ALL

SELECT 'events', COUNT(*)
FROM `blix-marketing-analysis.staging.stg_events`

UNION ALL

SELECT 'ad_network_downloads', COUNT(*)
FROM `blix-marketing-analysis.staging.stg_ad_network_downloads`

UNION ALL

SELECT 'spend', COUNT(*)
FROM `blix-marketing-analysis.staging.stg_spend`;