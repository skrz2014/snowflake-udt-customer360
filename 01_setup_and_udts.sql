-- =============================================================
-- 01_setup_and_udts.sql
-- Environment setup and User-Defined Type (UDT) definitions
-- Author: Satish Kumar | https://medium.com/@snowflakechronicles
-- =============================================================

-- Step 1: Environment Setup
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE SHARED_WH;
USE DATABASE EMPLOYEE_DB;

CREATE SCHEMA IF NOT EXISTS EMPLOYEE_DB.CUSTOMER_360;
USE SCHEMA EMPLOYEE_DB.CUSTOMER_360;


-- Step 2: Define User-Defined Types (UDTs)

-- Scalar UDT: Age must be at most 3 digits, no decimals
CREATE OR REPLACE TYPE udt_customer_age AS NUMBER(3,0);

-- Structured Object UDT: Groups email + phone into one logical column
CREATE OR REPLACE TYPE udt_contact AS OBJECT(
    email    VARCHAR,
    phone    VARCHAR
);

-- Structured Object UDT: KYC-compliant address across all systems
CREATE OR REPLACE TYPE udt_address AS OBJECT(
    address_line1  VARCHAR,
    address_line2  VARCHAR,
    city           VARCHAR,
    state          VARCHAR,
    country        VARCHAR,
    postal_code    VARCHAR
);

-- Verify all UDTs are registered
SHOW TYPES IN SCHEMA EMPLOYEE_DB.CUSTOMER_360;
