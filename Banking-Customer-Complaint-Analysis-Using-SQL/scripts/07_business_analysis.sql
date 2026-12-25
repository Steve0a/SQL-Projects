-- Bank of America complaint analysis | PostgreSQL
-- Requires banking_final.complaints. Run in one session.
-- The peer comparison uses only the March sample.
-- Review keyword matches before treating them as missed notices.

-- 1. Screen Bank of America narratives for possible missed notices
CREATE OR REPLACE TEMP VIEW boa_review AS
SELECT complaint_id, date_received, sub_product,
       complaint_issue, narrative,
       NULLIF(TRIM(narrative), '') IS NOT NULL AS has_text,
       COALESCE(narrative, '') ~* (
           '\m(without (any |prior |a |advance )*' ||
           '(notice|notification|warning|notifying)|' ||
           'never (received (a |any )?' ||
           '(notice|notification|warning)|notified|informed)|' ||
           'no (prior |advance )?(notice|notification|warning)|' ||
           '(not|wasn.t|weren.t) (notified|informed))\M'
       ) AS flagged
FROM banking_final.complaints
WHERE in_original_json
  AND reported_company =
      'BANK OF AMERICA, NATIONAL ASSOCIATION'
  AND product = 'Checking or savings account';

-- 2. Measure the share of narratives flagged
SELECT COUNT(*) AS complaints,
       COUNT(*) FILTER (WHERE has_text) AS narratives,
       COUNT(*) FILTER (WHERE flagged) AS flagged_count,
       ROUND(100.0 * COUNT(*) FILTER (WHERE flagged)
           / NULLIF(COUNT(*) FILTER (WHERE has_text), 0), 2)
           AS flagged_pct
FROM boa_review;

-- 3. Calculate each product’s share of all flags
SELECT sub_product, COUNT(*) AS flagged_count,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)
           AS share_of_flags_pct
FROM boa_review
WHERE flagged
GROUP BY sub_product
ORDER BY flagged_count DESC;

-- 4. Compare flag rates within each issue
SELECT complaint_issue,
       COUNT(*) AS complaints,
       COUNT(*) FILTER (WHERE has_text) AS narratives,
       COUNT(*) FILTER (WHERE flagged) AS flagged_count,
       ROUND(100.0 * COUNT(*) FILTER (WHERE flagged)
           / NULLIF(COUNT(*) FILTER (WHERE has_text), 0), 2)
           AS flagged_pct
FROM boa_review
GROUP BY complaint_issue
HAVING COUNT(*) FILTER (WHERE flagged) > 0
ORDER BY flagged_count DESC, complaint_issue;

-- 5. Track quarterly rates across complete quarters
SELECT DATE_TRUNC('quarter', date_received)::date AS quarter_start,
       COUNT(*) AS complaints,
       COUNT(*) FILTER (WHERE has_text) AS narratives,
       COUNT(*) FILTER (WHERE flagged) AS flagged_count,
       ROUND(100.0 * COUNT(*) FILTER (WHERE flagged)
           / NULLIF(COUNT(*) FILTER (WHERE has_text), 0), 2)
           AS flagged_pct
FROM boa_review
WHERE date_received >= DATE '2024-04-01'
  AND date_received < DATE '2025-01-01'
GROUP BY quarter_start
ORDER BY quarter_start;

-- 6. Review five customer accounts
SELECT complaint_id, date_received, sub_product,
       complaint_issue, narrative
FROM boa_review
WHERE flagged
  AND complaint_id IN (10834093, 9694326, 10372092,
                       11384086, 10933725)
ORDER BY complaint_issue, complaint_id;

-- 7. Check for timing, delivery and wording clues
SELECT COUNT(*) AS flagged_count,
       COUNT(*) FILTER (
           WHERE narrative ~* 'prior|advance|too late|after the fact'
       ) AS timing_clues,
       COUNT(*) FILTER (
           WHERE narrative ~* 'email|e-mail|mail|letter|text message|app alert'
       ) AS delivery_clues,
       COUNT(*) FILTER (
           WHERE narrative ~* 'unclear|confus|understand|expla(in|nation)'
       ) AS wording_clues
FROM boa_review
WHERE flagged;

-- 8. Compare account closures across three banks
SELECT reported_company,
       COUNT(*) AS complaints,
       COUNT(*) FILTER (
           WHERE complaint_issue = 'Closing an account'
       ) AS closures,
       ROUND(100.0 * COUNT(*) FILTER (
           WHERE complaint_issue = 'Closing an account'
       ) / COUNT(*), 2) AS closure_pct
FROM banking_final.complaints
WHERE in_march_csv
  AND date_received BETWEEN DATE '2024-03-25'
                        AND DATE '2024-03-29'
  AND reported_company IN (
      'BANK OF AMERICA, NATIONAL ASSOCIATION',
      'JPMORGAN CHASE & CO.',
      'WELLS FARGO & COMPANY'
  )
GROUP BY reported_company
ORDER BY complaints DESC;

-- 9. Check closure wording after running query 1 in this session.
WITH closure_review AS (
    SELECT complaint_id,
           narrative ~* (
               '\m(closed|closure|closing|canceled|terminated)\M' ||
               '[^.!?]{0,60}\m(without|no) (any |prior |advance )*' ||
               '(notice|notification|warning|notifying)\M'
           ) AS direct_match
    FROM boa_review
    WHERE flagged AND complaint_issue = 'Closing an account'
)
SELECT COUNT(*) AS broad_flags,
       COUNT(*) FILTER (WHERE direct_match) AS direct_matches,
       COUNT(*) FILTER (WHERE NOT direct_match) AS needs_context
FROM closure_review;
