
/* ============================================================
   VODAFONE FIXED PRODUCT CHURN DATA WAREHOUSE
   00_Setup_DataWarehouse.sql
   ============================================================ */

USE master;
GO

IF DB_ID(N'VODAFONE') IS NULL
BEGIN
    CREATE DATABASE VODAFONE;
END;
GO

USE VODAFONE;
GO

/* ============================================================
   1. CREATE SCHEMAS
   ============================================================ */

IF SCHEMA_ID(N'Bronze') IS NULL EXEC(N'CREATE SCHEMA Bronze');
GO
IF SCHEMA_ID(N'Silver') IS NULL EXEC(N'CREATE SCHEMA Silver');
GO
IF SCHEMA_ID(N'Gold') IS NULL EXEC(N'CREATE SCHEMA Gold');
GO

/* ============================================================
   2. BRONZE TABLE
   ============================================================ */

IF OBJECT_ID(N'Bronze.VF_Churn_Case', N'U') IS NULL
BEGIN
    CREATE TABLE Bronze.VF_Churn_Case
    (
        YEARMO INT,
        DEACTIVATION_DATE DATETIME2,
        LAST_SUSPENSION_DATE DATETIME2,
        ACTIVATION_DATE DATETIME2,
        CHANNEL VARCHAR(150),
        SUSPENDION_DAYS INT,
        JAN_USG_FLAG INT,
        FEB_USG_FLAG INT,
        MAR_USG_FLAG INT,
        APR_USG_FLAG INT,
        MAY_USG_FLAG INT,
        JUN_USG_FLAG INT,
        JUL_USG_FLAG INT,
        AUG_USG_FLAG INT,
        SEP_USG_FLAG INT,
        OCT_USG_FLAG INT,
        NOV_USG_FLAG INT,
        DEC_USG_FLAG INT,
        JAN_TOTAL_GBS FLOAT,
        FEB_TOTAL_GBS FLOAT,
        MAR_TOTAL_GBS FLOAT,
        APR_TOTAL_GBS FLOAT,
        MAY_TOTAL_GBS FLOAT,
        JUN_TOTAL_GBS FLOAT,
        JUL_TOTAL_GBS FLOAT,
        AUG_TOTAL_GBS FLOAT,
        SEP_TOTAL_GBS FLOAT,
        OCT_TOTAL_GBS FLOAT,
        NOV_TOTAL_GBS FLOAT,
        DEC_TOTAL_GBS FLOAT,
        JAN_PAYING_FLAG INT,
        FEB_PAYING_FLAG INT,
        MAR_PAYING_FLAG INT,
        APR_PAYING_FLAG INT,
        MAY_PAYING_FLAG INT,
        JUN_PAYING_FLAG INT,
        JUL_PAYING_FLAG INT,
        AUG_PAYING_FLAG INT,
        SEP_PAYING_FLAG INT,
        OCT_PAYING_FLAG INT,
        NOV_PAYING_FLAG INT,
        DEC_PAYING_FLAG INT,
        [COUNT OF PAYING] INT,
        SAME_MONTH_ACQ_FLAG INT,
        LAST_PAYMENT_MONTH FLOAT,
        ADSL_RATEPLAN VARCHAR(255),
        ADSL_WALLET_FLAG INT,
        GSM_WALLET_FLAG INT
    );
END;
GO

/* ============================================================
   3. SILVER TABLE
   ============================================================ */

IF OBJECT_ID(N'Silver.VF_Churn_Cleaned', N'U') IS NULL
BEGIN
    SELECT TOP (0) *
    INTO Silver.VF_Churn_Cleaned
    FROM Bronze.VF_Churn_Case;
END;
GO

IF COL_LENGTH(N'Silver.VF_Churn_Cleaned', N'CustomerReportID') IS NULL
BEGIN
    ALTER TABLE Silver.VF_Churn_Cleaned
        ADD CustomerReportID BIGINT IDENTITY(1,1);
END;
GO

/* ============================================================
   4. REBUILD GOLD TABLES IF OLD DIMDATE STRUCTURE EXISTS

   FactMonthlyUsage references DimCustomerReport.
   DimCustomerReport references DimDate.
   Therefore, drop tables in dependency order.
   ============================================================ */

IF OBJECT_ID(N'Gold.DimDate', N'U') IS NOT NULL
   AND COL_LENGTH(N'Gold.DimDate', N'MonthStartDate') IS NULL
BEGIN
    DROP TABLE IF EXISTS Gold.FactMonthlyUsage;
    DROP TABLE IF EXISTS Gold.DimCustomerReport;
    DROP TABLE Gold.DimDate;
END;
GO

/* ============================================================
   5. GOLD DIMENSION: DATE
   One row per calendar date.
   MonthStartDate is a real DATE column.
   ============================================================ */

IF OBJECT_ID(N'Gold.DimDate', N'U') IS NULL
BEGIN
    CREATE TABLE Gold.DimDate
    (
        DateKey INT NOT NULL,
        FullDate DATE NULL,

        [Year] SMALLINT NULL,
        [Quarter] TINYINT NULL,
        [Month] TINYINT NULL,

        MonthName VARCHAR(20) NULL,
        MonthStartDate DATE NULL,

        WeekOfYear TINYINT NULL,
        DayOfMonth TINYINT NULL,
        DayOfWeek TINYINT NULL,
        DayName VARCHAR(20) NULL,

        CONSTRAINT PK_DimDate
            PRIMARY KEY (DateKey)
    );
END;
GO

/* ============================================================
   6. GOLD DIMENSION: CUSTOMER REPORT
   CustomerReportKey is NOT a verified real-world CustomerID.
   ============================================================ */

IF OBJECT_ID(N'Gold.DimCustomerReport', N'U') IS NULL
BEGIN
    CREATE TABLE Gold.DimCustomerReport
    (
        CustomerReportKey BIGINT NOT NULL,
        YEARMO INT,
        ACTIVATION_DATE DATETIME2,
        DEACTIVATION_DATE DATETIME2,
        LAST_SUSPENSION_DATE DATETIME2,
        CHANNEL VARCHAR(150),
        SUSPENDION_DAYS INT,
        [COUNT OF PAYING] INT,
        SAME_MONTH_ACQ_FLAG INT,
        LAST_PAYMENT_MONTH FLOAT,
        ADSL_RATEPLAN VARCHAR(255),
        ADSL_WALLET_FLAG INT,
        GSM_WALLET_FLAG INT,

        ActivationDateKey INT,
        DeactivationDateKey INT,
        LastSuspensionDateKey INT,
        LastPaymentMonthDateKey INT,

        CONSTRAINT PK_DimCustomerReport
            PRIMARY KEY (CustomerReportKey),

        CONSTRAINT FK_DimCustomerReport_ActivationDate
            FOREIGN KEY (ActivationDateKey)
            REFERENCES Gold.DimDate(DateKey),

        CONSTRAINT FK_DimCustomerReport_DeactivationDate
            FOREIGN KEY (DeactivationDateKey)
            REFERENCES Gold.DimDate(DateKey),

        CONSTRAINT FK_DimCustomerReport_LastSuspensionDate
            FOREIGN KEY (LastSuspensionDateKey)
            REFERENCES Gold.DimDate(DateKey),

        CONSTRAINT FK_DimCustomerReport_LastPaymentMonthDate
            FOREIGN KEY (LastPaymentMonthDateKey)
            REFERENCES Gold.DimDate(DateKey)
    );
END;
GO

/* ============================================================
   7. GOLD FACT: MONTHLY USAGE
   Grain = one report per month number.
   No year is assigned to JAN-DEC.
   ============================================================ */

IF OBJECT_ID(N'Gold.FactMonthlyUsage', N'U') IS NULL
BEGIN
    CREATE TABLE Gold.FactMonthlyUsage
    (
        CustomerReportKey BIGINT NOT NULL,
        MonthNumber TINYINT NOT NULL,
        USG_FLAG INT,
        TOTAL_GBS FLOAT,
        PAYING_FLAG INT,

        CONSTRAINT PK_FactMonthlyUsage
            PRIMARY KEY (CustomerReportKey, MonthNumber),

        CONSTRAINT FK_FactMonthlyUsage_DimCustomerReport
            FOREIGN KEY (CustomerReportKey)
            REFERENCES Gold.DimCustomerReport(CustomerReportKey)
    );
END;
GO

/* ============================================================
   8. SETUP VALIDATION
   ============================================================ */

SELECT
    s.name AS SchemaName,
    t.name AS TableName
FROM sys.tables AS t
INNER JOIN sys.schemas AS s
    ON t.schema_id = s.schema_id
WHERE s.name IN (N'Bronze', N'Silver', N'Gold')
ORDER BY s.name, t.name;
GO

PRINT 'VODAFONE Data Warehouse setup completed successfully.';
PRINT 'Data loading has NOT been executed by this script.';
GO
