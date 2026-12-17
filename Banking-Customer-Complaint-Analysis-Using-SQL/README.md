# Banking Customer Complaint Analysis Using SQL

## The email that started the investigation

A customer opens their statement and sees a new fee. **Why is this the first they’re hearing about it?**

In this simulated Citigroup case study, the VP of Credit sends my team the following request.

![Simulated email from James Henry, VP of Credit, asking the team to compare banks and investigate late, missed or confusing account notices](./images/business-problem.png)

## My project plan

Before writing SQL, I sketched a plan to test James’s assumptions against what customers reported.

![My plan was to define the issue, choose data, design the model, build and test the database, then analyze complaints with SQL.](./images/project-plan.svg)

## How the data fits together

I chose three public datasets. The CFPB records describe customer complaints. FDIC records identify the 50 largest banks by deposits and help match bank names across sources.

![CFPB complaints, FDIC deposit rankings and BankFind records flow through bank matching and field checks into PostgreSQL for SQL analysis.](./images/data-pipeline.svg)

## Methods and skills

- **Database design** — Organized banks, products, complaints and responses into related tables in PostgreSQL.
- **SQL** — Wrote queries to count common issues and match complaint submission channels with bank responses.
- **Data sources** — Selected CFPB complaints and FDIC institution and deposit records to study the 50 largest U.S. banks by deposits.

## Findings and next steps

The database design and initial queries are documented. Complaint trends and peer comparisons still need verification.

The next step is to review complaint narratives for what customers say they missed. How a customer filed a complaint tells us little about how the bank sent the original notice.
