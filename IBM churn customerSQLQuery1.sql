CREATE database IBMCustomerChurn;
USE IBMCustomerChurn

CREATE TABLE Customers (
    CustomerID VARCHAR(50) PRIMARY KEY,
    Count INT,
    Country VARCHAR(50),
    State VARCHAR(50),
    City VARCHAR(50),
    [Zip Code] INT,                
    [Lat Long] VARCHAR(100),        
    Latitude DECIMAL(10, 8),
    Longitude DECIMAL(11, 8),
    Gender VARCHAR(10),
    [Senior Citizen] VARCHAR(50),    
    Partner VARCHAR(50),
    Dependents VARCHAR(50),
    [Tenure Months] INT,           
    [Phone Service] VARCHAR(50),    
	[Multiple Lines] VARCHAR(20),  
    [Internet Service] VARCHAR(20), 
    [Online Security] VARCHAR(50),   
    [Online Backup] VARCHAR(50),     
    [Device Protection] VARCHAR(50),
    [Tech Support] VARCHAR(50),    
    [Streaming TV] VARCHAR(50),     
    [Streaming Movies] VARCHAR(50),  
    Contract VARCHAR(20),
    [Paperless Billing] VARCHAR(50), 
    [Payment Method] VARCHAR(50),   
    [Monthly Charges] DECIMAL(10, 2), 
    [Total Charges] DECIMAL(10, 2),   
    [Churn Label] VARCHAR(50),      
    [Churn Value] INT,
    [Churn Score] INT,              
    CLTV INT,
    [Churn Reason] VARCHAR(255)
);

--CLEANING
DELETE 
FROM Customers
WHERE[Total Charges] IS NULL;


SELECT *
FROM customers
WHERE [Total Charges] IS NULL;


SELECT *
FROM customers
WHERE TRY_CAST([Total Charges] AS FLOAT) IS NULL;


SELECT *
FROM customers
WHERE [Total Charges] IS NULL OR [Monthly Charges] IS NULL;


SELECT *
FROM customers
WHERE [Tenure Months] < 0 OR [Tenure Months] > 1000;


-- Insight: Average revenue per customer
SELECT 
    ROUND(AVG([Monthly Charges]),2) AS avg_monthly_revenue
FROM customers;

-- Insight: Average customer lifetime value
SELECT 
    ROUND(AVG(CLTV),2) AS avg_cltv
FROM customers;

-- Insight: Percentage of high-risk customers
SELECT 
    ROUND(
        100.0 * SUM(CASE WHEN [Churn Score] > 80 THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS high_risk_percentage
FROM customers;

-- Insight: Revenue comparison between churned and retained customers
SELECT 
    [Churn Label],
    SUM([Monthly Charges]) AS total_revenue
FROM customers
GROUP BY [Churn Label];

-- Insight: Top 5 cities with highest churn count
SELECT TOP 5
    City,
    COUNT(*) AS churned_customers
FROM customers
WHERE [Churn Label] = 'Yes'
GROUP BY City
ORDER BY churned_customers DESC;


-- Insight: Overall churn rate and company baseline health
-- We calculate how many customers left vs total customers
SELECT 
    COUNT(*) AS total_customers,
    SUM(CASE WHEN [Churn Label] = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(
        100.0 * SUM(CASE WHEN [Churn Label] = 'Yes' THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS churn_rate_percentage
FROM customers;


-- Insight: How much revenue is lost due to churned customers
-- This helps understand financial impact of churn
SELECT 
    SUM(CLTV) AS total_company_value,
    SUM(CASE WHEN [Churn Label] = 'Yes' THEN CLTV ELSE 0 END) AS lost_revenue_due_to_churn
FROM customers;


-- Insight: Identify which contract type has highest churn rate
-- This shows customer commitment level impact on churn
SELECT 
    Contract,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN [Churn Label] = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        100.0 * SUM(CASE WHEN [Churn Label] = 'Yes' THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS churn_rate
FROM customers
GROUP BY Contract
ORDER BY churn_rate DESC;


-- Insight: Find if payment method affects churn behavior
SELECT 
    [Payment Method],
    COUNT(*) AS total_customers,
    SUM(CASE WHEN [Churn Label] = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        100.0 * SUM(CASE WHEN [Churn Label] = 'Yes' THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS churn_rate
FROM customers
GROUP BY [Payment Method]
ORDER BY churn_rate DESC;

-- Insight: Churn analysis by city
SELECT 
    City,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN [Churn Label] = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        100.0 * SUM(CASE WHEN [Churn Label] = 'Yes' THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS churn_rate
FROM customers
GROUP BY City
ORDER BY City ;

-- Insight: Identify main reasons why customers are leaving
SELECT 
    [Churn Reason],
    COUNT(*) AS frequency
FROM customers
WHERE [Churn Label] = 'Yes'
GROUP BY [Churn Reason]
ORDER BY frequency DESC;

-- Insight: Identify customers who are both valuable and at risk of leaving
SELECT 
    CLTV,
    [Churn Score],
    CASE 
        WHEN CLTV > 5000 AND [Churn Score] > 80 THEN 'CRITICAL (High Value + High Risk)'
        WHEN CLTV > 5000 THEN 'High Value'
        WHEN [Churn Score] > 80 THEN 'High Risk'
        ELSE 'Normal'
    END AS [customer segment]
FROM customers;

-- Insight: Which internet service type causes higher churn
SELECT 
    [Internet Service],
    COUNT(*) AS total_customers,
    SUM(CASE WHEN [Churn Label] = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        100.0 * SUM(CASE WHEN [Churn Label] = 'Yes' THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS churn_rate
FROM customers
GROUP BY [Internet Service]
ORDER BY churn_rate DESC;
