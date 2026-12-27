-- Load CSV files into staging tables (all text), then copy them into typed tables

-- accounts
CREATE TABLE stg_accounts (
	account_id      VARCHAR(30),
	account_name    VARCHAR(30),
	industry        VARCHAR(30),
	country         VARCHAR(30),
	signup_date     VARCHAR(30),
	referral_source VARCHAR(30),
	plan_tier    	VARCHAR(20),
	seats           VARCHAR(30),
	is_trial        VARCHAR(30),
	churn_flag      VARCHAR(30)
);

BULK INSERT stg_accounts
FROM 'C:\Users\justy\Desktop\saas_churn_analysis\data\raw\ravenstack_accounts.csv'
WITH(
	FIRSTROW = 2,
	FIELDTERMINATOR = ',',
	FORMAT = 'CSV'
);

INSERT INTO accounts (account_id, account_name, industry, country, signup_date, referral_source, plan_tier, seats, is_trial, churn_flag)
SELECT account_id, account_name, industry, country, signup_date, referral_source, plan_tier, seats, is_trial, churn_flag
FROM stg_accounts;

SELECT COUNT(*) FROM stg_accounts;
SELECT COUNT(*) FROM accounts;


-- subscriptions
CREATE TABLE stg_subscriptions (
	subscription_id VARCHAR(50),
	account_id      VARCHAR(30),
	start_date      VARCHAR(30),
	end_date        VARCHAR(30),
	plan_tier	    VARCHAR(30),
	seats			VARCHAR(30),
	mrr_amount		VARCHAR(30),
	arr_amount		VARCHAR(30),
	is_trial        VARCHAR(30),
	upgrade_flag    VARCHAR(30),
	downgrade_flag  VARCHAR(30),
	churn_flag      VARCHAR(30),
	billing_frequency VARCHAR(30),
	auto_renew_flag VARCHAR(30)
);

BULK INSERT stg_subscriptions
FROM 'C:\Users\justy\Desktop\saas_churn_analysis\data\raw\ravenstack_subscriptions.csv'
WITH(
	FIRSTROW = 2,
	FIELDTERMINATOR = ',',
	FORMAT = 'CSV'
);

INSERT INTO subscriptions (subscription_id,account_id,start_date,end_date,plan_tier,seats,mrr_amount,arr_amount,is_trial,upgrade_flag, downgrade_flag,churn_flag,billing_frequency,auto_renew_flag)
SELECT subscription_id,account_id,start_date,end_date,plan_tier,seats,mrr_amount,arr_amount,is_trial,upgrade_flag, downgrade_flag,churn_flag,billing_frequency,auto_renew_flag
FROM stg_subscriptions;

SELECT COUNT(*) FROM stg_subscriptions;
SELECT COUNT(*) FROM subscriptions;

SELECT 
	COUNT (*) AS null_values
FROM subscriptions
WHERE end_date is null;

SELECT 
	COUNT (*) AS wrong_values
FROM subscriptions 
WHERE end_date = '1900-01-01';

-- feature_usage
CREATE TABLE stg_feature_usage (
	usage_id            VARCHAR(50),
    subscription_id     VARCHAR(50),
    usage_date          VARCHAR(30),
    feature_name        VARCHAR(50),
    usage_count         VARCHAR(30),
    usage_duration_secs VARCHAR(30),
    error_count         VARCHAR(30),
    is_beta_feature     VARCHAR(30)
);

BULK INSERT stg_feature_usage
FROM 'C:\Users\justy\Desktop\saas_churn_analysis\data\raw\ravenstack_feature_usage.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', FORMAT = 'CSV');

INSERT INTO feature_usage (usage_id, subscription_id, usage_date, feature_name, usage_count, usage_duration_secs, error_count, is_beta_feature)
SELECT  usage_id, subscription_id, usage_date, feature_name, usage_count, usage_duration_secs, error_count, is_beta_feature
FROM stg_feature_usage;


SELECT usage_id, COUNT(usage_id) as nr_usageid
FROM stg_feature_usage
GROUP BY usage_id
HAVING COUNT(usage_id) >=2;

SELECT *
FROM stg_feature_usage
WHERE usage_id = 'U-662254';


-- churn_events
CREATE TABLE stg_churn_events (
    churn_event_id            VARCHAR(50),
    account_id                VARCHAR(30),
    churn_date                VARCHAR(30),
    reason_code               VARCHAR(30),
    refund_amount_usd         VARCHAR(30),
    preceding_upgrade_flag    VARCHAR(30),
    preceding_downgrade_flag  VARCHAR(30),
    is_reactivation           VARCHAR(30),
    feedback_text             VARCHAR(MAX)
);

BULK INSERT stg_churn_events
FROM 'C:\Users\justy\Desktop\saas_churn_analysis\data\raw\ravenstack_churn_events.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', FORMAT = 'CSV');

INSERT INTO churn_events (churn_event_id, account_id, churn_date, reason_code, refund_amount_usd, preceding_upgrade_flag, preceding_downgrade_flag, is_reactivation, feedback_text)
SELECT churn_event_id, account_id, churn_date, reason_code, refund_amount_usd, preceding_upgrade_flag, preceding_downgrade_flag, is_reactivation, feedback_text
FROM stg_churn_events;

-- support_tickets 
CREATE TABLE stg_support_tickets (
    ticket_id                   VARCHAR(50),
    account_id                  VARCHAR(30),
    submitted_at                VARCHAR(30),
    closed_at                   VARCHAR(30),
    resolution_time_hours       VARCHAR(30),
    priority                    VARCHAR(30),
    first_response_time_minutes VARCHAR(30),
    satisfaction_score          VARCHAR(30),
    escalation_flag             VARCHAR(30)
);

BULK INSERT stg_support_tickets
FROM 'C:\Users\justy\Desktop\saas_churn_analysis\data\raw\ravenstack_support_tickets.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', FORMAT = 'CSV');

INSERT INTO support_tickets (ticket_id, account_id, submitted_at, closed_at, resolution_time_hours, priority, first_response_time_minutes, satisfaction_score, escalation_flag)
SELECT ticket_id, account_id, submitted_at, closed_at, resolution_time_hours, priority, first_response_time_minutes, satisfaction_score, escalation_flag
FROM stg_support_tickets;


SELECT 'accounts' AS table_name, COUNT(*) AS row_count FROM accounts
UNION ALL SELECT 'subscriptions', COUNT(*) FROM subscriptions
UNION ALL SELECT 'feature_usage', COUNT(*) FROM feature_usage
UNION ALL SELECT 'churn_events', COUNT(*) FROM churn_events
UNION ALL SELECT 'support_tickets', COUNT(*) FROM support_tickets;

SELECT COUNT(*) AS closed_at_1900 FROM support_tickets WHERE closed_at < '1901-01-01';
SELECT COUNT(*) AS churn_date_1900 FROM churn_events WHERE churn_date < '1901-01-01';

-- Remove staging tables
DROP TABLE IF EXISTS stg_accounts;
DROP TABLE IF EXISTS stg_subscriptions;
DROP TABLE IF EXISTS stg_feature_usage;
DROP TABLE IF EXISTS stg_churn_events;
DROP TABLE IF EXISTS stg_support_tickets;