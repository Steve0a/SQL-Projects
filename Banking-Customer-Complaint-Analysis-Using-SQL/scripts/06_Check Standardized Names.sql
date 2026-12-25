SELECT
    standardized_name,
    COUNT(*) AS total_complaints
FROM banking_final.bank_matching
GROUP BY standardized_name
ORDER BY total_complaints DESC;