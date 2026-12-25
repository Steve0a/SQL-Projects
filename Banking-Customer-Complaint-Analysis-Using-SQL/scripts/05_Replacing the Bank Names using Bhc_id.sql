-- Standardize bank names and match holding companies

CREATE OR REPLACE VIEW banking_final.bank_matching AS

SELECT
    c.*,

    UPPER(
        REGEXP_REPLACE(
            COALESCE(h.company_name, b.bank_name, c.reported_company),
            ',\s*THE\s*$',
            '',
            'i'
        )
    ) AS standardized_name,

    h.bhc_id

FROM banking_final.complaints c

LEFT JOIN banking_final.bank_details b
    ON c.candidate_bank_id = b.bank_id

LEFT JOIN banking_final.holding_companies h
    ON h.bhc_id = COALESCE(
        b.bhc_id,

        CASE UPPER(TRIM(c.reported_company))
            WHEN 'PNC BANK N.A.' THEN 1069778
            WHEN 'HUNTINGTON NATIONAL BANK, THE' THEN 1068191
            WHEN 'FIFTH THIRD FINANCIAL CORPORATION' THEN 1070345
            WHEN 'COMERICA' THEN 1199844
            WHEN 'CITIBANK, N.A.' THEN 1951350
            WHEN 'CITIBANK, NATIONAL ASSOCIATION' THEN 1951350
        END
    )

    OR (
        b.bank_id IS NULL
        AND UPPER(TRIM(c.reported_company))
            = UPPER(TRIM(h.company_name))
    )

WHERE c.in_march_csv;