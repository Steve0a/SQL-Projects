# Banking Customer Complaint Analysis Using SQL

Why do some customers first notice a new fee or rate change on their statement?

I built a PostgreSQL database to investigate this question using public consumer complaints and U.S. bank records.

## Business problem

In this simulated Citigroup case study, the VP of Credit asks which change would help customers most — earlier notices, a better way to reach them, or simpler wording.

![Simulated email from the VP of Credit asking the analytics team to compare complaints across banks and identify what customers missed about account changes](images/business-problem.png)

## Methods and skills

- **Database design** — Organized banks, products, complaints and responses into related tables in PostgreSQL.
- **SQL** — Wrote queries to count common issues and match complaint submission channels with bank responses.
- **Data sources** — Selected CFPB complaints and FDIC institution and deposit records to study the 50 largest U.S. banks by deposits.

## Findings and next steps

The database design and initial queries are documented. Complaint trends and peer comparisons still need verification.

The next step is to review complaint narratives for what customers say they missed. How a customer filed a complaint tells us little about how the bank sent the original notice.
