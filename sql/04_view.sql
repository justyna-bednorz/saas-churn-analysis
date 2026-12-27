CREATE VIEW account_summary AS
WITH subs AS (

SELECT 
	account_id,
	SUM(mrr_amount) AS sum_mrr,
	COUNT(subscription_id) AS subscription_count
FROM subscriptions
GROUP BY account_id
),

tickets AS (

SELECT
    account_id,
    COUNT(ticket_id) AS ticket_count,
    ROUND(AVG(resolution_time_hours),1) AS avg_resolution_hours,
    ROUND(AVG(satisfaction_score),2) AS avg_satisfaction,
    SUM(CAST(escalation_flag AS INT)) AS escalation_count
FROM support_tickets
GROUP BY account_id
),

usage AS (

SELECT
    c.account_id,
    COUNT(*) AS usage_events,
    SUM(b.usage_count) AS total_usage,
    SUM(b.error_count) AS total_errors
FROM feature_usage b
JOIN subscriptions c
ON b.subscription_id = c.subscription_id
GROUP BY c.account_id
)

SELECT
    a.country, 
    a.referral_source, 
    a.plan_tier, 
    a.seats, 
    a.is_trial, 
    a.signup_date,
    a.account_id,
    a.industry,
    a.churn_flag,
    s.subscription_count,
    s.sum_mrr,
    ISNULL(t.ticket_count,0) AS ticket_count,
    t.avg_resolution_hours,
    t.avg_satisfaction,
    ISNULL(t.escalation_count,0) AS escalation_count,
    ISNULL(u.usage_events,0) AS usage_events,
    ISNULL(u.total_usage,0) AS total_usage,
    ISNULL(u.total_errors,0) AS total_errors
FROM accounts a
LEFT JOIN subs s 
ON a.account_id = s.account_id
LEFT JOIN tickets t
ON a.account_id = t.account_id
LEFT JOIN usage u
ON a.account_id = u.account_id;

GO

SELECT
    COUNT(*)              AS accounts,
    SUM(ticket_count)     AS tickets,
    SUM(escalation_count) AS escalations,
    SUM(usage_events)     AS usage_events,
    SUM(sum_mrr)          AS total_mrr
FROM account_summary; 