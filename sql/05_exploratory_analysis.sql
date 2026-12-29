-- Analyze monthly marketing performance

SELECT
    DATE_TRUNC(day, MONTH) AS month,
    channel,
    SUM(installs) AS installs,
    SUM(spend_pln) AS spend_pln,
    SUM(eligible_installs) AS eligible_installs,
    SUM(engaged_users) AS engaged_users,
    ROUND(SAFE_DIVIDE(SUM(spend_pln), SUM(paid_installs)), 2) AS cpi,
    ROUND(100 * SAFE_DIVIDE(SUM(engaged_users), SUM(eligible_installs)), 2)
        AS engagement_rate_pct,
    ROUND(SAFE_DIVIDE(SUM(eligible_spend_pln), SUM(paid_engaged_users)), 2)
        AS cost_per_engaged_user
FROM `blix-marketing-analysis.marts.daily_channel_performance`
GROUP BY month, channel
ORDER BY month, channel;

-- Compare individual advertising campaigns

SELECT
    channel,
    campaign,
    SUM(installs) AS installs,
    SUM(spend_pln) AS spend_pln,
    SUM(eligible_installs) AS eligible_installs,
    SUM(engaged_users) AS engaged_users,
    ROUND(SAFE_DIVIDE(SUM(spend_pln), SUM(installs)), 2) AS cpi,
    ROUND(100 * SAFE_DIVIDE(SUM(engaged_users), SUM(eligible_installs)), 2)
        AS engagement_rate_pct,
    ROUND(SAFE_DIVIDE(SUM(eligible_spend_pln), SUM(engaged_users)), 2)
        AS cost_per_engaged_user
FROM `blix-marketing-analysis.marts.daily_channel_performance`
WHERE channel != 'Organic'
GROUP BY channel, campaign
ORDER BY cost_per_engaged_user;

-- Investigate changes in Meta Ads performance

SELECT
    DATE_TRUNC(day, MONTH) AS month,
    campaign,
    SUM(eligible_installs) AS eligible_installs,
    SUM(engaged_users) AS engaged_users,
    ROUND(100 * SAFE_DIVIDE(SUM(engaged_users), SUM(eligible_installs)), 2)
        AS engagement_rate_pct
FROM `blix-marketing-analysis.marts.daily_channel_performance`
WHERE channel = 'Meta Ads'
GROUP BY month, campaign
ORDER BY month, campaign;

-- Compare engagement by operating system

SELECT
    channel,
    system,
    COUNT(*) AS eligible_installs,
    COUNTIF(is_engaged) AS engaged_users,
    ROUND(100 * SAFE_DIVIDE(COUNTIF(is_engaged), COUNT(*)), 2)
        AS engagement_rate_pct
FROM `blix-marketing-analysis.marts.user_engagement`
GROUP BY channel, system
ORDER BY channel, system;

-- Sensitivity analysis using a stricter engagement definition

SELECT
    channel,
    ROUND(
        SAFE_DIVIDE(SUM(eligible_spend_pln), SUM(engaged_users)), 2
    ) AS cost_per_engaged_user,

    ROUND(
        SAFE_DIVIDE(SUM(eligible_spend_pln), SUM(high_engagement_users)), 2
    ) AS cost_per_high_engagement_user

FROM `blix-marketing-analysis.marts.daily_channel_performance`
WHERE channel != 'Organic'
GROUP BY channel
ORDER BY cost_per_high_engagement_user;

-- Compare Meta Android Advantage with other Meta campaigns

SELECT
    DATE_TRUNC(day, MONTH) AS month,

    CASE
        WHEN campaign = 'META_AND_Advantage'
            THEN 'Android Advantage'
        ELSE 'Other Meta campaigns'
    END AS campaign_group,

    SUM(eligible_installs) AS eligible_installs,
    SUM(engaged_users) AS engaged_users,

    ROUND(
        100 * SAFE_DIVIDE(
            SUM(engaged_users),
            SUM(eligible_installs)
        ), 2
    ) AS engagement_rate_pct

FROM `blix-marketing-analysis.marts.daily_channel_performance`
WHERE channel = 'Meta Ads'
GROUP BY month, campaign_group
ORDER BY month, campaign_group;