/* ============================================================
   VODAFONE FIXED PRODUCT CHURN DATA WAREHOUSE
   02_Validate_DataWarehouse.sql
   ============================================================

   Purpose:
   - Validate source and Bronze row counts.
   - Validate deduplication in Silver.
   - Validate Silver cleaning rules.
   - Validate report surrogate keys.
   - Validate Gold fact grain and date-key integrity.

   Expected source snapshot:
       Bronze rows           = 44,166
       Silver unique rows    = 42,853
       Duplicate rows removed = 1,313
       Gold fact rows        = 514,236
   ============================================================ */

USE [VODAFONE];
GO

/* ============================================================
   1. LAYER ROW COUNTS
   ============================================================ */

SELECT 'Bronze' AS LayerName, COUNT_BIG(*) AS Row_Count
FROM [Bronze].[VF_Churn_Case]
UNION ALL
SELECT 'Silver', COUNT_BIG(*)
FROM [Silver].[VF_Churn_Cleaned]
UNION ALL
SELECT 'Gold DimCustomerReport', COUNT_BIG(*)
FROM [Gold].[DimCustomerReport]
UNION ALL
SELECT 'Gold DimDate', COUNT_BIG(*)
FROM [Gold].[DimDate]
UNION ALL
SELECT 'Gold FactMonthlyUsage', COUNT_BIG(*)
FROM [Gold].[FactMonthlyUsage];
GO

/* ============================================================
   2. SOURCE / BRONZE / SILVER COUNTS
   ============================================================ */

IF (SELECT COUNT_BIG(*) FROM [Bronze].[VF_Churn_Case]) <> 44166
    THROW 51001, 'Validation failed: Bronze row count is not 44,166.', 1;
GO

IF (SELECT COUNT_BIG(*) FROM [Silver].[VF_Churn_Cleaned]) <> 42853
    THROW 51002, 'Validation failed: Silver row count is not 42,853 after deduplication.', 1;
GO

SELECT
    (SELECT COUNT_BIG(*) FROM [Bronze].[VF_Churn_Case]) AS BronzeRows,
    (SELECT COUNT_BIG(*) FROM [Silver].[VF_Churn_Cleaned]) AS SilverRows,
    (SELECT COUNT_BIG(*) FROM [Bronze].[VF_Churn_Case])
      - (SELECT COUNT_BIG(*) FROM [Silver].[VF_Churn_Cleaned]) AS DuplicateRowsRemoved;
GO

/* ============================================================
   3. SILVER CLEANING VALIDATION
   ============================================================ */

SELECT
    SUM(CASE WHEN CHANNEL IS NULL THEN 1 ELSE 0 END) AS NullChannelRows,
    SUM(CASE WHEN CHANNEL = 'Not Provided' THEN 1 ELSE 0 END) AS NotProvidedChannelRows,
    SUM(CASE WHEN ADSL_RATEPLAN IS NULL THEN 1 ELSE 0 END) AS NullRatePlanRows,
    SUM(CASE WHEN ADSL_RATEPLAN = 'Not Provided' THEN 1 ELSE 0 END) AS NotProvidedRatePlanRows,
    SUM(CASE WHEN LAST_SUSPENSION_DATE IS NULL THEN 1 ELSE 0 END) AS NullLastSuspensionDateRows,
    SUM(CASE WHEN LAST_PAYMENT_MONTH IS NULL THEN 1 ELSE 0 END) AS NullLastPaymentMonthRows
FROM [Silver].[VF_Churn_Cleaned];
GO

IF EXISTS
(
    SELECT 1
    FROM [Silver].[VF_Churn_Cleaned]
    WHERE CHANNEL IS NULL
       OR ADSL_RATEPLAN IS NULL
       OR LTRIM(RTRIM(CHANNEL)) = ''
       OR LTRIM(RTRIM(ADSL_RATEPLAN)) = ''
)
    THROW 51003, 'Validation failed: missing/blank cleaned text values remain in Silver.', 1;
GO

/* ============================================================
   4. EXACT DUPLICATE VALIDATION
   Group by all 48 source attributes (excluding the identity key).
   ============================================================ */

IF EXISTS
(
    SELECT 1
    FROM [Silver].[VF_Churn_Cleaned]
    GROUP BY
        [YEARMO],
            [DEACTIVATION_DATE],
            [LAST_SUSPENSION_DATE],
            [ACTIVATION_DATE],
            [CHANNEL],
            [SUSPENDION_DAYS],
            [JAN_USG_FLAG],
            [FEB_USG_FLAG],
            [MAR_USG_FLAG],
            [APR_USG_FLAG],
            [MAY_USG_FLAG],
            [JUN_USG_FLAG],
            [JUL_USG_FLAG],
            [AUG_USG_FLAG],
            [SEP_USG_FLAG],
            [OCT_USG_FLAG],
            [NOV_USG_FLAG],
            [DEC_USG_FLAG],
            [JAN_TOTAL_GBS],
            [FEB_TOTAL_GBS],
            [MAR_TOTAL_GBS],
            [APR_TOTAL_GBS],
            [MAY_TOTAL_GBS],
            [JUN_TOTAL_GBS],
            [JUL_TOTAL_GBS],
            [AUG_TOTAL_GBS],
            [SEP_TOTAL_GBS],
            [OCT_TOTAL_GBS],
            [NOV_TOTAL_GBS],
            [DEC_TOTAL_GBS],
            [JAN_PAYING_FLAG],
            [FEB_PAYING_FLAG],
            [MAR_PAYING_FLAG],
            [APR_PAYING_FLAG],
            [MAY_PAYING_FLAG],
            [JUN_PAYING_FLAG],
            [JUL_PAYING_FLAG],
            [AUG_PAYING_FLAG],
            [SEP_PAYING_FLAG],
            [OCT_PAYING_FLAG],
            [NOV_PAYING_FLAG],
            [DEC_PAYING_FLAG],
            [COUNT OF PAYING],
            [SAME_MONTH_ACQ_FLAG],
            [LAST_PAYMENT_MONTH],
            [ADSL_RATEPLAN],
            [ADSL_WALLET_FLAG],
            [GSM_WALLET_FLAG]
    HAVING COUNT_BIG(*) > 1
)
    THROW 51004, 'Validation failed: duplicate source records remain in Silver.', 1;
GO

/* ============================================================
   5. CUSTOMER REPORT KEY VALIDATION
   ============================================================ */

IF (SELECT COUNT_BIG(*) FROM [Silver].[VF_Churn_Cleaned])
   <> (SELECT COUNT_BIG(DISTINCT CustomerReportID) FROM [Silver].[VF_Churn_Cleaned])
    THROW 51005, 'Validation failed: CustomerReportID is not unique.', 1;
GO

IF (SELECT COUNT_BIG(*) FROM [Silver].[VF_Churn_Cleaned])
   <> (SELECT COUNT_BIG(*) FROM [Gold].[DimCustomerReport])
    THROW 51006, 'Validation failed: Silver and Gold report dimension counts differ.', 1;
GO

/* ============================================================
   6. FACT GRAIN VALIDATION
   Expected grain: one report x 12 month numbers.
   ============================================================ */

IF (SELECT COUNT_BIG(*) FROM [Gold].[FactMonthlyUsage])
   <> (SELECT COUNT_BIG(*) * 12 FROM [Gold].[DimCustomerReport])
    THROW 51007, 'Validation failed: FactMonthlyUsage does not have 12 rows per report.', 1;
GO

IF (SELECT COUNT_BIG(*) FROM [Gold].[FactMonthlyUsage]) <> 514236
    THROW 51008, 'Validation failed: FactMonthlyUsage row count is not 514,236.', 1;
GO

IF EXISTS
(
    SELECT CustomerReportKey
    FROM [Gold].[FactMonthlyUsage]
    GROUP BY CustomerReportKey
    HAVING COUNT_BIG(*) <> 12
)
    THROW 51009, 'Validation failed: one or more reports do not have exactly 12 monthly rows.', 1;
GO

IF EXISTS
(
    SELECT 1
    FROM [Gold].[FactMonthlyUsage]
    WHERE MonthNumber NOT BETWEEN 1 AND 12
)
    THROW 51010, 'Validation failed: MonthNumber is outside the range 1-12.', 1;
GO

/* ============================================================
   7. FOREIGN KEY / ORPHAN VALIDATION
   ============================================================ */

IF EXISTS
(
    SELECT 1
    FROM [Gold].[FactMonthlyUsage] AS F
    LEFT JOIN [Gold].[DimCustomerReport] AS D
        ON F.CustomerReportKey = D.CustomerReportKey
    WHERE D.CustomerReportKey IS NULL
)
    THROW 51011, 'Validation failed: orphan CustomerReportKey in fact table.', 1;
GO

IF EXISTS
(
    SELECT 1
    FROM [Gold].[DimCustomerReport] AS R
    LEFT JOIN [Gold].[DimDate] AS D1
        ON R.ActivationDateKey = D1.DateKey
    LEFT JOIN [Gold].[DimDate] AS D2
        ON R.DeactivationDateKey = D2.DateKey
    LEFT JOIN [Gold].[DimDate] AS D3
        ON R.LastSuspensionDateKey = D3.DateKey
    LEFT JOIN [Gold].[DimDate] AS D4
        ON R.LastPaymentMonthDateKey = D4.DateKey
    WHERE D1.DateKey IS NULL
       OR D2.DateKey IS NULL
       OR D3.DateKey IS NULL
       OR D4.DateKey IS NULL
)
    THROW 51012, 'Validation failed: missing date dimension key.', 1;
GO

PRINT 'Vodafone Data Warehouse validation completed successfully.';
GO
