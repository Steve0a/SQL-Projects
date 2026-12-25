-- =====================================================
-- PROJECT: Banking Customer Complaint Analysis Using SQL
-- DATABASE: ComplaintsDB
-- PURPOSE: Validate imported data and record counts
-- =====================================================


-- 1. TABLE RECORD VALIDATION
-- Compare imported records against expected record counts.

SELECT
    table_name,
    loaded,
    expected,
    CASE
        WHEN loaded = expected THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM (

    SELECT 'holding_companies' AS table_name,
           COUNT(*) AS loaded, 50 AS expected
    FROM banking_final.holding_companies

    UNION ALL

    SELECT 'bank_details', COUNT(*), 4478
    FROM banking_final.bank_details

    UNION ALL

    SELECT 'branch_details', COUNT(*), 4528
    FROM banking_final.branch_details

    UNION ALL

    SELECT 'financials', COUNT(*), 4528
    FROM banking_final.financials

    UNION ALL

    SELECT 'regulators', COUNT(*), 4478
    FROM banking_final.regulators

    UNION ALL

    SELECT 'complaints', COUNT(*), 5779
    FROM banking_final.complaints

    UNION ALL

    SELECT 'response', COUNT(*), 5779
    FROM banking_final.response

    UNION ALL

    SELECT 'complaint_channel', COUNT(*), 5779
    FROM banking_final.complaint_channel

) AS checks;


-- 2. COMPLAINT DATA COVERAGE
-- Validate complaint records and candidate bank matches.

SELECT
    COUNT(*) AS unique_complaints,

    COUNT(*) FILTER (
        WHERE in_original_json
    ) AS original_json,

    COUNT(*) FILTER (
        WHERE in_march_csv
    ) AS march_csv,

    COUNT(*) FILTER (
        WHERE in_march_csv
        AND candidate_bank_id IS NOT NULL
    ) AS march_candidate_matches

FROM banking_final.complaints;