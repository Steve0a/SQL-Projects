-- =====================================================
-- PROJECT: Banking Customer Complaint Analysis Using SQL
-- PURPOSE: Identify additional holding company matches
-- =====================================================


-- 1. MATCH PREVIOUSLY UNMATCHED COMPLAINTS
-- Compare reported companies with FDIC holding companies.

SELECT
    c.reported_company,
    h.company_name,
    h.bhc_id,
    COUNT(*) AS total_complaints

FROM banking_final.complaints AS c

INNER JOIN banking_final.holding_companies AS h
    ON UPPER(TRIM(c.reported_company)) =
       UPPER(TRIM(h.company_name))

WHERE c.candidate_bank_id IS NULL
    AND c.in_march_csv = TRUE

GROUP BY
    c.reported_company,
    h.company_name,
    h.bhc_id

ORDER BY total_complaints DESC;