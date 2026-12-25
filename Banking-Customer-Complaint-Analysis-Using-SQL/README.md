# Banking Customer Complaint Analysis Using SQL

## The email that started the investigation

A customer opens their statement and sees a new fee. **Why is this the first they’re hearing about it?**

In this simulated Bank of America case study, the VP of Credit sends my team the following request.

![Simulated email from James Henry, VP of Credit at Bank of America, asking the team to compare banks and investigate late, missed or confusing account notices](./images/business-problem.png)

## My project plan

Before writing SQL, I sketched a plan to test James’s assumptions against what customers reported.

![My plan was to define the issue, choose data, design the model, build and test the database, then analyze complaints with SQL.](./images/project-plan.svg)

## Datasets Used

| Dataset | Why I chose it | Source |
| --- | --- | --- |
| Year-end consumer complaints | Identify what customers say they missed or misunderstood about account changes. | [CFPB complaint database](https://www.consumerfinance.gov/data-research/consumer-complaints/search/) |
| Top 50 banks by deposits | Select the banks to compare based on total deposits. | [FDIC deposit rankings](https://banks.data.fdic.gov/bankfind-suite/SOD/summaryTables) |
| Bank names and locations | Match complaints to the right bank when names differ across sources. | [FDIC BankFind](https://banks.data.fdic.gov/bankfind-suite/bankfind) |

## How the data fits together

![CFPB complaints, FDIC deposit rankings and BankFind records flow through bank matching and field checks into PostgreSQL for SQL analysis.](./images/data-pipeline.svg)

## Methods and skills

- **Database design** — Organized banks, products, complaints and responses into related tables in PostgreSQL.
- **SQL** — Wrote queries to count common issues and match complaint submission channels with bank responses.

### Initial database design (ERD)

I used the bank ID to connect each complaint to a bank and the complaint ID to link it to the bank’s response. I added complaint channels in a later version.

![Initial entity relationship diagram linking banks to branches, financial records, regulators and complaints, and each complaint to its response](./images/banking-erd.webp)

## Findings and next steps

The database design and initial queries are documented. Complaint trends and peer comparisons still need verification.

The next step is to review complaint narratives for what customers say they missed. How a customer filed a complaint tells us little about how the bank sent the original notice.
