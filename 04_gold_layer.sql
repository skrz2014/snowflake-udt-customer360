-- =============================================================
-- 04_gold_layer.sql
-- Gold Layer: Customer 360 table with UDT columns + CRM/KYC merge
-- Author: Satish Kumar | https://medium.com/@snowflakechronicles
-- =============================================================

USE SCHEMA EMPLOYEE_DB.CUSTOMER_360;

-- Step 5: Create the Gold Layer table using UDT column types
-- Schema is self-documenting: column types tell the full story
CREATE OR REPLACE TABLE gold_customer_360 (
    customer_id      STRING,
    full_name        STRING,
    age              udt_customer_age,    -- enforces NUMBER(3,0)
    contact_details  udt_contact,         -- email + phone as one unit
    kyc_address      udt_address,         -- full 6-field address object
    created_at       TIMESTAMP
);

-- Step 6: Merge CRM + KYC with UDT casting
-- OBJECT_CONSTRUCT_KEEP_NULL preserves NULLs for optional fields (e.g. address_line2)
INSERT INTO gold_customer_360
SELECT
    c.customer_id,
    c.full_name,
    -- Cast age to UDT (enforces NUMBER(3,0) constraint)
    c.age::udt_customer_age,
    -- Build contact object, cast to UDT
    OBJECT_CONSTRUCT_KEEP_NULL(
        'email', c.email::VARCHAR,
        'phone', c.phone::VARCHAR
    )::udt_contact,
    -- Build address object, normalising cryptic KYC field names
    OBJECT_CONSTRUCT_KEEP_NULL(
        'address_line1', k.addr1::VARCHAR,
        'address_line2', k.addr2::VARCHAR,
        'city',          k.city::VARCHAR,
        'state',         k.state::VARCHAR,
        'country',       k.country::VARCHAR,
        'postal_code',   k.zip::VARCHAR
    )::udt_address,
    CURRENT_TIMESTAMP
FROM crm_customers c
JOIN kyc_records k ON c.customer_id = k.customer_id;

-- Step 7: Verify UDT storage with SYSTEM$TYPEOF
-- Expected: fully-qualified schema-scoped type names
SELECT
    SYSTEM$TYPEOF(age)             AS age_type,
    SYSTEM$TYPEOF(contact_details) AS contact_type,
    SYSTEM$TYPEOF(kyc_address)     AS address_type
FROM gold_customer_360
LIMIT 1;

-- Step 8: Query nested UDT attributes using the colon operator
SELECT
    customer_id,
    full_name,
    age,
    contact_details:email::STRING    AS email,
    contact_details:phone::STRING    AS phone,
    kyc_address:city::STRING         AS city,
    kyc_address:state::STRING        AS state,
    kyc_address:postal_code::STRING  AS zip_code
FROM gold_customer_360;

-- Final output: full Customer 360 view
SELECT * FROM gold_customer_360 LIMIT 10;
