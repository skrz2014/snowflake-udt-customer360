-- =============================================================
-- 06_cleanup.sql
-- Teardown script — removes all objects created in this demo
-- Author: Satish Kumar | https://medium.com/@snowflakechronicles
-- =============================================================

USE SCHEMA EMPLOYEE_DB.CUSTOMER_360;

-- Drop tables first (dependent on UDTs)
DROP TABLE IF EXISTS gold_customer_360;
DROP TABLE IF EXISTS customer_audit_log;
DROP TABLE IF EXISTS crm_customers;
DROP TABLE IF EXISTS kyc_records;

-- Drop UDTs (after all dependents are removed)
DROP TYPE IF EXISTS udt_address;
DROP TYPE IF EXISTS udt_contact;
DROP TYPE IF EXISTS udt_customer_age;

-- Drop schema
DROP SCHEMA IF EXISTS EMPLOYEE_DB.CUSTOMER_360;
