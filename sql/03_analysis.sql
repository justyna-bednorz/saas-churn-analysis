-- RavenStack SaaS churn analysis
-- Churned customer: accounts.churn_flag = 1
-- Churn rate (%): churned accounts / all accounts * 100

-- Data preview
SELECT TOP 10 * FROM accounts;
SELECT TOP 10 * FROM subscriptions;
SELECT TOP 10 * FROM feature_usage;
SELECT TOP 10 * FROM churn_events;
SELECT TOP 10 * FROM support_tickets;

-- 1. Overall churn (accounts, churned accounts and churn rate)
SELECT
	COUNT(DISTINCT account_id) AS account_count,
	SUM(CAST(churn_flag AS INT)) AS churn,
	ROUND(SUM(CAST(churn_flag AS INT))*100.0/COUNT(DISTINCT account_id),1) AS churn_rate
FROM accounts;

-- 2. Churn rate by industry
SELECT
	industry,
	ROUND(SUM(CAST(churn_flag AS INT))*100.0/COUNT(DISTINCT account_id),1) AS churn_rate
FROM accounts
GROUP BY industry
ORDER BY churn_rate DESC;

-- 3. Churn rate by acquisition channel
SELECT
	referral_source,
	ROUND(SUM(CAST(churn_flag AS INT))*100.0/COUNT(DISTINCT account_id),1) AS churn_rate
FROM accounts
GROUP BY referral_source
ORDER BY churn_rate DESC;

-- 4. Churn rate by country (with number of accounts)
SELECT
	country,
	COUNT(*) AS account_count,
	ROUND(SUM(CAST(churn_flag AS INT))*100.0/COUNT(DISTINCT account_id),1) AS churn_rate
FROM accounts
GROUP BY country
ORDER BY churn_rate DESC;

-- 5. Churn rate by plan tier
SELECT
	plan_tier,
	ROUND(SUM(CAST(churn_flag AS INT))*100.0/COUNT(DISTINCT account_id),1) AS churn_rate
FROM accounts
GROUP BY plan_tier
ORDER BY churn_rate DESC;

-- 6. Churn rate: trial vs. paying accounts
SELECT
	is_trial,
	COUNT(*) AS account_count,
	ROUND(SUM(CAST(churn_flag AS INT))*100.0/COUNT(DISTINCT account_id),1) AS churn_rate
FROM accounts
GROUP BY is_trial
ORDER BY churn_rate DESC;

-- 7. Total MRR and MRR lost to churned subscriptions
SELECT
	SUM(mrr_amount) AS sum_mrr,
	SUM(CASE WHEN churn_flag = 1 THEN mrr_amount ELSE 0 END) AS lost_mrr,
	ROUND(SUM(CASE WHEN churn_flag = 1 THEN mrr_amount ELSE 0 END)*100.0/SUM(mrr_amount),1) AS lost_mrr_pct
FROM subscriptions;

-- 8. MRR lost by plan tier
SELECT
	plan_tier,
	SUM(CASE WHEN churn_flag = 1 THEN mrr_amount ELSE 0 END) AS lost_mrr
FROM subscriptions
GROUP BY plan_tier
ORDER BY lost_mrr DESC;

-- 9. Churn events by reason code
SELECT
	reason_code,
	COUNT(churn_event_id) AS churn_events_count
FROM churn_events
GROUP BY reason_code
ORDER BY churn_events_count DESC;

-- 10. Support experience (churned vs. retained accounts)
SELECT
	a.churn_flag,
	COUNT(*) AS ticket_count,
	ROUND(AVG(b.resolution_time_hours),1) AS avg_resolution_time,
	ROUND(AVG(b.satisfaction_score),2) AS avg_satisfaction_score
FROM accounts a
JOIN support_tickets b
ON a.account_id = b.account_id
GROUP BY a.churn_flag;

-- 11. Product usage (churned vs. retained accounts)
SELECT
	a.churn_flag,
	COUNT(DISTINCT a.account_id) AS unique_accounts,
	COUNT(*) AS usage_events,
	ROUND(AVG(c.usage_count*1.0),2) AS avg_usage_count,
	ROUND(AVG(c.error_count*1.0),2) AS avg_error_count
FROM accounts a
JOIN subscriptions b
ON a.account_id = b.account_id
JOIN feature_usage c
ON b.subscription_id = c.subscription_id
GROUP BY a.churn_flag;

-- 12. Data check
SELECT
	COUNT(DISTINCT a.account_id) AS accounts_without_event
FROM accounts a
LEFT JOIN churn_events b
ON a.account_id = b.account_id
WHERE a.churn_flag = 1 AND b.churn_event_id IS NULL;
