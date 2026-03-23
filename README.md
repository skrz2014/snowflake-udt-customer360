# Tired of Messy Snowflake Schemas? User-Defined Types Will Change How You Work

> Write your data structure once. Use it everywhere. No more inconsistencies, no more surprises.

---

## Author

**Satish Kumar**  
📝 Medium: [https://medium.com/@snowflakechronicles](https://medium.com/@snowflakechronicles)  
💼 LinkedIn: [https://www.linkedin.com/in/satishkumar-snowflake/](https://www.linkedin.com/in/satishkumar-snowflake/)

---

## Overview

Imagine joining a company as a data engineer and needing to merge customer data from two systems — only to find the CRM calls the address field `addr1`, the KYC system calls it `primary_address`, and the analytics table calls it `address_line1`. Same data. Three different names.

Snowflake's **User-Defined Types (UDTs)** solve exactly this. Define a type once, give it a name, and every table that needs it uses the same structure — guaranteed.

This repository walks through building a **Customer 360 table** for a retail bank, merging CRM and KYC data using UDTs. By the end, you'll see exactly how this feature works and why it belongs in your data pipelines.

---

## Architecture

```
        CRM System (crm_customers)        +        KYC System (kyc_records)
                         │
                         ▼
        ┌───────────────────────────────────────────────────────┐
        │              Standardization Layer (UDTs)             │
        │                                                       │
        │   udt_customer_age   |   udt_contact   |   udt_address│
        │                                                       │
        └───────────────────────────────────────────────────────┘
                         │
                         ▼
            gold_customer_360  (Governed Customer 360 Layer)

UDTs introduce a formal standardization layer
— transforming inconsistent source schemas into a governed,
   reusable, and contract-driven Customer 360 model.
```

### UDT Types Used

| Type | Kind | Purpose |
|---|---|---|
| `udt_customer_age` | Scalar | Enforces `NUMBER(3,0)` for age fields |
| `udt_contact` | Structured Object | Groups `email` + `phone` into one column |
| `udt_address` | Structured Object | 6-field KYC-compliant address structure |

---

## Step-by-Step Pipeline

### Step 1 — Environment Setup
Establish your working environment and create a dedicated schema for the Customer 360 domain.

```sql
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE SHARED_WH;
USE DATABASE EMPLOYEE_DB;

CREATE SCHEMA IF NOT EXISTS EMPLOYEE_DB.CUSTOMER_360;
USE SCHEMA EMPLOYEE_DB.CUSTOMER_360;
```

### Step 2 — Define UDTs
Define three types that capture the domain language of a retail bank.

```sql
-- Scalar UDT
CREATE OR REPLACE TYPE udt_customer_age AS NUMBER(3,0);

-- Structured Object UDTs
CREATE OR REPLACE TYPE udt_contact AS OBJECT(email VARCHAR, phone VARCHAR);

CREATE OR REPLACE TYPE udt_address AS OBJECT(
    address_line1 VARCHAR, address_line2 VARCHAR,
    city VARCHAR, state VARCHAR, country VARCHAR, postal_code VARCHAR
);
```

### Step 3 — Build Source Tables
Raw source tables simulate inconsistently named upstream systems (notice `addr1`, `zip` in KYC).

### Step 4 — Load Sample Data
Ten realistic Indian banking customers across Mumbai, Bangalore, Delhi, Hyderabad, and more. Two have `Pending` KYC status for realistic filtering scenarios.

### Step 5 — Create the Gold Layer
The `gold_customer_360` table declares columns using domain-specific UDT types, making the schema self-documenting.

```sql
CREATE OR REPLACE TABLE gold_customer_360 (
    customer_id      STRING,
    full_name        STRING,
    age              udt_customer_age,
    contact_details  udt_contact,
    kyc_address      udt_address,
    created_at       TIMESTAMP
);
```

### Step 6 — Merge CRM + KYC with UDT Casting
Use `OBJECT_CONSTRUCT_KEEP_NULL` to join, rename, and cast fields into UDTs in one INSERT.

```sql
INSERT INTO gold_customer_360
SELECT
    c.customer_id,
    c.full_name,
    c.age::udt_customer_age,
    OBJECT_CONSTRUCT_KEEP_NULL('email', c.email::VARCHAR, 'phone', c.phone::VARCHAR)::udt_contact,
    OBJECT_CONSTRUCT_KEEP_NULL(
        'address_line1', k.addr1::VARCHAR, 'address_line2', k.addr2::VARCHAR,
        'city', k.city::VARCHAR, 'state', k.state::VARCHAR,
        'country', k.country::VARCHAR, 'postal_code', k.zip::VARCHAR
    )::udt_address,
    CURRENT_TIMESTAMP
FROM crm_customers c
JOIN kyc_records k ON c.customer_id = k.customer_id;
```

### Step 7 — Verify Type Storage
Use `SYSTEM$TYPEOF` to confirm columns store the UDT, not just the base type.

### Step 8 — Query Nested Attributes
Access Object UDT fields using the colon operator (same as Snowflake semi-structured JSON):

```sql
SELECT contact_details:email::STRING AS email,
       kyc_address:city::STRING      AS city
FROM gold_customer_360;
```

---

## Key Patterns

### Type Coercion Behavior

> ⚠️ When you use arithmetic or conditional expressions (`IFF`, `CASE`, `COALESCE`) on UDT columns, Snowflake resolves the result to the **base type**, not the UDT.

```sql
-- age + 5 returns NUMBER(4,0), not udt_customer_age
SELECT age + 5, SYSTEM$TYPEOF(age + 5) FROM gold_customer_360 LIMIT 1;

-- To preserve UDT, cast explicitly:
SELECT (age + 5)::udt_customer_age FROM gold_customer_360;
```

### Cross-Table UDT Reuse (Governance)

Using the same `udt_address` type across `gold_customer_360` and `customer_audit_log` enforces a structural contract across tables — any compliance team can confirm before/after addresses are always in the same format, by design.

### UDT Modification — No ALTER, Only DROP + CREATE

```sql
-- ⚠️ WARNING: This breaks all dependent tables/UDFs. Only run with a full migration plan.
-- DROP TYPE udt_address;
-- CREATE TYPE udt_address AS OBJECT(...);
```

> Treat UDTs like **API contracts** — stable, versioned, and deliberately designed.

---

## SQL Files

| File | Description |
|---|---|
| [`sql/01_setup_and_udts.sql`](sql/01_setup_and_udts.sql) | Environment setup and UDT definitions |
| [`sql/02_source_tables.sql`](sql/02_source_tables.sql) | Raw CRM and KYC source table creation |
| [`sql/03_load_data.sql`](sql/03_load_data.sql) | Sample data inserts (10 customers) |
| [`sql/04_gold_layer.sql`](sql/04_gold_layer.sql) | Gold table creation and CRM+KYC merge |
| [`sql/05_analytics_and_audit.sql`](sql/05_analytics_and_audit.sql) | Analytics queries, audit log, coercion demos |
| [`sql/06_cleanup.sql`](sql/06_cleanup.sql) | Teardown script |

---

## Quick Start

### Prerequisites

- A Snowflake account with `ACCOUNTADMIN` or a role that has `CREATE TYPE` privilege on the schema
- An active warehouse (e.g., `SHARED_WH`)
- A database to work in (e.g., `EMPLOYEE_DB`)

### Setup Steps

1. **Clone this repository**
   ```bash
   git clone https://github.com/your-username/snowflake-udts-customer360.git
   cd snowflake-udts-customer360
   ```

2. **Open Snowflake — Snowsight or SnowSQL**

3. **Run scripts in order**

   ```sql
   -- In Snowsight, open each file and run in sequence:
   -- 1. sql/01_setup_and_udts.sql
   -- 2. sql/02_source_tables.sql
   -- 3. sql/03_load_data.sql
   -- 4. sql/04_gold_layer.sql
   -- 5. sql/05_analytics_and_audit.sql
   ```

4. **Or run all at once via SnowSQL CLI**
   ```bash
   snowsql -a <account> -u <username> -f sql/01_setup_and_udts.sql
   snowsql -a <account> -u <username> -f sql/02_source_tables.sql
   snowsql -a <account> -u <username> -f sql/03_load_data.sql
   snowsql -a <account> -u <username> -f sql/04_gold_layer.sql
   snowsql -a <account> -u <username> -f sql/05_analytics_and_audit.sql
   ```

5. **Verify UDT types are registered**
   ```sql
   SHOW TYPES IN SCHEMA EMPLOYEE_DB.CUSTOMER_360;
   ```

6. **Tear down when done**
   ```sql
   -- sql/06_cleanup.sql
   ```

---

## Key Takeaways

- **Define once, use everywhere** — UDTs are schema-level objects reusable across tables, functions, and stored procedures
- **Self-documenting schemas** — `udt_address` clearly communicates structure without tribal knowledge
- **Transparent coercion** — UDTs resolve to base types in expressions; use `::udt_type` to cast back explicitly
- **Use `OBJECT_CONSTRUCT_KEEP_NULL` by default** — preserves `NULL` values for optional fields like `address_line2`
- **No `ALTER TYPE` — plan ahead** — changing a UDT requires drop + recreate + migrate all dependent objects
- **`SYSTEM$TYPEOF` is your debugging tool** — validate type behavior after casts, conditionals, and transformations

---

## License

MIT — see [LICENSE](LICENSE)
