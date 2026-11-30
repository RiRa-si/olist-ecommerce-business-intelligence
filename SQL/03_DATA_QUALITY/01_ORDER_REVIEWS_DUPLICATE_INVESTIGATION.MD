# ORDER_REVIEWS — DUPLICATE INVESTIGATION

## 1. Objective

Investigate the discrepancy between the number of records in the original Olist order reviews CSV file and the records successfully imported into the MySQL `ORDER_REVIEWS` table.

## 2. Issue Identification

During data import validation, a difference was identified between the expected CSV records and the records present in the MySQL table.

| Description | Records |
|---|---:|
| Original CSV data rows | 99,223 |
| Records in ORDER_REVIEWS | 98,409 |
| Difference | 814 |

To investigate this issue, a staging table named `ORDER_REVIEWS_STAGING` was created without primary key and foreign key constraints.

The original table was preserved.

## 3. Investigation Process

### Check 1: Verify staging table records

```sql
SELECT COUNT(*) AS TOTAL_RECORDS
FROM ORDER_REVIEWS_STAGING;
```

**Result:** 99,223 records.

This confirmed that all CSV data rows were loaded into the staging table.

### Check 2: Identify unmatched order IDs

```sql
SELECT COUNT(*) AS UNMATCHED_REVIEWS
FROM ORDER_REVIEWS_STAGING S
LEFT JOIN ORDERS O
    ON S.ORDER_ID = O.ORDER_ID
WHERE O.ORDER_ID IS NULL;
```

**Result:** 0 unmatched records.

All review records had matching order IDs in the `ORDERS` table.

### Check 3: Identify duplicate review ID groups

```sql
SELECT COUNT(*) AS DUPLICATE_REVIEW_IDS
FROM (
    SELECT REVIEW_ID
    FROM ORDER_REVIEWS_STAGING
    GROUP BY REVIEW_ID
    HAVING COUNT(*) > 1
) AS D;
```

**Result:** 789 duplicate review ID groups.

### Check 4: Count rows belonging to duplicate groups

```sql
SELECT SUM(REVIEW_COUNT) AS ROWS_WITH_DUPLICATE_IDS
FROM (
    SELECT COUNT(*) AS REVIEW_COUNT
    FROM ORDER_REVIEWS_STAGING
    GROUP BY REVIEW_ID
    HAVING COUNT(*) > 1
) AS D;
```

**Result:** 1,603 rows.

These 1,603 rows belonged to 789 duplicate review ID groups.

### Check 5: Verify unique review IDs

```sql
SELECT COUNT(DISTINCT REVIEW_ID) AS UNIQUE_REVIEW_IDS
FROM ORDER_REVIEWS_STAGING;
```

**Result:** 98,409 unique review IDs.

### Check 6: Verify the original table

```sql
SELECT
    COUNT(*) AS TOTAL_RECORDS,
    COUNT(DISTINCT REVIEW_ID) AS UNIQUE_REVIEW_IDS
FROM ORDER_REVIEWS;
```

**Result:** Both counts were 98,409.

## 4. Root Cause Analysis

The investigation identified 789 duplicate `REVIEW_ID` groups involving 1,603 rows.

The additional occurrences of duplicate IDs were:

**1,603 - 789 = 814 extra rows**

The original `ORDER_REVIEWS` table uses `REVIEW_ID` as its primary key. Therefore, duplicate review IDs could not be inserted as separate records.

The difference was fully explained:

**99,223 - 814 = 98,409**

## 5. Final Conclusion

The investigation confirmed that the discrepancy of 814 records was caused by duplicate `REVIEW_ID` values in the source CSV data.

- All 99,223 CSV rows were loaded into the staging table.
- No unmatched order IDs were found.
- The staging table contained 98,409 unique review IDs.
- The original table contained the same 98,409 unique review IDs.

The original table was preserved without deleting or modifying records.

This investigation demonstrated the importance of staging tables, primary key constraints, duplicate detection, and data validation during the ETL process.
