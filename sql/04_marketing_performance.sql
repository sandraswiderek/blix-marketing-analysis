-- Calculate daily marketing performance

CREATE OR REPLACE TABLE
    `blix-marketing-analysis.marts.daily_channel_performance` AS

WITH installs_daily AS (
    SELECT
        install_date AS day,
        channel,
        COALESCE(campaign, 'No campaign') AS campaign,
        COUNT(*) AS installs
    FROM `blix-marketing-analysis.staging.stg_installs`
    GROUP BY 1, 2, 3
),

engagement_daily AS (
    SELECT
        install_date AS day,
        channel,
        COALESCE(campaign, 'No campaign') AS campaign,
        COUNT(*) AS eligible_installs,
        COUNTIF(is_engaged) AS engaged_users,
        COUNTIF(onboarding_completed) AS onboarding_users,
        COUNTIF(searches > 0) AS search_users,
        COUNTIF(content_views > 0) AS content_view_users,
        COUNTIF(content_views >= 3) AS high_engagement_users,
        SUM(content_views) AS total_content_views,
        SUM(searches) AS total_searches
    FROM `blix-marketing-analysis.marts.user_engagement`
    GROUP BY 1, 2, 3
),

spend_daily AS (
    SELECT
        spend_date AS day,
        channel,
        campaign,
        SUM(cost_pln) AS spend_pln
    FROM `blix-marketing-analysis.staging.stg_spend`
    GROUP BY 1, 2, 3
)

SELECT
    day,
    channel,
    campaign,
    COALESCE(i.installs, 0) AS installs,
    COALESCE(e.eligible_installs, 0) AS eligible_installs,
    COALESCE(e.engaged_users, 0) AS engaged_users,
    COALESCE(e.onboarding_users, 0) AS onboarding_users,
    COALESCE(e.search_users, 0) AS search_users,
    COALESCE(e.content_view_users, 0) AS content_view_users,
    COALESCE(e.high_engagement_users, 0) AS high_engagement_users,
    COALESCE(e.total_content_views, 0) AS total_content_views,
    COALESCE(e.total_searches, 0) AS total_searches,
    s.spend_pln,

    CASE
        WHEN day <= DATE '2026-11-23' THEN s.spend_pln
    END AS eligible_spend_pln,

    CASE
        WHEN channel != 'Organic' THEN COALESCE(i.installs, 0)
        ELSE 0
    END AS paid_installs,

    CASE
        WHEN channel != 'Organic' THEN COALESCE(e.engaged_users, 0)
        ELSE 0
    END AS paid_engaged_users

FROM installs_daily i
FULL OUTER JOIN spend_daily s USING (day, channel, campaign)
LEFT JOIN engagement_daily e USING (day, channel, campaign);



-- Compare marketing channel efficiency

SELECT
    channel,
    SUM(installs) AS installs,
    SUM(spend_pln) AS spend_pln,
    SUM(eligible_installs) AS eligible_installs,
    SUM(engaged_users) AS engaged_users,

    ROUND(
        SAFE_DIVIDE(SUM(spend_pln), SUM(paid_installs)), 2
    ) AS cpi,

    ROUND(
        100 * SAFE_DIVIDE(SUM(engaged_users), SUM(eligible_installs)), 2
    ) AS engagement_rate_pct,

    ROUND(
        SAFE_DIVIDE(SUM(eligible_spend_pln), SUM(paid_engaged_users)), 2
    ) AS cost_per_engaged_user

FROM `blix-marketing-analysis.marts.daily_channel_performance`
GROUP BY channel
ORDER BY cost_per_engaged_user;

-- Validate aggregated marketing data

SELECT
    COUNT(*) AS total_rows,
    SUM(installs) AS total_installs,
    SUM(spend_pln) AS total_spend,
    SUM(eligible_spend_pln) AS eligible_spend,
    SUM(eligible_installs) AS total_eligible_installs,
    SUM(engaged_users) AS total_engaged_users
FROM `blix-marketing-analysis.marts.daily_channel_performance`;

-- Calculate overall paid marketing KPIs

SELECT
    SUM(spend_pln) AS total_spend,
    SUM(paid_installs) AS total_paid_installs,

    ROUND(
        SAFE_DIVIDE(SUM(spend_pln), SUM(paid_installs)), 2
    ) AS cpi,

    SUM(paid_engaged_users) AS engaged_users,

    ROUND(
        100 * SAFE_DIVIDE(
            SUM(paid_engaged_users),
            SUM(eligible_installs)
        ), 2
    ) AS engagement_rate_pct,

    ROUND(
        SAFE_DIVIDE(
            SUM(eligible_spend_pln),
            SUM(paid_engaged_users)
        ), 2
    ) AS cpeu

FROM `blix-marketing-analysis.marts.daily_channel_performance`
WHERE channel != 'Organic';