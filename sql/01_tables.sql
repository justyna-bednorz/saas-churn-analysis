CREATE TABLE accounts (
	account_id      VARCHAR(30) NOT NULL PRIMARY KEY,
	account_name    VARCHAR(30) NOT NULL,
	industry        VARCHAR(30) NOT NULL,
	country         VARCHAR(30) NOT NULL,
	signup_date     DATE NOT NULL,
	referral_source VARCHAR(30) NOT NULL,
	plan_tier    	VARCHAR(20) NOT NULL,
	seats           INT NOT NULL,
	is_trial        BIT NOT NULL,
	churn_flag      BIT NOT NULL
);

CREATE TABLE subscriptions (
	subscription_id VARCHAR(50) NOT NULL PRIMARY KEY,
	account_id      VARCHAR(30) NOT NULL REFERENCES accounts(account_id),
	start_date      DATE NOT NULL,
	end_date        DATE,
	plan_tier	    VARCHAR(50) NOT NULL,
	seats			INT NOT NULL,
	mrr_amount		INT NOT NULL,
	arr_amount		INT NOT NULL,
	is_trial        BIT NOT NULL,
	upgrade_flag    BIT NOT NULL,
	downgrade_flag  BIT NOT NULL,
	churn_flag      BIT NOT NULL,
	billing_frequency VARCHAR(30) NOT NULL,
	auto_renew_flag BIT NOT NULL
);

CREATE TABLE feature_usage (
	usage_row_id	INT NOT NULL PRIMARY KEY IDENTITY(1,1),
	usage_id        VARCHAR(50) NOT NULL,
	subscription_id VARCHAR(50) NOT NULL REFERENCES subscriptions(subscription_id),
	usage_date      DATE,
	feature_name    VARCHAR(50),
	usage_count     INT,
	usage_duration_secs INT,
	error_count     INT,
	is_beta_feature BIT NOT NULL
);

CREATE TABLE churn_events (
	churn_event_id          VARCHAR(50) NOT NULL PRIMARY KEY,  
	account_id  			VARCHAR(30) NOT NULL REFERENCES accounts(account_id),
	churn_date				DATE, 
	reason_code				VARCHAR(30),
	refund_amount_usd		DECIMAL(10,2),
	preceding_upgrade_flag	BIT,
	preceding_downgrade_flag BIT,
	is_reactivation			BIT,
	feedback_text			VARCHAR(MAX)
);

CREATE TABLE support_tickets (
	ticket_id				VARCHAR(50) NOT NULL PRIMARY KEY,
	account_id				VARCHAR(30) NOT NULL REFERENCES accounts(account_id),
	submitted_at			DATE,
	closed_at				DATETIME,
	resolution_time_hours   FLOAT,
	priority				VARCHAR(30),
	first_response_time_minutes INT,
	satisfaction_score      FLOAT,
	escalation_flag			BIT
);