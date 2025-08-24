/* -----------------------------------------------------
1. DimDate: Calendar table
   - useful columns for reporting (Day, Month, Quarter, Year)
   - Short month name (Jan, Feb, etc.)
----------------------------------------------------- */
SELECT
    [DateKey],
    [FullDateAlternateKey] AS [Date],
    [EnglishDayNameOfWeek] AS [Day],
    [EnglishMonthName] AS [Month],
    LEFT([EnglishMonthName], 3) AS [MonthShort], -- e.g. Jan, Feb
    [MonthNumberOfYear] AS [MonthNo],
    [CalendarQuarter] AS [Quarter],
    [CalendarYear] AS [Year]
FROM [AdventureWorksDW2019].[dbo].[DimDate]
WHERE CalendarYear >= 2020
ORDER BY [Date];


/* -----------------------------------------------------
2. DimCustomer: Customer details with City
   - Join with Geography table for City info
   - Keep simple attributes: Name, Gender, First Purchase Date
----------------------------------------------------- */
SELECT
    cust.[CustomerKey],
    cust.[FirstName],
    cust.[LastName],
    cust.[FirstName] + ' ' + cust.[LastName] AS [FullName],
    CASE cust.[Gender]
        WHEN 'M' THEN 'Male'
        WHEN 'F' THEN 'Female'
    END AS [Gender],
    cust.[DateFirstPurchase],
    geo.[City] AS [CustomerCity]
FROM [AdventureWorksDW2019].[dbo].[DimCustomer] AS cust
LEFT JOIN [AdventureWorksDW2019].[dbo].[DimGeography] AS geo
    ON geo.GeographyKey = cust.GeographyKey
ORDER BY cust.[CustomerKey];


/* -----------------------------------------------------
3. DimProduct: Product details with Category/Subcategory
   - Replace NULL status with "Outdated"
   - Keep human-readable product attributes
----------------------------------------------------- */
SELECT
    pro.[ProductKey],
    pro.[ProductAlternateKey],
    pro.[EnglishProductName] AS [ProductName],
    prosub.[EnglishProductSubcategoryName] AS [ProductSubcategory],
    procat.[EnglishProductCategoryName] AS [ProductCategory],
    pro.[Color] AS [ProductColor],
    pro.[Size] AS [ProductSize],
    pro.[ProductLine],
    pro.[ModelName] AS [ProductModelName],
    pro.[EnglishDescription] AS [ProductDescription],
    ISNULL(pro.[Status], 'Outdated') AS [ProductStatus]
FROM [AdventureWorksDW2019].[dbo].[DimProduct] AS pro
LEFT JOIN [AdventureWorksDW2019].[dbo].[DimProductSubcategory] AS prosub
    ON prosub.[ProductSubcategoryKey] = pro.[ProductSubcategoryKey]
LEFT JOIN [AdventureWorksDW2019].[dbo].[DimProductCategory] AS procat
    ON prosub.[ProductCategoryKey] = procat.[ProductCategoryKey]
ORDER BY pro.[ProductKey];


/* -----------------------------------------------------
4. FactInternetSales: Sales fact table
   - Keep only Sales Amount with Customer & Product references
   - Filter for last 2 years dynamically using GETDATE()
----------------------------------------------------- */
SELECT
    [ProductKey],
    [OrderDateKey],
    [DueDateKey],
    [ShipDateKey],
    [CustomerKey],
    [SalesOrderNumber],
    [SalesAmount]
FROM [AdventureWorksDW2019].[dbo].[FactInternetSales]
WHERE LEFT([OrderDateKey], 4) >= YEAR(GETDATE()) - 2
ORDER BY [OrderDateKey];
