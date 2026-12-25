# Bank of America | Did customers get advance notice?

Simulated case study · PostgreSQL · Checking and savings accounts · Mar 2024–Mar 2025

**20 of 368 closure narratives directly described a closure without warning.** The bank could start by checking those cases against its notice logs.

[SQL](./scripts/07_business_analysis.sql) · [Evidence](#internal-questions) · [Peer comparison](#industry-comparison) · [Video (4:28)](./Project%20documents/Developing-Banking-Complaint-Database.mp4)

<details>
<summary>Original stakeholder email</summary>

![Simulated email from James Henry, VP of Credit at Bank of America, asking the team to compare banks and investigate late, missed or confusing account notices](./images/business-problem.png)

The sample covers deposit accounts. It cannot establish how customers were notified of credit card rate or digital feature changes.

</details>

## Internal questions

Of 5,058 complaints, 2,533 included a narrative. The initial search flagged **108 (4.26%)** for review.

| Question | Result |
| --- | --- |
| Which product had the most flags? | Checking accounts, 89 of 108 |
| Where was the flag rate higher? | Closures, 39/368 (10.6%) vs. account management, 40/1,418 (2.8%) |
| How did the flag rate change? | 4.73% in Q2 2024 to 3.59% in Q4 |

**Why review 20 first?** The broad search also caught references to fees and freezes. A second check found 20 passages linking closure to missing notice, such as “my account had been closed without any prior notice.” The other 19 need context.

These are customer reports. Only bank records can show whether a notice was sent. If gaps emerge, test earlier notices where permitted and track complaints per 1,000 affected accounts.

<details>
<summary>How the second check works</summary>

[Query 9](./scripts/07_business_analysis.sql) looks for a closure term followed within 60 characters by wording such as “without notice” or “no warning,” without crossing a sentence break. It can miss reversed wording or longer descriptions. Both searches use published narratives, so neither estimates the rate among all customers.

</details>

<details>
<summary>Products, issues and quarterly trends</summary>

| Product | Flags | Share of all flags |
| --- | ---: | ---: |
| Checking | 89 | 82.4% |
| Other services | 10 | 9.3% |
| Savings | 6 | 5.6% |
| Certificates of deposit | 3 | 2.8% |

| Issue | Flags | Narratives | Flag rate |
| --- | ---: | ---: | ---: |
| Account management | 40 | 1,418 | 2.8% |
| Account closure | 39 | 368 | 10.6% |
| Low funds | 11 | 167 | 6.6% |
| Third-party charges | 11 | 332 | 3.3% |
| Account opening | 5 | 220 | 2.3% |
| Credit report use | 2 | 8 | 25.0% |

Only eight narratives covered credit report use.

| 2024 | Flags | Narratives | Flag rate |
| --- | ---: | ---: | ---: |
| Q2 | 34 | 719 | 4.73% |
| Q3 | 31 | 667 | 4.65% |
| Q4 | 24 | 669 | 3.59% |

</details>

<details>
<summary>Customer examples and recommended tests</summary>

| Complaint ID | Customer account (summarized) |
| --- | --- |
| 10834093 | Discovered the account had closed without warning. |
| 9694326 | Received no advance notice of a maintenance fee. |
| 10372092 | Reported a freeze without notice or explanation. |
| 11384086 | Fees began after the balance fell below a minimum. |
| 10933725 | Reported a closure without an explanation. |

| Priority | Action | Measure |
| --- | --- | --- |
| 1. Timing | Give earlier notice of planned closures and fees where allowed. | Complaints per 1,000 affected accounts |
| 2. Wording | Explain what changes, when and what to do. | Customer understanding |
| 3. Delivery | Test an extra opt-in alert. | Delivery rate |

</details>

## Industry comparison

Account closures as a share of complaints, March 25–29, 2024.

| Bank | Complaints | Closures | Closure share |
| --- | ---: | ---: | ---: |
| Bank of America | 94 | 11 | 11.7% |
| JPMorgan Chase | 119 | 28 | 23.5% |
| Wells Fargo | 90 | 12 | 13.3% |

Bank of America had the lowest closure share. Peer narratives were unavailable, so notice quality remains unknown.

## Data and methods

[Data sets](./data%20sets/) · [Project documents](./Project%20documents/) · [Scripts](./scripts/) · [Rerun the analysis](#rerun-the-analysis)

I removed 94 duplicates and used PostgreSQL to flag phrases like “without notice.” Each match needs review.

[CFPB complaints](https://www.consumerfinance.gov/data-research/consumer-complaints/search/) · [FDIC deposit rankings](https://banks.data.fdic.gov/bankfind-suite/SOD/summaryTables) · [FDIC BankFind](https://banks.data.fdic.gov/bankfind-suite/bankfind)

<details>
<summary>Project plan, pipeline and database design</summary>

![My plan was to define the issue, choose data, design the model, build and test the database, then analyze complaints with SQL.](./images/project-plan.svg)

![CFPB complaints, FDIC deposit rankings and BankFind records flow through bank matching and field checks into PostgreSQL for SQL analysis.](./images/data-pipeline.svg)

![Final eight-table PostgreSQL ERD](./Project%20documents/ERD/ERD%20Complaints_DB.webp)

[Logical model](./Project%20documents/ERD/Logical%20model.pdf) · [Physical model](./Project%20documents/ERD/Physical%20model.pdf) · [Data dictionary](./Project%20documents/Data%20dictionary/Data%20dictionary.xlsx) · [Preview](./Project%20documents/Data%20dictionary/Preview.png)

</details>

## Challenges

- **Ambiguous names:** 11 banks shared “Citizens Bank.” I left those matches unresolved.
- **Missing text:** Only 2,533 of 5,058 Bank of America complaints included narratives.

## Rerun the analysis

Sample dates: March 25, 2024–March 21, 2025.

<details>
<summary>My pgAdmin walkthrough · 3 screenshots</summary>

**1. Create the tables.** Run [01_create_tables.sql](./scripts/01_create_tables.sql) once in a fresh database. The [analysis script](./scripts/07_business_analysis.sql) uses only `banking_final.complaints`.

![Eight PostgreSQL tables with complaints highlighted](./images/pgadmin-tables.png)

**2. Import the [normalized CSVs](./data%20sets/Normalized%20datasets/)** with **Header** enabled. Start with `holding_companies`, then `bank_details`. Load `complaints` before `response` and `complaint_channel`.

![All eight imports marked Finished in pgAdmin](./images/pgadmin-imports.png)

**3. Run [02_verify.sql](./scripts/02_verify.sql).** 5,058 Bank of America records + 815 March records − 94 duplicates = **5,779 unique complaints**.

![pgAdmin validation results showing 5,779 unique complaints and both source counts](./images/pgadmin-validation.png)

</details>

<details>
<summary>Required columns and validation SQL</summary>

Use `in_original_json` for Bank of America and `in_march_csv` for the March 25–29, 2024 peer sample. Keep both flags on shared IDs.

Run scripts 03–06 for bank matching. In script 07, run queries 1–7 and 9 in one session. Query 8 runs independently. For new data, adjust dates, names and example IDs.

| PostgreSQL type | Columns |
| --- | --- |
| Integer or bigint | `complaint_id` (primary key) |
| Date | `date_received` |
| Text | `reported_company`, `product`, `sub_product`, `complaint_issue`, `narrative` |
| Boolean | `in_original_json`, `in_march_csv` |

```sql
SELECT COUNT(*) AS rows_loaded,
       COUNT(DISTINCT complaint_id) AS unique_ids,
       COUNT(*) FILTER (WHERE in_original_json) AS bank_sample,
       COUNT(*) FILTER (WHERE in_march_csv) AS peer_sample,
       COUNT(*) FILTER (
           WHERE in_original_json AND in_march_csv
       ) AS overlap
FROM banking_final.complaints;
```

</details>

## Supporting SQL

[All nine queries](./scripts/07_business_analysis.sql)

<details>
<summary>1. Screen Bank of America narratives for possible missed notices</summary>

```sql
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
```

</details>

<details>
<summary>2. Measure the share of narratives flagged</summary>

```sql
SELECT COUNT(*) AS complaints,
       COUNT(*) FILTER (WHERE has_text) AS narratives,
       COUNT(*) FILTER (WHERE flagged) AS flagged_count,
       ROUND(100.0 * COUNT(*) FILTER (WHERE flagged)
           / NULLIF(COUNT(*) FILTER (WHERE has_text), 0), 2)
           AS flagged_pct
FROM boa_review;
```

</details>

<details>
<summary>3. Calculate each product’s share of all flags</summary>

```sql
SELECT sub_product, COUNT(*) AS flagged_count,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)
           AS share_of_flags_pct
FROM boa_review
WHERE flagged
GROUP BY sub_product
ORDER BY flagged_count DESC;
```

</details>

<details>
<summary>4. Compare flag rates within each issue</summary>

```sql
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
```

</details>

<details>
<summary>5. Track quarterly rates across complete quarters</summary>

```sql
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
```

</details>

<details>
<summary>6. Review five customer accounts</summary>

```sql
SELECT complaint_id, date_received, sub_product,
       complaint_issue, narrative
FROM boa_review
WHERE flagged
  AND complaint_id IN (10834093, 9694326, 10372092,
                       11384086, 10933725)
ORDER BY complaint_issue, complaint_id;
```

</details>

<details>
<summary>7. Check for timing, delivery and wording clues</summary>

```sql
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
```

</details>

<details>
<summary>8. Compare account closures across three banks</summary>

```sql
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
```

</details>

<details>
<summary>9. Check closure wording against the broad screen</summary>

```sql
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
```

</details>
