USE Complaints;

-- DROP TABLES
DROP TABLE IF EXISTS fact_complaints;
DROP TABLE IF EXISTS dim_state;
DROP TABLE IF EXISTS dim_product;
DROP TABLE IF EXISTS dim_issue;
DROP TABLE IF EXISTS dim_date;

-- DIMENSION STATE
CREATE TABLE dim_state (
	state_key INT IDENTITY(1, 1) PRIMARY KEY,
	state VARCHAR(50)
);

INSERT INTO dim_state (state)
SELECT DISTINCT
	CASE
		WHEN State = '' THEN 'Unknown'
		ELSE State
	END AS state
FROM raw.complaints
ORDER BY state;

SELECT * FROM dim_state;

-- DIMENSION PRODUCT
CREATE TABLE dim_product (
	product_key INT IDENTITY(1, 1) PRIMARY KEY,
	product VARCHAR(50),
	product_group VARCHAR(50)
);

INSERT INTO dim_product (product, product_group)
SELECT DISTINCT 
	Product,
	CASE
		WHEN Product = 'Credit card' THEN 'Credit card or prepaid card'
		WHEN Product IN ('Bank account or service', 'Checking or savings account') THEN 'Bank account'
		ELSE Product
	END AS product_group
FROM raw.complaints
ORDER BY product_group;

SELECT * FROM dim_product;

-- DIMENSION ISSUE
CREATE TABLE dim_issue (
    issue_key INT IDENTITY(1, 1) PRIMARY KEY,
    issue VARCHAR(100),
    issue_group VARCHAR(50)
);

INSERT INTO dim_issue (issue, issue_group)
SELECT DISTINCT
    Issue,
    CASE
        WHEN Issue IN (
            'Attempts to collect debt not owed',
            'Cont''d attempts collect debt not owed',
            'Written notification about debt',
            'Disclosure verification of debt',
            'Collection debt dispute',
            'False statements or representation'
        ) THEN 'Debt dispute'
        WHEN Issue IN (
            'Communication tactics',
            'Took or threatened to take negative or legal action',
            'Taking/threatening an illegal action',
            'Threatened to contact someone or share information improperly',
            'Improper contact or sharing of info',
            'Collection practices'
        ) THEN 'Collector behavior'
        WHEN Issue IN (
            'Struggling to pay mortgage',
            'Struggling to pay your bill',
            'Struggling to pay your loan',
            'Struggling to repay your loan',
            'Can''t repay my loan',
            'Problems when you are unable to pay',
            'Delinquent account',
            'Forbearance / Workout plans',
            'Bankruptcy'
        ) THEN 'Struggling to pay'
        WHEN Issue IN (
            'Trouble during payment process',
            'Problem when making payments',
            'Payoff process',
            'Repaying your loan',
            'Managing the loan or lease',
            'Problems at the end of the loan or lease',
            'Dealing with my lender or servicer',
            'Dealing with your lender or servicer'
        ) THEN 'Payments and loan service'
        WHEN Issue IN (
            'Getting a credit card',
            'Credit determination',
            'Application processing delay',
            'Unsolicited issuance of credit card'
        ) THEN 'Getting or changing a card'
        WHEN Issue IN (
            'Opening an account',
            'Getting a loan',
            'Getting a loan or lease',
            'Applying for a mortgage or refinancing an existing mortgage',
            'Credit decision / Underwriting',
            'Closing on a mortgage',
            'Settlement process and costs'
        ) THEN 'Opening an account or loan'
        WHEN Issue IN (
            'Closing an account',
            'Closing your account',
            'Closing/Cancelling account',
            'Problem getting a card or closing an account'
        ) THEN 'Closing an account'
        WHEN Issue IN (
            'Managing an account',
            'Deposits and withdrawals',
            'Problem caused by your funds being low',
            'Problems caused by my funds being low',
            'Problem with a lender or other company charging your account',
            'Using a debit or ATM card'
        ) THEN 'Using a bank account'
        WHEN Issue IN (
            'Problem with a purchase shown on your statement',
            'Problem with a purchase or transfer',
            'Billing disputes',
            'Billing statement'
        ) THEN 'Purchases and billing'
        WHEN Issue IN (
            'Trouble using your card',
            'Trouble using the card',
            'Transaction issue',
            'Balance transfer',
            'Cash advance',
            'Convenience checks',
            'Credit line increase/decrease'
        ) THEN 'Using a card'
        WHEN Issue IN (
            'Fees or interest',
            'APR or interest rate',
            'Late fee',
            'Other fee',
            'Overlimit fee',
            'Balance transfer fee',
            'Cash advance fee',
            'Unexpected or other fees',
            'Problem with overdraft'
        ) THEN 'Fees and interest'
        WHEN Issue IN (
            'Credit reporting',
            'Incorrect information on your report',
            'Improper use of your report',
            'Problem with a credit reporting company''s investigation into an existing problem',
            'Problem with credit report or credit score',
            'Unable to get your credit report or credit score',
            'Credit monitoring or identity theft protection services',
            'Problem with fraud alerts or security freezes'
        ) THEN 'Credit report'
        WHEN Issue IN (
            'Identity theft / Fraud / Embezzlement'
        ) THEN 'Fraud'
        WHEN Issue IN (
            'Advertising',
            'Advertising and marketing'
        ) THEN 'Advertising'
        WHEN Issue IN (
            'Customer service / Customer relations'
        ) THEN 'Customer service'
        ELSE 'Other'
        -- Other: Credit card protection / Debt protection
        -- Other: Arbitration
        -- Other: Sale of account
        -- Other: Rewards
        -- Other: Privacy
    END AS issue_group
FROM raw.complaints
ORDER BY issue_group;

-- Expected: 88 issues, 16 groups
SELECT COUNT(*) AS issues, COUNT(DISTINCT issue_group) AS issue_groups
FROM dim_issue;

-- Read this one to check every issue
SELECT issue_group, issue
FROM dim_issue
ORDER BY issue_group, issue;

-- DIMENSION DATE
CREATE TABLE dim_date (
	date_key DATE PRIMARY KEY,
	year_number INT,
	month_number INT,
	month_name VARCHAR(20)
);

WITH days AS (
	SELECT DATEADD(DAY, value, CAST('2011-01-01' AS date)) AS full_date
	FROM GENERATE_SERIES(0, 3652)
)
INSERT INTO dim_date (date_key, year_number, month_number, month_name)
SELECT
	full_date,
	YEAR(full_date),
	MONTH(full_date),
	DATENAME(MONTH, full_date)
FROM days;

-- Expected: 3653 days, 2011-01-01 as first day and 2020-12-31 as last day
SELECT COUNT(*) AS days, MIN(date_key) AS first_day, MAX(date_key) AS last_day
FROM dim_date;

SELECT * FROM dim_date;

-- FACT TABLE

CREATE TABLE fact_complaints (
	complaint_id INT PRIMARY KEY,
	date_key DATE REFERENCES dim_date(date_key),
	product_key INT REFERENCES dim_product(product_key),
	issue_key INT REFERENCES dim_issue(issue_key),
	state_key INT REFERENCES dim_state(state_key),
	submitted_via VARCHAR(20),
	timely VARCHAR(3),
	disputed VARCHAR(3),
	company_response VARCHAR(50),
	days_to_receive INT
);

INSERT INTO fact_complaints (
    complaint_id, date_key, product_key, issue_key, state_key,
    submitted_via, timely, disputed, company_response, days_to_receive
)
SELECT c.[Complaint ID] AS complaint_id,
	TRY_CONVERT(date, c.[Date Sumbited], 1) AS date_key,
	p.product_key,
	i.issue_key,
	s.state_key,
	c.[Submitted via] AS submitted_via,
	c.[Timely response?] AS timely,
	c.[Consumer disputed?] AS disputed,
	c.[Company response to consumer] AS company_response,
	DATEDIFF(DAY, TRY_CONVERT(date, c.[Date Sumbited], 1), TRY_CONVERT(date, c.[Date Received], 1)) AS days_to_receive
FROM raw.complaints c
JOIN dim_product p ON c.Product = p.product
JOIN dim_issue i ON c.Issue = i.issue
JOIN dim_state s ON s.state = 
	CASE 
		WHEN c.State = '' THEN 'Unknown' 
		ELSE c.State
	END
ORDER BY complaint_id, date_key, product_key, issue_key, state_key;

-- Expected: 75513 complaints, 1469 late, 7363 disputed
SELECT
    COUNT(*) AS complaints,
    SUM(CASE WHEN timely = 'No' THEN 1 ELSE 0 END) AS late,
    SUM(CASE WHEN disputed = 'Yes' THEN 1 ELSE 0 END) AS disputed
FROM fact_complaints;
