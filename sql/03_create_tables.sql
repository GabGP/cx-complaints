USE Complaints;

-- DROP TABLES
DROP TABLE IF EXISTS fact_complaints;
DROP TABLE IF EXISTS dim_state;
DROP TABLE IF EXISTS dim_product;
DROP TABLE IF EXISTS dim_issue;
DROP TABLE IF EXISTS dim_date;

-- CREATE TABLES
CREATE TABLE dim_state (
	state_key INT IDENTITY(1, 1) PRIMARY KEY,
	state VARCHAR(50),
	state_name VARCHAR(50)
);

CREATE TABLE dim_product (
	product_key INT IDENTITY(1, 1) PRIMARY KEY,
	product VARCHAR(50),
	product_group VARCHAR(50)
);

CREATE TABLE dim_issue (
    issue_key INT IDENTITY(1, 1) PRIMARY KEY,
    issue VARCHAR(100),
    issue_group VARCHAR(50)
);

CREATE TABLE dim_date (
	date_key DATE PRIMARY KEY,
	year_number INT,
	month_number INT,
	month_name VARCHAR(20)
);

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
	answer_type VARCHAR(30),
	days_to_receive INT
);