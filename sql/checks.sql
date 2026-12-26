USE Complaints;

-- rows: 75,513
SELECT COUNT(*) AS row_count
FROM raw.complaints;

-- No duplicate complaint IDs
SELECT "Complaint ID"
FROM raw.complaints
GROUP BY "Complaint ID"
HAVING COUNT(*) > 1;

-- No date with wrong format
SELECT COUNT(*) AS wrong_date_format
FROM raw.complaints
WHERE TRY_CONVERT(date, "Date Received", 1) IS NULL 
	OR TRY_CONVERT(date, "Date Sumbited", 1) IS NULL;

-- 508 complaints received before submitted
SELECT COUNT(*) AS received_before_submitted
FROM raw.complaints
WHERE TRY_CONVERT(date, "Date Received", 1) < TRY_CONVERT(date, "Date Sumbited", 1);


