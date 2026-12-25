-- Identify unmatched financial institutions

SELECT
    reported_company,
    COUNT(*) AS total_complaints
FROM banking_final.complaints
WHERE candidate_bank_id IS NULL
    AND in_march_csv = TRUE
GROUP BY reported_company
ORDER BY total_complaints DESC;