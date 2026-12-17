# Banking Customer Complaint Analysis Using SQL

## The email that started the investigation

A customer opens their statement and sees a new fee. **Why is this the first they’re hearing about it?**

In this simulated Citigroup case study, the VP of Credit sends my team the following request.

![Simulated email from James Henry, VP of Credit, asking the team to compare banks and investigate late, missed or confusing account notices](./images/business-problem.png)

## Where I started

James suspected the notices were late, easy to miss or hard to understand. I started with a simpler question. **What did customers actually complain about?**

I built a PostgreSQL database to compare complaints across banks. My first SQL query for this question counts how often each issue appears and lists the five most common ones.

## Methods and skills

- **Database design** — Organized banks, products, complaints and responses into related tables in PostgreSQL.
- **SQL** — Wrote queries to count common issues and match complaint submission channels with bank responses.
- **Data sources** — Selected CFPB complaints and FDIC institution and deposit records to study the 50 largest U.S. banks by deposits.

## Findings and next steps

The database design and initial queries are documented. Complaint trends and peer comparisons still need verification.

The next step is to review complaint narratives for what customers say they missed. How a customer filed a complaint tells us little about how the bank sent the original notice.
