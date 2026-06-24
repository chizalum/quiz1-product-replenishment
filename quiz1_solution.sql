USE AdventureWorks2022;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = 'RetailAnalytics'
)
BEGIN
    EXEC('CREATE SCHEMA RetailAnalytics');
END;
GO

IF OBJECT_ID('RetailAnalytics.usp_ProcessProductReplenishmentBatch', 'P') IS NOT NULL
BEGIN
    DROP PROCEDURE RetailAnalytics.usp_ProcessProductReplenishmentBatch;
END;
GO

IF TYPE_ID('RetailAnalytics.ProductReplenishmentListType') IS NOT NULL
BEGIN
    DROP TYPE RetailAnalytics.ProductReplenishmentListType;
END;
GO

CREATE TYPE RetailAnalytics.ProductReplenishmentListType AS TABLE
(
    ProductID INT NULL
);
GO

/* Required stored procedure */
CREATE PROCEDURE RetailAnalytics.usp_ProcessProductReplenishmentBatch
    @ProductList RetailAnalytics.ProductReplenishmentListType READONLY,
    @ProcessingMessage NVARCHAR(250) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        IF NOT EXISTS (SELECT 1 FROM @ProductList)
        BEGIN
            SET @ProcessingMessage = 'Submitted product list is empty. Batch was not processed.';
            RETURN -1;
        END;

        
        ;WITH ProductMetrics AS
        (
            SELECT
                PL.ProductID AS SubmittedProductID,
                P.ProductID AS ExistingProductID,
                P.Name AS ProductName,
                P.SafetyStockLevel,
                P.ReorderPoint,
                P.DaysToManufacture,
                P.SellStartDate,
                P.SellEndDate,
                P.FinishedGoodsFlag,
                CASE
                    WHEN P.ProductID IS NOT NULL
                    THEN P.SafetyStockLevel - P.ReorderPoint
                    ELSE NULL
                END AS StockBuffer
            FROM @ProductList PL
            LEFT JOIN Production.Product P
                ON PL.ProductID = P.ProductID
        ),
        ClassifiedProducts AS
        (
            SELECT
                SubmittedProductID AS ProductID,
                ProductName,
                SafetyStockLevel,
                ReorderPoint,
                StockBuffer,
                DaysToManufacture,
                SellStartDate,
                SellEndDate,
                FinishedGoodsFlag,

                CASE
                    WHEN ExistingProductID IS NULL
                        THEN 'Invalid Product'

                    WHEN SellStartDate IS NULL
                        THEN 'Invalid Product Data'

                    WHEN SellEndDate IS NOT NULL
                         AND SellEndDate < GETDATE()
                        THEN 'No Immediate Action'

                    WHEN StockBuffer <= 0
                         AND DaysToManufacture >= 3
                        THEN 'Urgent Replenishment'

                    WHEN StockBuffer <= 100
                        THEN 'Monitor Closely'

                    ELSE 'No Immediate Action'
                END AS ReplenishmentRecommendation,

                CASE
                    WHEN ExistingProductID IS NULL
                        THEN 'Product is invalid because the submitted ProductID does not exist.'

                    WHEN SellStartDate IS NULL
                        THEN 'Product has invalid data because SellStartDate is missing.'

                    WHEN SellEndDate IS NOT NULL
                         AND SellEndDate < GETDATE()
                        THEN 'Product has ended its selling lifecycle. No immediate replenishment action.'

                    WHEN StockBuffer <= 0
                         AND DaysToManufacture >= 3
                        THEN 'Product requires urgent replenishment planning.'

                    WHEN StockBuffer <= 100
                        THEN 'Product should be monitored closely for replenishment risks.'

                    ELSE 'Product has no immediate replenishment action.'
                END AS ValidationMessage
            FROM ProductMetrics
        )

        /* Result Set 1: Detail Output */
        SELECT
            ProductID,
            ProductName,
            SafetyStockLevel,
            ReorderPoint,
            StockBuffer,
            DaysToManufacture,
            SellStartDate,
            SellEndDate,
            ReplenishmentRecommendation,
            ValidationMessage
        FROM ClassifiedProducts
        ORDER BY ProductID;

        /* Result Set 2 */
        ;WITH ProductMetrics AS
        (
            SELECT
                PL.ProductID AS SubmittedProductID,
                P.ProductID AS ExistingProductID,
                P.Name AS ProductName,
                P.SafetyStockLevel,
                P.ReorderPoint,
                P.DaysToManufacture,
                P.SellStartDate,
                P.SellEndDate,
                P.FinishedGoodsFlag,
                CASE
                    WHEN P.ProductID IS NOT NULL
                    THEN P.SafetyStockLevel - P.ReorderPoint
                    ELSE NULL
                END AS StockBuffer
            FROM @ProductList PL
            LEFT JOIN Production.Product P
                ON PL.ProductID = P.ProductID
        ),
        ClassifiedProducts AS
        (
            SELECT
                SubmittedProductID AS ProductID,
                ProductName,
                SafetyStockLevel,
                ReorderPoint,
                StockBuffer,
                DaysToManufacture,
                SellStartDate,
                SellEndDate,
                FinishedGoodsFlag,

                CASE
                    WHEN ExistingProductID IS NULL
                        THEN 'Invalid Product'

                    WHEN SellStartDate IS NULL
                        THEN 'Invalid Product Data'

                    WHEN SellEndDate IS NOT NULL
                         AND SellEndDate < GETDATE()
                        THEN 'No Immediate Action'

                    WHEN StockBuffer <= 0
                         AND DaysToManufacture >= 3
                        THEN 'Urgent Replenishment'

                    WHEN StockBuffer <= 100
                        THEN 'Monitor Closely'

                    ELSE 'No Immediate Action'
                END AS ReplenishmentRecommendation
            FROM ProductMetrics
        )
        SELECT
            COUNT(*) AS TotalProductsSubmitted,

            SUM(CASE
                    WHEN ReplenishmentRecommendation NOT IN ('Invalid Product', 'Invalid Product Data')
                    THEN 1 ELSE 0
                END) AS TotalValidProducts,

            SUM(CASE
                    WHEN ReplenishmentRecommendation IN ('Invalid Product', 'Invalid Product Data')
                    THEN 1 ELSE 0
                END) AS TotalInvalidProducts,

            SUM(CASE
                    WHEN ReplenishmentRecommendation = 'Urgent Replenishment'
                    THEN 1 ELSE 0
                END) AS TotalUrgentReplenishment,

            SUM(CASE
                    WHEN ReplenishmentRecommendation = 'Monitor Closely'
                    THEN 1 ELSE 0
                END) AS TotalMonitorClosely,

            SUM(CASE
                    WHEN ReplenishmentRecommendation = 'No Immediate Action'
                    THEN 1 ELSE 0
                END) AS TotalNoImmediateAction
        FROM ClassifiedProducts;

        SET @ProcessingMessage = 'Batch processed successfully. Detail and summary result sets were returned.';

        RETURN 0;

    END TRY
    BEGIN CATCH

        SET @ProcessingMessage = CONCAT(
            'Unexpected processing error: ',
            ERROR_MESSAGE()
        );

        RETURN -99;

    END CATCH
END;
GO