# Banking Customer Complaint Analysis Using SQL

## Business problem

![Simulated email from James Henry, VP of Credit at Bank of America, asking the team to compare banks and investigate late, missed or confusing account notices](./images/business-problem.png)

## Executive summary

**Where should Bank of America improve customer notices first?**

Start with **account closures**. Possible missed notices appeared in **10.6%** of closure narratives versus **2.8%** of account management narratives.

| Business question | Finding |
| --- | --- |
| How common were missed notice reports? | 108 of 2,533 narratives (4.26%) matched the search. Each needs review. |
| Which product stood out? | Checking accounts generated 89 of 108 flags (82.4%). |
| How did the rate change? | It fell from 4.73% in Q2 2024 to 3.59% in Q4. |
| How did peers compare? | Closures made up 11.7% of Bank of America complaints, 13.3% at Wells Fargo and 23.5% at JPMorgan Chase during March 25–29, 2024. |

**Recommendation:** Review the 39 flagged closure complaints, then test earlier notices for planned closures where permitted. Track complaints per 1,000 affected accounts.

[Internal findings](#internal-questions) · [Industry comparison](#industry-comparison) · [Methods](#data-and-methods) · [Challenges](#challenges) · [Rerun the analysis](#rerun-the-analysis) · [PostgreSQL code](./04_business_analysis.sql)

## Internal questions

### How often did customers report a possible missed notice?

Of 5,058 Bank of America complaints, 2,533 included a customer narrative. **108 of those narratives (4.26%)** contained phrases such as “without notice” or “never notified.” A match can also come from quoted policy language.

The sample covers checking and savings products from March 25, 2024 through March 21, 2025. It cannot answer the email’s broader questions about credit card rates or digital feature changes.

### Which products accounted for the most flags?

| Product | Flags | Share of all flags |
| --- | ---: | ---: |
| Checking | 89 | 82.4% |
| Other services | 10 | 9.3% |
| Savings | 6 | 5.6% |
| Certificates of deposit | 3 | 2.8% |

### Which issues had the highest flag rates?

| Issue | Flags | Narratives | Flag rate |
| --- | ---: | ---: | ---: |
| Account management | 40 | 1,418 | 2.8% |
| Account closure | 39 | 368 | 10.6% |
| Low funds | 11 | 167 | 6.6% |
| Third-party charges | 11 | 332 | 3.3% |
| Account opening | 5 | 220 | 2.3% |
| Credit report use | 2 | 8 | 25.0% |

Account management and closures had similar flag counts, but closures had far fewer narratives. The credit report category had only eight narratives, too few for a reliable comparison.

### Did the rate change?

| 2024 | Flags | Narratives | Flag rate |
| --- | ---: | ---: | ---: |
| Q2 | 34 | 719 | 4.73% |
| Q3 | 31 | 667 | 4.65% |
| Q4 | 24 | 669 | 3.59% |

The rate fell **1.14 percentage points** from Q2 to Q4. Too few complaints included narratives in early 2025 to tell whether the decline continued.

### What did customers say they missed?

| Complaint ID | Customer account (summarized) |
| --- | --- |
| 10834093 | Discovered the account had closed without warning. |
| 9694326 | Received no advance notice of a maintenance fee. |
| 10372092 | Reported a freeze without notice or explanation. |
| 11384086 | Fees began after the balance fell below a minimum. |
| 10933725 | Reported a closure without an explanation. |

### What should the bank test first?

| Priority | Action | Measure |
| --- | --- | --- |
| 1. Timing | Give earlier notice of planned closures and fees where allowed. | Complaints per 1,000 affected accounts |
| 2. Wording | Explain what changes, when and what to do. | Customer understanding |
| 3. Delivery | Test an extra opt-in alert. | Delivery rate |

Test one change at a time against the current process. A complaint’s submission channel tells us how the customer contacted the CFPB, not how the bank delivered a notice.

## Industry comparison

### How did Bank of America compare with peers?

I compared the same five days for all three banks, March 25–29, 2024. The last column shows the share of each bank’s complaints about account closures.

| Bank | Complaints | Closures | Closure share |
| --- | ---: | ---: | ---: |
| Bank of America | 94 | 11 | 11.7% |
| JPMorgan Chase | 119 | 28 | 23.5% |
| Wells Fargo | 90 | 12 | 13.3% |

Bank of America had the lowest closure share in this sample. Without peer narratives or customer counts, we can’t compare notice quality or complaint rates per customer.

## Data and methods

<details>
<summary>Project plan, data sources and database design</summary>

![My plan was to define the issue, choose data, design the model, build and test the database, then analyze complaints with SQL.](./images/project-plan.svg)

| Source | Use |
| --- | --- |
| [CFPB complaints](https://www.consumerfinance.gov/data-research/consumer-complaints/search/) | Screen customer narratives and compare complaint categories. |
| [FDIC deposit rankings](https://banks.data.fdic.gov/bankfind-suite/SOD/summaryTables) | Identify the 50 largest banking groups by deposits. |
| [FDIC BankFind](https://banks.data.fdic.gov/bankfind-suite/bankfind) | Check bank names and certificate numbers. |

I combined 5,058 Bank of America records with 815 March records. The samples shared 94 complaint IDs, leaving 5,779 unique complaints. I kept both source flags so each analysis uses the right reporting period.

![CFPB complaints, FDIC deposit rankings and BankFind records flow through bank matching and field checks into PostgreSQL for SQL analysis.](./images/data-pipeline.svg)

### Initial database design

![Initial entity relationship diagram linking banks to branches, financial records, regulators and complaints, and each complaint to its response](./images/banking-erd.webp)

</details>

## Challenges

| Challenge | How I handled it |
| --- | --- |
| The two samples shared 94 complaints. | I kept one row per complaint ID and marked both sources. |
| Different banks shared the same name. | I left ambiguous matches unresolved. Eleven institutions used “Citizens Bank.” |
| A customer might quote a policy that says “without notice.” | I counted keyword matches as leads for review. They cannot confirm a missed notice. |
| Peer complaints lacked customer narratives. | I compared closure shares over the same five days. The data cannot tell us which bank communicated better. |

## Rerun the analysis

The repository includes the analysis SQL. You’ll need your own [CFPB complaint data](https://www.consumerfinance.gov/data-research/consumer-complaints/search/) and a PostgreSQL table. New downloads may differ from the original sample.

1. **Use the same scope.** Select checking and savings complaints. Use March 25, 2024–March 21, 2025 for Bank of America and March 25–29, 2024 for the multi-company sample.
2. **Prepare `banking_final.complaints`.** Keep one row per `complaint_id`. Set `in_original_json` for the Bank of America sample and `in_march_csv` for the five-day sample. An overlapping record gets both flags. Keep its narrative.
3. **Check the import.** In pgAdmin, enable **Header** for CSVs with column names. The original samples produced 5,779 unique IDs (5,058 + 815 − 94).
4. **Run the [SQL script](./04_business_analysis.sql)** in one session. Query 1 creates a temporary view. If you reconnect, run it again before queries 2–7. Query 8 runs independently.
5. **Adapt the filters.** For a new sample, check company names in queries 1 and 8, dates in queries 5 and 8, and example IDs in query 6. Review flagged text before drawing conclusions.

<details>
<summary>Required columns and sample checks</summary>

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

[Open the full PostgreSQL script](./04_business_analysis.sql). Run the first query in the same session as the other internal queries. It creates a temporary view. The peer comparison runs independently.

**Required table:** `banking_final.complaints` with complaint IDs, dates, reported companies, product and issue fields, narratives and the two sample flags.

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
