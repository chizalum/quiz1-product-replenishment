USE AdventureWorks2022;
GO

/* TC1: Batch contains only valid products */
DECLARE @ProductList RetailAnalytics.ProductReplenishmentListType;
DECLARE @ProcessingMessage NVARCHAR(250);
DECLARE @ReturnCode INT;

INSERT INTO @ProductList (ProductID)
VALUES (1), (316), (317), (680), (707);

EXEC @ReturnCode = RetailAnalytics.usp_ProcessProductReplenishmentBatch
    @ProductList = @ProductList,
    @ProcessingMessage = @ProcessingMessage OUTPUT;

SELECT 'TC1 - Only Valid Products' AS TestCase,
       @ReturnCode AS ReturnCode,
       @ProcessingMessage AS ProcessingMessage;
GO


/* TC2: Batch contains only invalid products */
DECLARE @ProductList RetailAnalytics.ProductReplenishmentListType;
DECLARE @ProcessingMessage NVARCHAR(250);
DECLARE @ReturnCode INT;

INSERT INTO @ProductList (ProductID)
VALUES (999999), (888888), (777777);

EXEC @ReturnCode = RetailAnalytics.usp_ProcessProductReplenishmentBatch
    @ProductList = @ProductList,
    @ProcessingMessage = @ProcessingMessage OUTPUT;

SELECT 'TC2 - Only Invalid Products' AS TestCase,
       @ReturnCode AS ReturnCode,
       @ProcessingMessage AS ProcessingMessage;
GO


/* TC3: Mixed batch containing valid and invalid products */
DECLARE @ProductList RetailAnalytics.ProductReplenishmentListType;
DECLARE @ProcessingMessage NVARCHAR(250);
DECLARE @ReturnCode INT;

INSERT INTO @ProductList (ProductID)
VALUES (1), (316), (999999), (680), (888888);

EXEC @ReturnCode = RetailAnalytics.usp_ProcessProductReplenishmentBatch
    @ProductList = @ProductList,
    @ProcessingMessage = @ProcessingMessage OUTPUT;

SELECT 'TC3 - Mixed Valid and Invalid Products' AS TestCase,
       @ReturnCode AS ReturnCode,
       @ProcessingMessage AS ProcessingMessage;
GO


/* TC4: Empty TVP */
DECLARE @ProductList RetailAnalytics.ProductReplenishmentListType;
DECLARE @ProcessingMessage NVARCHAR(250);
DECLARE @ReturnCode INT;

EXEC @ReturnCode = RetailAnalytics.usp_ProcessProductReplenishmentBatch
    @ProductList = @ProductList,
    @ProcessingMessage = @ProcessingMessage OUTPUT;

SELECT 'TC4 - Empty TVP' AS TestCase,
       @ReturnCode AS ReturnCode,
       @ProcessingMessage AS ProcessingMessage;
GO


/* TC5: Output parameter capture */
DECLARE @ProductList RetailAnalytics.ProductReplenishmentListType;
DECLARE @ProcessingMessage NVARCHAR(250);
DECLARE @ReturnCode INT;

INSERT INTO @ProductList (ProductID)
VALUES (1), (316), (317);

EXEC @ReturnCode = RetailAnalytics.usp_ProcessProductReplenishmentBatch
    @ProductList = @ProductList,
    @ProcessingMessage = @ProcessingMessage OUTPUT;

SELECT 'TC5 - Output Parameter Capture' AS TestCase,
       @ProcessingMessage AS CapturedOutputParameter;
GO


/* TC6: Return code capture */
DECLARE @ProductList RetailAnalytics.ProductReplenishmentListType;
DECLARE @ProcessingMessage NVARCHAR(250);
DECLARE @ReturnCode INT;

INSERT INTO @ProductList (ProductID)
VALUES (1), (316), (317);

EXEC @ReturnCode = RetailAnalytics.usp_ProcessProductReplenishmentBatch
    @ProductList = @ProductList,
    @ProcessingMessage = @ProcessingMessage OUTPUT;

SELECT 'TC6 - Return Code Capture' AS TestCase,
       @ReturnCode AS CapturedReturnCode;
GO









