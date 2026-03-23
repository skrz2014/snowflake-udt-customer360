-- =============================================================
-- 05_analytics_and_audit.sql
-- Analytics queries, type coercion demos, and audit log
-- Author: Satish Kumar | https://medium.com/@snowflakechronicles
-- =============================================================

USE SCHEMA EMPLOYEE_DB.CUSTOMER_360;

-- ---------------------------------------------------------------
-- Step 9: City-Level Customer Distribution
-- ---------------------------------------------------------------
SELECT
    kyc_address:city::STRING   AS city,
    kyc_address:state::STRING  AS state,
    COUNT(*)                   AS total_customers,
    ROUND(AVG(age), 1)         AS avg_age
FROM gold_customer_360
GROUP BY kyc_address:city, kyc_address:state
ORDER BY total_customers DESC;


-- ---------------------------------------------------------------
-- Step 10: Age-Based Customer Segmentation
-- UDT coerces transparently to base NUMBER in CASE expressions
-- ---------------------------------------------------------------
SELECT
    CASE
        WHEN age < 30               THEN 'Young (< 30)'
        WHEN age BETWEEN 30 AND 45  THEN 'Mid-Career (30-45)'
        ELSE                             'Senior (45+)'
    END                  AS age_segment,
    COUNT(*)             AS customer_count,
    LISTAGG(full_name, ', ') WITHIN GROUP (ORDER BY full_name) AS customers
FROM gold_customer_360
GROUP BY age_segment
ORDER BY age_segment;


-- ---------------------------------------------------------------
-- Step 11: Arithmetic Coercion Demo
-- age + 5 returns NUMBER(4,0), not udt_customer_age
-- ---------------------------------------------------------------
SELECT
    full_name,
    age,
    age + 5                  AS age_in_5_years,
    SYSTEM$TYPEOF(age)       AS original_type,
    SYSTEM$TYPEOF(age + 5)   AS computed_type   -- resolves to base type
FROM gold_customer_360
LIMIT 3;


-- ---------------------------------------------------------------
-- Step 12: Explicit Casting To and From UDTs
-- ---------------------------------------------------------------
SELECT
    25::udt_customer_age                         AS cast_to_udt,
    SYSTEM$TYPEOF(25::udt_customer_age)          AS udt_type,
    25::udt_customer_age::VARCHAR                AS udt_to_varchar,
    SYSTEM$TYPEOF(25::udt_customer_age::VARCHAR) AS varchar_type;


-- ---------------------------------------------------------------
-- Step 13: Conditional Expressions — Preserving the UDT
-- IFF result defaults to base type; explicit cast restores UDT
-- ---------------------------------------------------------------
SELECT
    customer_id,
    full_name,
    -- Result is base type NUMBER — UDT is dropped
    IFF(age > 40, age, 0)                                   AS senior_age_base,
    SYSTEM$TYPEOF(IFF(age > 40, age, 0))                    AS base_type,
    -- Explicit cast restores the UDT
    IFF(age > 40, age, 0)::udt_customer_age                 AS senior_age_udt,
    SYSTEM$TYPEOF(IFF(age > 40, age, 0)::udt_customer_age)  AS udt_type
FROM gold_customer_360
LIMIT 5;


-- ---------------------------------------------------------------
-- Step 14: Cross-Table UDT Reuse — Audit Logging
-- Same udt_address type enforces a shared structural contract
-- ---------------------------------------------------------------
CREATE OR REPLACE TABLE customer_audit_log (
    audit_id     NUMBER AUTOINCREMENT,
    customer_id  STRING,
    old_address  udt_address,   -- same UDT as gold_customer_360
    new_address  udt_address,
    changed_by   STRING,
    changed_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Log an address change for CUST-1001
INSERT INTO customer_audit_log (customer_id, old_address, new_address, changed_by)
SELECT
    'CUST-1001',
    kyc_address,   -- pull current address directly from gold table
    OBJECT_CONSTRUCT_KEEP_NULL(
        'address_line1', '100 New MG Road'::VARCHAR,
        'address_line2', 'Suite 500'::VARCHAR,
        'city',          'Mumbai'::VARCHAR,
        'state',         'Maharashtra'::VARCHAR,
        'country',       'India'::VARCHAR,
        'postal_code',   '400003'::VARCHAR
    )::udt_address,
    'SYSTEM_MIGRATION'
FROM gold_customer_360
WHERE customer_id = 'CUST-1001';

-- Field-level address comparison query
SELECT
    customer_id,
    old_address:city::STRING        AS old_city,
    old_address:postal_code::STRING AS old_zip,
    new_address:city::STRING        AS new_city,
    new_address:postal_code::STRING AS new_zip,
    changed_by,
    changed_at
FROM customer_audit_log;


-- ---------------------------------------------------------------
-- Step 15: UDT Modification Warning
-- UDTs are immutable — no ALTER TYPE. Drop + recreate only.
-- WARNING: Uncomment ONLY with a full migration plan in place.
-- ---------------------------------------------------------------

-- DROP TYPE udt_address;
-- CREATE TYPE udt_address AS OBJECT(
--     address_line1 VARCHAR,
--     address_line2 VARCHAR,
--     city          VARCHAR,
--     state         VARCHAR,
--     country       VARCHAR,
--     postal_code   VARCHAR,
--     geo_hash      VARCHAR   -- new field added
-- );
-- After this, all SELECT statements on kyc_address will return errors.
-- You must ALTER TABLE or recreate all dependent objects.
