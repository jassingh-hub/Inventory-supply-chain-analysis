
CREATE DATABASE SupplyChainPortfolio;
GO

USE SupplyChainPortfolio;
GO

USE SupplyChainPortfolio;
GO

SELECT TOP 10 *
FROM dbo.SupplyChain;

SELECT COUNT(*) AS TotalRows
FROM dbo.SupplyChain;

SELECT
    SUM([Stock_levels] * [Price])
        AS RetailInventoryValue
FROM dbo.SupplyChain;

SELECT TOP 10
    SKU,
    [Product_type],
    [Stock_levels],
    [Price],
    ROUND([Stock_levels] * [Price], 2)
        AS RetailInventoryValue
FROM dbo.SupplyChain
ORDER BY RetailInventoryValue DESC;

SELECT
    SKU,
    [Product_type],
    [Stock_levels],
    [Number_of_products_sold],
    CASE
        WHEN [Stock_levels] < 20
            THEN 'Low Stock'
        WHEN [Stock_levels] < 50
            THEN 'Monitor'
        ELSE 'Healthy'
    END AS InventoryStatus
FROM dbo.SupplyChain
ORDER BY [Stock_levels] ASC;

SELECT
    [Supplier_name],
    COUNT(*) AS ProductCount,
    ROUND(AVG(CAST([Lead_time] AS FLOAT)), 2)
        AS AvgSupplierLeadTimeDays
FROM dbo.SupplyChain
GROUP BY [Supplier_name]
ORDER BY AvgSupplierLeadTimeDays DESC;

WITH RankedProducts AS (
    SELECT
        SKU,
        [Product_type],
        [Revenue_generated],
        ROW_NUMBER() OVER (
            PARTITION BY [Product_type]
            ORDER BY [Revenue_generated] DESC
        ) AS RevenueRank
    FROM dbo.SupplyChain
)
SELECT *
FROM RankedProducts
WHERE RevenueRank <= 3
ORDER BY [Product_type], RevenueRank;


USE SupplyChainPortfolio;
GO

CREATE OR ALTER VIEW dbo.vw_InventoryAnalysis AS
SELECT
    SKU,
    [Product_type] AS ProductType,
    [Supplier_name] AS SupplierName,
    [Stock_levels] AS StockLevels,
    [Number_of_products_sold] AS UnitsSold,
    [Revenue_generated] AS Revenue,
    [Price] AS UnitPrice,
    [Lead_time] AS SupplierLeadTimeDays,
    [Defect_rates] AS DefectRate,
    [Stock_levels] * [Price]
        AS RetailInventoryValue,
    CASE
        WHEN [Stock_levels] < 20
            THEN 'Low Stock'
        WHEN [Stock_levels] < 50
            THEN 'Monitor'
        ELSE 'Healthy'
    END AS InventoryStatus
FROM dbo.SupplyChain;
GO

SELECT TOP 10 *
FROM dbo.vw_InventoryAnalysis;
