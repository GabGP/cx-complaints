USE Complaints;

-- FACT TABLE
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