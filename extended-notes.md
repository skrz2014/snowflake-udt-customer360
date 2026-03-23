# Extended Notes: Snowflake User-Defined Types

## When to Use UDTs vs. VARIANT / OBJECT Columns

| Scenario | Recommendation |
|---|---|
| Schema is stable and well-understood | ✅ Use UDTs |
| Schema evolves frequently | ⚠️ Use `VARIANT` or `OBJECT` until stable, then migrate |
| Enforcing field-level type constraints | ✅ Use Scalar UDTs |
| Grouping related fields as one logical unit | ✅ Use Structured Object UDTs |
| Ad-hoc, exploratory data | ❌ Avoid UDTs — use `VARIANT` |

---

## Permissions Required

To create a UDT in Snowflake, the role must have:

```sql
GRANT CREATE TYPE ON SCHEMA <schema_name> TO ROLE <role_name>;
```

This is separate from `CREATE TABLE` — check with your Snowflake admin before building UDT-backed pipelines in production.

---

## UDTs with SQL UDFs

UDTs can be used as return types in SQL UDFs:

```sql
CREATE OR REPLACE FUNCTION get_address(customer_id STRING)
RETURNS udt_address
AS $$
    SELECT kyc_address
    FROM gold_customer_360
    WHERE customer_id = customer_id
$$;
```

---

## UDTs in Snowflake Scripting (Stored Procedures)

UDT variables can be declared and used inside stored procedures:

```sql
DECLARE
    v_address udt_address;
BEGIN
    SELECT kyc_address INTO v_address
    FROM gold_customer_360
    WHERE customer_id = 'CUST-1001';

    RETURN v_address:city::STRING;
END;
```

---

## Schema Evolution Strategy

Since UDTs do not support `ALTER TYPE`, plan your migrations using this pattern:

1. Create a new type: `udt_address_v2`
2. Add new columns to dependent tables using the new type
3. Backfill data from old columns to new
4. Drop old UDT columns and rename new ones
5. Drop old type: `DROP TYPE udt_address`
6. Rename new type if needed

Treat each UDT version like an API version — communicate changes to downstream consumers before migrating.

---

## Governance Model Recommendations

- Store all UDTs in a dedicated schema (e.g., `SHARED_TYPES` or `DOMAIN_TYPES`)
- Grant `USAGE` on the schema and `REFERENCE` on individual types to downstream roles
- Document each type in a data catalog (Alation, Collibra, or a simple `types_registry` table)
- Use `SHOW TYPES IN SCHEMA` + `DESCRIBE TYPE <udt_name>` for automated catalog syncing
