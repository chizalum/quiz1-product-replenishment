# Quiz 1 - Product Replenishment Batch Processing

Student Name: Joshua Egbuonu  
Student ID: N01606998  

## Overview

This solution creates a SQL Server batch processing solution for AdventureWorks2022 supply chain planners.

The solution accepts multiple ProductID values using a table-valued parameter and returns replenishment recommendations for each submitted product.

## Database Used

AdventureWorks2022

## Custom Schema

RetailAnalytics

## Objects Created

1. RetailAnalytics.ProductReplenishmentListType
2. RetailAnalytics.usp_ProcessProductReplenishmentBatch

## Stored Procedure Parameters

| Parameter | Data Type | Description |
|---|---|---|
| @ProductList | RetailAnalytics.ProductReplenishmentListType READONLY | List of ProductID values |
| @ProcessingMessage | NVARCHAR(250) OUTPUT | Final batch processing message |

## Return Codes

| Return Code | Meaning |
|---|---|
| 0 | Batch processed successfully |
| -1 | Submitted TVP is empty |
| -99 | Unexpected processing error |

## Replenishment Categories

- Urgent Replenishment
- Monitor Closely
- No Immediate Action
- Invalid Product
- Invalid Product Data

## Business Rules

Each submitted product is processed independently.

The procedure retrieves:

- Product existence
- SafetyStockLevel
- ReorderPoint
- DaysToManufacture
- SellStartDate
- SellEndDate
- FinishedGoodsFlag

The procedure calculates:

```sql
StockBuffer = SafetyStockLevel - ReorderPoint
````

## Result Sets

The stored procedure returns two result sets.

### Result Set 1: Detail Output

* ProductID
* ProductName
* SafetyStockLevel
* ReorderPoint
* StockBuffer
* DaysToManufacture
* SellStartDate
* SellEndDate
* ReplenishmentRecommendation
* ValidationMessage

### Result Set 2: Summary Output

* TotalProductsSubmitted
* TotalValidProducts
* TotalInvalidProducts
* TotalUrgentReplenishment
* TotalMonitorClosely
* TotalNoImmediateAction

