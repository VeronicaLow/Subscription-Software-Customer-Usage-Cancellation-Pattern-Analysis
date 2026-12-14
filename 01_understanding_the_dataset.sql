-- Customer Distribution by region and segment
SELECT 
    region, 
    segment, 
    count(*) AS total_accounts
FROM ACCOUNTS
GROUP BY region, segment
ORDER BY total_accounts DESC;

-- Number of active and cancelled subscriptions
SELECT 
    status, 
    COUNT(*) AS total_subscriptions
FROM subscriptions
GROUP BY status
ORDER BY total_subscriptions DESC;

-- Revenue by subscription plan
SELECT 
    p.plan_name,
    count(s.subscription_id) AS total_subscriptions,
    sum(s.mrr) AS total_recorded_mrr
FROM plans p
JOIN subscriptions s ON p.plan_id = s.plan_id
GROUP BY p.plan_name
ORDER BY total_recorded_mrr DESC;

-- The query above inlcudes both active and cancelled subscriptions.
-- This filters the for active subscriptions only.
SELECT 
    p.plan_name,
    count(s.subscription_id) AS total_active_subscriptions,
    sum(s.mrr) AS total_active_mrr
FROM plans p
JOIN subscriptions s ON p.plan_id = s.plan_id
WHERE s.status = 'active'
GROUP BY p.plan_name
ORDER BY total_active_mrr DESC;

-- Does the customer segment with the most accounts also generate the
-- most revenue? 
SELECT
    a.segment,
    COUNT(DISTINCT a.account_id) AS total_accounts,
    ROUND(SUM(s.mrr)::numeric, 2) AS total_mrr,
    ROUND((SUM(s.mrr) / COUNT(DISTINCT a.account_id))::numeric,2
    ) AS avg_mrr_per_acc
FROM accounts a 
JOIN subscriptions s ON a.account_id = s.account_id
WHERE s.status = 'active'
GROUP BY a.segment
ORDER BY avg_mrr_per_acc DESC;