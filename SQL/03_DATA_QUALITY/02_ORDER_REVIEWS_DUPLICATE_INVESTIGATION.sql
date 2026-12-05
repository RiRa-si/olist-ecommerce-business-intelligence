/*=================================================================
   OLIST E-COMMERCE PROJECT
   ORDER_REVIEWS — DUPLICATE INVESTIGATION

   OBJECTIVE:
   Investigate the discrepancy between the original CSV records
   and the records present in the ORDER_REVIEWS table.
=================================================================*/

USE OLIST_ECOMMERCE;


/*=================================================================
   1. ISSUE IDENTIFICATION
=================================================================

   DESCRIPTION                         RECORDS
   ------------------------------------------------
   Original CSV data rows              99,223
   Records in ORDER_REVIEWS            98,409
   Difference                             814

   A staging table named ORDER_REVIEWS_STAGING was created
   without primary key and foreign key constraints.

   The original ORDER_REVIEWS table was preserved.
=================================================================*/


/*=================================================================
   2. INVESTIGATION PROCESS
=================================================================*/


-- CHECK 1: VERIFY STAGING TABLE RECORDS

SELECT COUNT(*) AS TOTAL_RECORDS
FROM ORDER_REVIEWS_STAGING;

/*
   RESULT: 99,223

   OBSERVATION:
   All 99,223 CSV data rows were successfully loaded into
   the staging table.
*/


-- CHECK 2: IDENTIFY REVIEWS WITHOUT MATCHING ORDERS

SELECT COUNT(*) AS UNMATCHED_REVIEWS
FROM ORDER_REVIEWS_STAGING AS S
LEFT JOIN ORDERS AS O
    ON S.ORDER_ID = O.ORDER_ID
WHERE O.ORDER_ID IS NULL;

/*
   RESULT: 0

   OBSERVATION:
   No unmatched order IDs were found.
   All review records had corresponding orders.
*/


-- CHECK 3: IDENTIFY DUPLICATE REVIEW_ID GROUPS

SELECT COUNT(*) AS DUPLICATE_REVIEW_ID_GROUPS
FROM (
    SELECT REVIEW_ID
    FROM ORDER_REVIEWS_STAGING
    GROUP BY REVIEW_ID
    HAVING COUNT(*) > 1
) AS D;

/*
   RESULT: 789

   OBSERVATION:
   A total of 789 REVIEW_ID groups contained duplicate values.
*/


-- CHECK 4: COUNT ROWS BELONGING TO DUPLICATE GROUPS

SELECT SUM(REVIEW_COUNT) AS ROWS_WITH_DUPLICATE_IDS
FROM (
    SELECT COUNT(*) AS REVIEW_COUNT
    FROM ORDER_REVIEWS_STAGING
    GROUP BY REVIEW_ID
    HAVING COUNT(*) > 1
) AS D;

/*
   RESULT: 1,603

   OBSERVATION:
   A total of 1,603 rows belonged to the 789 duplicate
   REVIEW_ID groups.
*/


-- CHECK 5: VERIFY UNIQUE REVIEW_ID VALUES

SELECT COUNT(DISTINCT REVIEW_ID) AS UNIQUE_REVIEW_IDS
FROM ORDER_REVIEWS_STAGING;

/*
   RESULT: 98,409

   OBSERVATION:
   The staging table contained 98,409 unique REVIEW_ID values.
*/


-- CHECK 6: VERIFY THE ORIGINAL ORDER_REVIEWS TABLE

SELECT
    COUNT(*) AS TOTAL_RECORDS,
    COUNT(DISTINCT REVIEW_ID) AS UNIQUE_REVIEW_IDS
FROM ORDER_REVIEWS;

/*
   RESULT:
   TOTAL_RECORDS     = 98,409
   UNIQUE_REVIEW_IDS = 98,409

   OBSERVATION:
   The original table contained 98,409 records, all with
   unique REVIEW_ID values.
*/


/*=================================================================
   3. ROOT CAUSE ANALYSIS
=================================================================

   DUPLICATE REVIEW_ID GROUPS       = 789
   ROWS IN DUPLICATE GROUPS         = 1,603

   EXTRA REPEATED ROWS:

   1,603 - 789 = 814

   The 1,603 rows include the first occurrence of each
   REVIEW_ID within its duplicate group.

   The additional repeated rows account for the difference
   between the original CSV and the imported table.

   VERIFICATION:

   99,223 - 814 = 98,409

   The original ORDER_REVIEWS table uses REVIEW_ID as its
   primary key, so duplicate REVIEW_ID values cannot be
   stored as separate records.
=================================================================*/


/*=================================================================
   4. KEY INVESTIGATION FINDINGS
=================================================================

   FINDING                              RESULT
   ------------------------------------------------
   Original CSV data rows               99,223
   Staging table records                99,223
   Unmatched reviews                         0
   Duplicate REVIEW_ID groups               789
   Rows in duplicate groups                1,603
   Unique REVIEW_ID values                98,409
   Extra repeated rows                      814
   Original table records                 98,409
=================================================================*/


/*=================================================================
   5. FINAL CONCLUSION
=================================================================

   The investigation explained the discrepancy of 814 records
   between the original CSV data and the ORDER_REVIEWS table.

   KEY OBSERVATIONS:

   1. All 99,223 CSV rows were loaded into the staging table.
   2. No unmatched order IDs were found.
   3. The staging table contained 98,409 unique REVIEW_ID values.
   4. There were 789 duplicate REVIEW_ID groups involving
      1,603 rows.
   5. These groups accounted for 814 additional repeated rows.
   6. The original table contained 98,409 records with unique
      REVIEW_ID values.

   This investigation demonstrated the importance of staging
   tables, primary key constraints, duplicate detection, and
   data validation during the ETL process.

=================================================================
   END OF ORDER_REVIEWS DUPLICATE INVESTIGATION
=================================================================*/


