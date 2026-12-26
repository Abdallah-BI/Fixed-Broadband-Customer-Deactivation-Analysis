
/* ============================================================
   VODAFONE FIXED PRODUCT CHURN DATA WAREHOUSE
   01_Master_ETL.sql

   SQL Server 2022

   Architecture:
   CSV -> Bronze -> Silver -> Gold -> Power BI

   Expected source profile:
   Bronze rows             = 44,166
   Exact duplicates        = 1,313
   Silver rows             = 42,853
   Gold DimCustomerReport  = 42,853
   Gold FactMonthlyUsage   = 514,236
   ============================================================ */

USE [VODAFONE];
GO

/* ============================================================
   1. BRONZE - LOAD SOURCE CSV
   ============================================================ */

CREATE OR ALTER PROCEDURE [Bronze].[load_Bronze]
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @StartTime DATETIME2(0) = SYSDATETIME();
    DECLARE @RowsLoaded BIGINT;

    BEGIN TRY
        PRINT '========================================';
        PRINT 'Loading Bronze.VF_Churn_Case';
        PRINT '========================================';

        BEGIN TRANSACTION;

        SET DATEFORMAT DMY;

        TRUNCATE TABLE [Bronze].[VF_Churn_Case];

        BULK INSERT [Bronze].[VF_Churn_Case]
        FROM 'C:\Users\Dubai_Key\Documents\Data Analysis\NTI-FinalProject\VF_ Churn Case.csv'
        WITH
        (
            FORMAT = 'CSV',
            FIELDQUOTE = '"',
            FIRSTROW = 2,
            ROWS_PER_BATCH = 44166,
            TABLOCK,
            KEEPNULLS
        );

        SELECT @RowsLoaded = COUNT_BIG(*)
        FROM [Bronze].[VF_Churn_Case];

        COMMIT TRANSACTION;

        PRINT 'Bronze Churn Dataset Loaded Successfully.';
        PRINT 'Rows Loaded: ' + CAST(@RowsLoaded AS VARCHAR(30));
        PRINT 'Duration (seconds): ' +
            CAST(DATEDIFF(SECOND, @StartTime, SYSDATETIME()) AS VARCHAR(20));
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        PRINT 'ERROR loading Bronze Churn Dataset.';
        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS VARCHAR(20));
        PRINT 'Error Line: ' + CAST(ERROR_LINE() AS VARCHAR(20));
        PRINT 'Error Message: ' + ERROR_MESSAGE();

        THROW;
    END CATCH
END;
GO


/* ============================================================
   2. SILVER - CLEANING & EXACT DUPLICATE REMOVAL
   ============================================================ */

CREATE OR ALTER PROCEDURE [Silver].[load_Silver]
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @StartTime DATETIME2(0) = SYSDATETIME();
    DECLARE @BronzeRows BIGINT;
    DECLARE @RowsLoaded BIGINT;
    DECLARE @DuplicatesRemoved BIGINT;

    BEGIN TRY
        PRINT '========================================';
        PRINT 'Loading Silver.VF_Churn_Cleaned';
        PRINT '========================================';

        SELECT @BronzeRows = COUNT_BIG(*)
        FROM [Bronze].[VF_Churn_Case];

        BEGIN TRANSACTION;

        TRUNCATE TABLE [Silver].[VF_Churn_Cleaned];

        INSERT INTO [Silver].[VF_Churn_Cleaned]
        (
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
        )
        SELECT DISTINCT
            [YEARMO],
            [DEACTIVATION_DATE],
            [LAST_SUSPENSION_DATE],
            [ACTIVATION_DATE],
            COALESCE(NULLIF(TRIM([CHANNEL]), ''), 'Not Provided'),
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
            COALESCE(NULLIF(TRIM([ADSL_RATEPLAN]), ''), 'Not Provided'),
            [ADSL_WALLET_FLAG],
            [GSM_WALLET_FLAG]
        FROM [Bronze].[VF_Churn_Case] WITH (TABLOCK);

        SELECT @RowsLoaded = COUNT_BIG(*)
        FROM [Silver].[VF_Churn_Cleaned];

        SET @DuplicatesRemoved = @BronzeRows - @RowsLoaded;

        COMMIT TRANSACTION;

        PRINT 'Silver Churn Dataset Loaded Successfully.';
        PRINT 'Bronze Rows: ' + CAST(@BronzeRows AS VARCHAR(30));
        PRINT 'Silver Rows: ' + CAST(@RowsLoaded AS VARCHAR(30));
        PRINT 'Exact Duplicate Rows Removed: ' +
            CAST(@DuplicatesRemoved AS VARCHAR(30));
        PRINT 'Duration (seconds): ' +
            CAST(DATEDIFF(SECOND, @StartTime, SYSDATETIME()) AS VARCHAR(20));
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        PRINT 'ERROR loading Silver Churn Dataset.';
        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS VARCHAR(20));
        PRINT 'Error Line: ' + CAST(ERROR_LINE() AS VARCHAR(20));
        PRINT 'Error Message: ' + ERROR_MESSAGE();

        THROW;
    END CATCH
END;
GO


/* ============================================================
   3. GOLD - DIMENSIONS AND FACT TABLE
   ============================================================ */

CREATE OR ALTER PROCEDURE [Gold].[load_Gold]
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @StartTime DATETIME2(0) = SYSDATETIME();
    DECLARE @CustomerReportRows BIGINT;
    DECLARE @DateRows BIGINT;
    DECLARE @FactRows BIGINT;

    BEGIN TRY
        PRINT '========================================';
        PRINT 'Loading Gold Layer';
        PRINT '========================================';

        BEGIN TRANSACTION;

        /* ----------------------------------------------------
           3.1 CLEAR PREVIOUS GOLD DATA
           Respect foreign key dependency order.
           ---------------------------------------------------- */

        TRUNCATE TABLE [Gold].[FactMonthlyUsage];

        DELETE FROM [Gold].[DimCustomerReport];

        DELETE FROM [Gold].[DimDate];


        /* ----------------------------------------------------
           3.2 DIMDATE
           One row per calendar day.

           FullDate:
               Actual daily date.

           MonthStartDate:
               Actual DATE representing the first day of month.

           No year is inferred for JAN-DEC usage columns.
           ---------------------------------------------------- */

        ;WITH AllDates AS
        (
            SELECT
                TRY_CONVERT(DATE, [ACTIVATION_DATE]) AS FullDate
            FROM [Silver].[VF_Churn_Cleaned]

            UNION ALL

            SELECT
                TRY_CONVERT(DATE, [DEACTIVATION_DATE])
            FROM [Silver].[VF_Churn_Cleaned]

            UNION ALL

            SELECT
                TRY_CONVERT(DATE, [LAST_SUSPENSION_DATE])
            FROM [Silver].[VF_Churn_Cleaned]

            UNION ALL

            SELECT
                CASE
                    WHEN TRY_CONVERT(INT, [LAST_PAYMENT_MONTH])
                            BETWEEN 190001 AND 999912
                        AND TRY_CONVERT(INT, [LAST_PAYMENT_MONTH]) % 100
                            BETWEEN 1 AND 12
                    THEN DATEFROMPARTS
                    (
                        TRY_CONVERT(INT, [LAST_PAYMENT_MONTH]) / 100,
                        TRY_CONVERT(INT, [LAST_PAYMENT_MONTH]) % 100,
                        1
                    )
                END
            FROM [Silver].[VF_Churn_Cleaned]
        ),

        DateRange AS
        (
            SELECT
                MIN(FullDate) AS MinDate,
                MAX(FullDate) AS MaxDate
            FROM AllDates
            WHERE FullDate IS NOT NULL
        ),

        CalendarDates AS
        (
            SELECT
                MinDate AS FullDate,
                MaxDate
            FROM DateRange
            WHERE MinDate IS NOT NULL

            UNION ALL

            SELECT
                DATEADD(DAY, 1, FullDate),
                MaxDate
            FROM CalendarDates
            WHERE FullDate < MaxDate
        ),

        DateAttributes AS
        (
            SELECT
                FullDate,

                (
                    DATEDIFF
                    (
                        DAY,
                        CONVERT(DATE, '19000101', 112),
                        FullDate
                    ) % 7
                ) + 1 AS DayOfWeekNumber

            FROM CalendarDates
        )

        INSERT INTO [Gold].[DimDate]
        (
            DateKey,
            FullDate,
            [Year],
            [Quarter],
            [Month],
            MonthName,
            MonthStartDate,
            WeekOfYear,
            DayOfMonth,
            DayOfWeek,
            DayName
        )
        SELECT
            CONVERT(INT, CONVERT(CHAR(8), FullDate, 112)),

            FullDate,

            YEAR(FullDate),

            DATEPART(QUARTER, FullDate),

            MONTH(FullDate),

            CHOOSE
            (
                MONTH(FullDate),
                'January',
                'February',
                'March',
                'April',
                'May',
                'June',
                'July',
                'August',
                'September',
                'October',
                'November',
                'December'
            ),

            DATEFROMPARTS
            (
                YEAR(FullDate),
                MONTH(FullDate),
                1
            ),

            DATEPART(ISO_WEEK, FullDate),

            DAY(FullDate),

            DayOfWeekNumber,

            CHOOSE
            (
                DayOfWeekNumber,
                'Monday',
                'Tuesday',
                'Wednesday',
                'Thursday',
                'Friday',
                'Saturday',
                'Sunday'
            )

        FROM DateAttributes

        OPTION (MAXRECURSION 0);


        /* Unknown date member */

        INSERT INTO [Gold].[DimDate]
        (
            DateKey,
            FullDate,
            [Year],
            [Quarter],
            [Month],
            MonthName,
            MonthStartDate,
            WeekOfYear,
            DayOfMonth,
            DayOfWeek,
            DayName
        )
        VALUES
        (
            -1,
            NULL,
            NULL,
            NULL,
            NULL,
            'Unknown',
            NULL,
            NULL,
            NULL,
            NULL,
            'Unknown'
        );

        SELECT @DateRows = COUNT_BIG(*)
        FROM [Gold].[DimDate];


        /* ----------------------------------------------------
           3.3 DIMCUSTOMERREPORT
           One row per distinct report record.
           CustomerReportKey is not a verified CustomerID.
           ---------------------------------------------------- */

        INSERT INTO [Gold].[DimCustomerReport]
        (
            CustomerReportKey,
            YEARMO,
            ACTIVATION_DATE,
            DEACTIVATION_DATE,
            LAST_SUSPENSION_DATE,
            CHANNEL,
            SUSPENDION_DAYS,
            [COUNT OF PAYING],
            SAME_MONTH_ACQ_FLAG,
            LAST_PAYMENT_MONTH,
            ADSL_RATEPLAN,
            ADSL_WALLET_FLAG,
            GSM_WALLET_FLAG,
            ActivationDateKey,
            DeactivationDateKey,
            LastSuspensionDateKey,
            LastPaymentMonthDateKey
        )
        SELECT
            S.CustomerReportID,
            S.YEARMO,
            S.ACTIVATION_DATE,
            S.DEACTIVATION_DATE,
            S.LAST_SUSPENSION_DATE,
            S.CHANNEL,
            S.SUSPENDION_DAYS,
            S.[COUNT OF PAYING],
            S.SAME_MONTH_ACQ_FLAG,
            S.LAST_PAYMENT_MONTH,
            S.ADSL_RATEPLAN,
            S.ADSL_WALLET_FLAG,
            S.GSM_WALLET_FLAG,

            COALESCE
            (
                CONVERT
                (
                    INT,
                    CONVERT
                    (
                        CHAR(8),
                        TRY_CONVERT(DATE, S.ACTIVATION_DATE),
                        112
                    )
                ),
                -1
            ),

            COALESCE
            (
                CONVERT
                (
                    INT,
                    CONVERT
                    (
                        CHAR(8),
                        TRY_CONVERT(DATE, S.DEACTIVATION_DATE),
                        112
                    )
                ),
                -1
            ),

            COALESCE
            (
                CONVERT
                (
                    INT,
                    CONVERT
                    (
                        CHAR(8),
                        TRY_CONVERT(DATE, S.LAST_SUSPENSION_DATE),
                        112
                    )
                ),
                -1
            ),

            COALESCE
            (
                CASE
                    WHEN TRY_CONVERT(INT, S.LAST_PAYMENT_MONTH)
                            BETWEEN 190001 AND 999912
                        AND TRY_CONVERT(INT, S.LAST_PAYMENT_MONTH) % 100
                            BETWEEN 1 AND 12
                    THEN
                        (TRY_CONVERT(INT, S.LAST_PAYMENT_MONTH) / 100) * 10000
                        + (TRY_CONVERT(INT, S.LAST_PAYMENT_MONTH) % 100) * 100
                        + 1
                END,
                -1
            )

        FROM [Silver].[VF_Churn_Cleaned] AS S;

        SET @CustomerReportRows = @@ROWCOUNT;


        /* ----------------------------------------------------
           3.4 FACTMONTHLYUSAGE

           Grain:
               One report per month number.

           12 rows per report.
           No calendar year is assigned to JAN-DEC.
           ---------------------------------------------------- */

        INSERT INTO [Gold].[FactMonthlyUsage]
        (
            CustomerReportKey,
            MonthNumber,
            USG_FLAG,
            TOTAL_GBS,
            PAYING_FLAG
        )
        SELECT
            S.CustomerReportID,
            M.MonthNumber,
            M.USG_FLAG,
            M.TOTAL_GBS,
            M.PAYING_FLAG

        FROM [Silver].[VF_Churn_Cleaned] AS S

        CROSS APPLY
        (
            VALUES
                (1,  S.[JAN_USG_FLAG], S.[JAN_TOTAL_GBS], S.[JAN_PAYING_FLAG]),
                (2,  S.[FEB_USG_FLAG], S.[FEB_TOTAL_GBS], S.[FEB_PAYING_FLAG]),
                (3,  S.[MAR_USG_FLAG], S.[MAR_TOTAL_GBS], S.[MAR_PAYING_FLAG]),
                (4,  S.[APR_USG_FLAG], S.[APR_TOTAL_GBS], S.[APR_PAYING_FLAG]),
                (5,  S.[MAY_USG_FLAG], S.[MAY_TOTAL_GBS], S.[MAY_PAYING_FLAG]),
                (6,  S.[JUN_USG_FLAG], S.[JUN_TOTAL_GBS], S.[JUN_PAYING_FLAG]),
                (7,  S.[JUL_USG_FLAG], S.[JUL_TOTAL_GBS], S.[JUL_PAYING_FLAG]),
                (8,  S.[AUG_USG_FLAG], S.[AUG_TOTAL_GBS], S.[AUG_PAYING_FLAG]),
                (9,  S.[SEP_USG_FLAG], S.[SEP_TOTAL_GBS], S.[SEP_PAYING_FLAG]),
                (10, S.[OCT_USG_FLAG], S.[OCT_TOTAL_GBS], S.[OCT_PAYING_FLAG]),
                (11, S.[NOV_USG_FLAG], S.[NOV_TOTAL_GBS], S.[NOV_PAYING_FLAG]),
                (12, S.[DEC_USG_FLAG], S.[DEC_TOTAL_GBS], S.[DEC_PAYING_FLAG])

        ) AS M
        (
            MonthNumber,
            USG_FLAG,
            TOTAL_GBS,
            PAYING_FLAG
        );

        SET @FactRows = @@ROWCOUNT;


        /* ----------------------------------------------------
           3.5 COMMIT GOLD LOAD
           ---------------------------------------------------- */

        COMMIT TRANSACTION;

        PRINT 'Gold Layer Loaded Successfully.';
        PRINT 'DimDate Rows: ' +
            CAST(@DateRows AS VARCHAR(30));
        PRINT 'DimCustomerReport Rows: ' +
            CAST(@CustomerReportRows AS VARCHAR(30));
        PRINT 'FactMonthlyUsage Rows: ' +
            CAST(@FactRows AS VARCHAR(30));
        PRINT 'Duration (seconds): ' +
            CAST(DATEDIFF(SECOND, @StartTime, SYSDATETIME()) AS VARCHAR(20));

    END TRY
    BEGIN CATCH

        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        PRINT 'ERROR loading Gold Layer.';
        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS VARCHAR(20));
        PRINT 'Error Line: ' + CAST(ERROR_LINE() AS VARCHAR(20));
        PRINT 'Error Message: ' + ERROR_MESSAGE();

        THROW;
    END CATCH
END;
GO


/* ============================================================
   4. MASTER ETL
   ============================================================ */

CREATE OR ALTER PROCEDURE [dbo].[load_DataWarehouse]
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @StartTime DATETIME2(0) = SYSDATETIME();

    DECLARE
        @BronzeRows BIGINT,
        @SilverRows BIGINT,
        @GoldReportRows BIGINT,
        @GoldFactRows BIGINT,
        @GoldDateRows BIGINT;

    BEGIN TRY

        PRINT '================================================';
        PRINT 'STARTING VODAFONE DATA WAREHOUSE ETL';
        PRINT '================================================';

        /* BRONZE */
        EXEC [Bronze].[load_Bronze];

        /* SILVER */
        EXEC [Silver].[load_Silver];

        /* GOLD */
        EXEC [Gold].[load_Gold];


        /* ----------------------------------------------------
           FINAL ROW COUNT VALIDATION
           ---------------------------------------------------- */

        SELECT @BronzeRows = COUNT_BIG(*)
        FROM [Bronze].[VF_Churn_Case];

        SELECT @SilverRows = COUNT_BIG(*)
        FROM [Silver].[VF_Churn_Cleaned];

        SELECT @GoldReportRows = COUNT_BIG(*)
        FROM [Gold].[DimCustomerReport];

        SELECT @GoldFactRows = COUNT_BIG(*)
        FROM [Gold].[FactMonthlyUsage];

        SELECT @GoldDateRows = COUNT_BIG(*)
        FROM [Gold].[DimDate];


        PRINT '================================================';
        PRINT 'ETL ROW COUNT VALIDATION';
        PRINT '================================================';

        PRINT 'Bronze Main       : ' + CAST(@BronzeRows AS VARCHAR(30));
        PRINT 'Silver Main       : ' + CAST(@SilverRows AS VARCHAR(30));

        PRINT 'Duplicates Removed: ' +
            CAST(@BronzeRows - @SilverRows AS VARCHAR(30));

        PRINT 'Gold Dim Report   : ' +
            CAST(@GoldReportRows AS VARCHAR(30));

        PRINT 'Gold Fact Monthly : ' +
            CAST(@GoldFactRows AS VARCHAR(30));

        PRINT 'Gold Dim Date     : ' +
            CAST(@GoldDateRows AS VARCHAR(30));

        PRINT '================================================';


        /* ----------------------------------------------------
           EXPECTED SOURCE VALIDATION
           ---------------------------------------------------- */

        IF @BronzeRows <> 44166
            THROW 50001,
                'Validation failed: Bronze row count is not 44,166.',
                1;

        IF @SilverRows <> 42853
            THROW 50002,
                'Validation failed: Silver row count is not 42,853.',
                1;

        IF (@BronzeRows - @SilverRows) <> 1313
            THROW 50003,
                'Validation failed: Expected 1,313 duplicate rows.',
                1;

        IF @GoldReportRows <> @SilverRows
            THROW 50004,
                'Validation failed: Gold DimCustomerReport and Silver row counts differ.',
                1;

        IF @GoldFactRows <> (@SilverRows * 12)
            THROW 50005,
                'Validation failed: FactMonthlyUsage should contain 12 rows per report.',
                1;

        IF @GoldDateRows < 1
            THROW 50006,
                'Validation failed: Gold DimDate is empty.',
                1;


        PRINT '================================================';
        PRINT 'VODAFONE DATA WAREHOUSE ETL COMPLETED SUCCESSFULLY';
        PRINT '================================================';

        PRINT 'Total Duration (seconds): ' +
            CAST(DATEDIFF(SECOND, @StartTime, SYSDATETIME()) AS VARCHAR(20));

        PRINT '================================================';

    END TRY
    BEGIN CATCH

        PRINT '================================================';
        PRINT 'VODAFONE DATA WAREHOUSE ETL FAILED';
        PRINT '================================================';

        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS VARCHAR(20));
        PRINT 'Error Line: ' + CAST(ERROR_LINE() AS VARCHAR(20));
        PRINT 'Error Message: ' + ERROR_MESSAGE();

        PRINT '================================================';

        THROW;
    END CATCH
END;
GO


/* ============================================================
   5. EXECUTE MASTER ETL
   ============================================================ */

EXEC [dbo].[load_DataWarehouse];
GO
