-- Which subscription plans are most commonly used by each 
-- customer segment?
SELECT
    a.segment,
    p.plan_name,
    COUNT(*) AS active_subscriptions,
    ROUND(COUNT(*) *100.0 / SUM(COUNT(*)) OVER (PARTITION BY a.segment), 2) AS percentage_of_segment
FROM accounts a
JOIN subscriptions s ON s.account_id = a.account_id
JOIN plans p ON p.plan_id = s.plan_id
WHERE s.status = 'active'
GROUP BY a.segment, p.plan_name
ORDER BY a.segment, percentage_of_segment DESC;

-- Which customer segment and subscription plans have the 
--highest cancellation rate?
SELECT
    a.segment,
    p.plan_name,
    COUNT(s.subscription_id) AS total_subscriptions,
    COUNT(CASE WHEN s.status = 'cancelled' THEN 1 END) AS total_cancelled_subscriptions,
    ROUND(COUNT(CASE WHEN s.status = 'cancelled' THEN 1 END) * 100.0 / COUNT(s.subscription_id), 2) AS cancellation_rate
FROM accounts a
JOIN subscriptions s ON a.account_id = s.account_id
JOIN plans p ON s.plan_id = p.plan_id
GROUP BY a.segment, p.plan_name
ORDER BY cancellation_rate DESC;

-- How do seat utilisation and average MRR per occupied seat differ 
-- across customer segments and subscription plans?
SELECT 
    a.segment,
    p.plan_name,
    p.monthly_price,
    ROUND(AVG(s.seats),0) AS avg_seats_used,
    ROUND(AVG(s.seats) * 100.0/p.included_seats,2) AS percentage_seats_used,
    ROUND(CAST(AVG(s.mrr/s.seats) AS numeric),2) AS avg_mrr_per_actual_seat
FROM accounts a
JOIN subscriptions s ON a.account_id = s.account_id
JOIN plans p ON s.plan_id = p.plan_id
WHERE s.status = 'active' 
GROUP BY a.segment, p.plan_name, p.monthly_price, p.included_seats
ORDER BY avg_mrr_per_actual_seat DESC;

-- Do cancelled subscriptions have different seat utilisation patterns
-- from active subscriptions within the same customer segment and plan?
SELECT
    a.segment,
    s.status,
    p.plan_name,
    count(s.subscription_id) as subscription_count,
    ROUND(AVG(s.seats),0) AS avg_seats_used,
    ROUND(AVG(s.seats) * 100.0/p.included_seats,2) AS percentage_seats_used
FROM accounts a
JOIN subscriptions s ON a.account_id = s.account_id
JOIN plans p ON s.plan_id = p.plan_id
GROUP BY a.segment, s.status, p.plan_name, p.included_seats
ORDER BY a.segment, p.plan_name, s.status;

-- How long do customers typically remain subscribed before cancelling?
SELECT 
    a.segment,
    p.plan_name,
    ROUND(AVG(CAST (s.ended_at as date) - CAST (s.started_at as date)),0) as avg_subscription_duration,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY CAST (s.ended_at as date) - CAST (s.started_at as date))AS median_subscription_duration,
    COUNT(*) AS num_of_cancellations
FROM plans p
JOIN subscriptions s ON p.plan_id = s.plan_id
JOIN accounts a ON s.account_id = a.account_id
WHERE s.status = 'cancelled'
group BY a.segment, p.plan_name;

-- Do customers who cancel their subscriptions have different payment
-- behaviours compared with customers who remain subscribed?
WITH failed_payments AS (
SELECT
    s.subscription_id,
    s.status,
    COALESCE(BOOL_OR(pm.payment_status = 'failed'), FALSE) AS has_failed_payment
from subscriptions s
LEFT JOIN invoices i ON s.subscription_id = i.subscription_id
LEFT JOIN payments pm ON  i.invoice_id = pm.invoice_id
GROUP BY s.subscription_id, s.status
)

SELECT
   s.status,
   COUNT(s.subscription_id) as total_subscriptions,
    COUNT(CASE WHEN fp.has_failed_payment = TRUE THEN 1 END) as subscriptions_with_failed_payments,
    ROUND(COUNT(CASE WHEN fp.has_failed_payment = TRUE THEN 1 END)*100.0/COUNT(s.subscription_id),2) as percentage_failed
from subscriptions s
LEFT JOIN failed_payments fp ON s.subscription_id = fp.subscription_id
GROUP BY s.status;

-- Do active subscriptions generate more invoices on average than 
-- cancelled subscriptions?
WITH subscription_invoices AS (
SELECT
    s.subscription_id,
    s.status,
    count(i.invoice_id) as total_invoices
from subscriptions s
LEFT JOIN invoices i ON i.subscription_id = s.subscription_id
GROUP BY s.subscription_id, s.status
)

SELECT
    status,
    COUNT(*) AS total_subscriptions,
    SUM(total_invoices) as total_invoices,
    ROUND(avg(total_invoices),2) as avg_invoices_per_subscription
from subscription_invoices
GROUP BY status;

-- Percentage of invoices that experienced at least one failed 
-- payment attempt
WITH invoice_failed As(
SELECT
    i.invoice_id,
    i.subscription_id,
    COALESCE(BOOL_OR(pm.payment_status = 'failed'), FALSE) AS has_failed_payment
from invoices i
LEFT JOIN payments pm ON  i.invoice_id = pm.invoice_id
GROUP BY i.invoice_id, i.subscription_id
ORDER BY i.invoice_id
)

SELECT
    s.status,
    COUNT(ivf.invoice_id) as total_invoices,
    COUNT(case when ivf.has_failed_payment = TRUE then 1 end) as invoices_with_failed_payments, 
    ROUND(COUNT(case when ivf.has_failed_payment = TRUE then 1 end)*100.0/COUNT(ivf.invoice_id),2) AS percentage_failed_invoice
from invoice_failed ivf
JOIN subscriptions s on s.subscription_id = ivf.subscription_id
GROUP BY status;