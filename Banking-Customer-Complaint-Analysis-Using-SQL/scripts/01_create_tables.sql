-- =====================================================
-- PROJECT: Banking Customer Complaint Analysis Using SQL
-- DATABASE: ComplaintsDB
-- author: github/steve0a
-- TOOL: PostgreSQL | pgAdmin 4
-- PURPOSE: Create relational database tables
-- =====================================================

BEGIN;

CREATE SCHEMA banking_final;
SET LOCAL search_path TO banking_final;


-- 1. HOLDING COMPANIES
-- Stores the top 50 banking groups and their deposits.

CREATE TABLE holding_companies (
    bhc_id                  INTEGER PRIMARY KEY,
    company_name            TEXT NOT NULL,
    headquarters_state      TEXT,
    report_date             DATE,
    offices                 INTEGER,
    deposits_thousands_usd   BIGINT
);


-- 2. BANK DETAILS
-- Stores bank identities, locations and group affiliations.

CREATE TABLE bank_details (
    bank_id                 INTEGER PRIMARY KEY,
    bank_name               TEXT NOT NULL,
    address                 TEXT,
    city                    TEXT,
    state                   TEXT,
    zip_code                TEXT,
    website                 TEXT,
    bhc_id                  INTEGER,

    FOREIGN KEY (bhc_id)
        REFERENCES holding_companies(bhc_id)
);


-- 3. BRANCH DETAILS
-- Stores branch counts by bank and data source.

CREATE TABLE branch_details (
    bank_id                 INTEGER,
    source                  TEXT NOT NULL,
    report_date             DATE,
    branch_count            INTEGER,

    PRIMARY KEY (bank_id, source),
    FOREIGN KEY (bank_id)
        REFERENCES bank_details(bank_id)
);


-- 4. FINANCIALS
-- Stores bank deposits and profitability indicators.

CREATE TABLE financials (
    bank_id                 INTEGER,
    source                  TEXT NOT NULL,
    report_date             DATE,
    deposits_source_units   NUMERIC,
    return_on_asset         NUMERIC,
    return_on_equity        NUMERIC,

    PRIMARY KEY (bank_id, source),
    FOREIGN KEY (bank_id)
        REFERENCES bank_details(bank_id)
);


-- 5. REGULATORS
-- Identifies the primary regulator of each bank.

CREATE TABLE regulators (
    bank_id                 INTEGER PRIMARY KEY,
    regulator_code          TEXT,

    FOREIGN KEY (bank_id)
        REFERENCES bank_details(bank_id)
);


-- 6. COMPLAINTS
-- Stores customer complaints, products, issues and narratives.
-- Candidate bank matches require further verification.

CREATE TABLE complaints (
    complaint_id            INTEGER PRIMARY KEY,
    reported_company        TEXT NOT NULL,
    candidate_bank_id       INTEGER,
    date_received           DATE,
    product                 TEXT,
    sub_product             TEXT,
    complaint_issue         TEXT,
    sub_issue               TEXT,
    narrative               TEXT,
    consumer_state          TEXT,
    in_original_json        BOOLEAN NOT NULL,
    in_march_csv            BOOLEAN NOT NULL,

    FOREIGN KEY (candidate_bank_id)
        REFERENCES bank_details(bank_id)
);


-- 7. RESPONSE
-- Stores banks' responses to customer complaints.

CREATE TABLE response (
    complaint_id            INTEGER PRIMARY KEY,
    bank_response           TEXT,
    timely_response         TEXT,

    FOREIGN KEY (complaint_id)
        REFERENCES complaints(complaint_id)
);


-- 8. COMPLAINT CHANNEL
-- Identifies how customers submitted their complaints.

CREATE TABLE complaint_channel (
    complaint_id            INTEGER PRIMARY KEY,
    channel                 TEXT,

    FOREIGN KEY (complaint_id)
        REFERENCES complaints(complaint_id)
);

COMMIT;
