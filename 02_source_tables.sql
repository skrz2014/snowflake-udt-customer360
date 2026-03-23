-- =============================================================
-- 02_source_tables.sql
-- Raw source table definitions (CRM + KYC)
-- Author: Satish Kumar | https://medium.com/@snowflakechronicles
-- =============================================================

USE SCHEMA EMPLOYEE_DB.CUSTOMER_360;

-- CRM System: customer demographics
-- Note: age is raw NUMBER, field names follow CRM conventions
CREATE OR REPLACE TABLE crm_customers (
    customer_id    STRING,
    full_name      STRING,
    age            NUMBER(3,0),
    email          STRING,
    phone          STRING,
    segment        STRING,
    onboarded_date DATE
);

-- KYC System: compliance-grade address data
-- Note: inconsistent field names (addr1, zip) from the source system
CREATE OR REPLACE TABLE kyc_records (
    customer_id    STRING,
    addr1          STRING,   -- inconsistent naming from source system
    addr2          STRING,
    city           STRING,
    state          STRING,
    country        STRING,
    zip            STRING,   -- should be postal_code, but it isn't
    kyc_status     STRING,
    verified_date  DATE
);
