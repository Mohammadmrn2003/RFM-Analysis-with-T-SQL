
-- RFM Segmentation with T-SQL

-- تعیین وزن هر یک از شاخص‌های 
-- (RFM)

DECLARE @R_S FLOAT = 1.6666;
DECLARE @F_S FLOAT = 1.6666;
DECLARE @M_S FLOAT = 1.6666;

-- استخراج اطلاعات سفارش‌ها
WITH SOH AS
    (
        SELECT SalesOrderID
            ,OrderDate
            ,CustomerID
        FROM Sales.SalesOrderHeader
    ),
-- استخراج جزئیات سفارش‌ها و مبلغ هر ردیف
SOD AS
    (
        SELECT SalesOrderID
            ,SalesOrderDetailID
            ,LineTotal
        FROM Sales.SalesOrderDetail
    ),
-- محاسبه مقادیر اولیه RFM برای هر مشتری
RFM AS
    (
        SELECT CustomerID
            ,DATEDIFF(DAY,MAX(OrderDate),GETDATE()) AS Recency
            ,COUNT(DISTINCT SOH.SalesOrderID) AS Frequency
            ,SUM(LineTotal) AS Monetary
        FROM SOH
        LEFT JOIN SOD ON (SOH.SalesOrderID = SOD.SalesOrderID)
        GROUP BY SOH.CustomerID
    ),
-- رتبه‌بندی مشتریان بر اساس هر شاخص
RANK_RFM AS
    (
        SELECT *
            ,RANK() OVER(ORDER BY Recency ASC) AS R_RANK
            ,RANK() OVER(ORDER BY Frequency DESC) AS F_RANK
            ,RANK() OVER(ORDER BY Monetary DESC) AS M_RANK
        FROM RFM
    ),
-- نرمال‌سازی رتبه‌های R و F و مقدار Monetary
NORMAL_RANK_RFM AS
    (
        SELECT *
            ,ROUND(CAST(MAX(R_RANK) OVER() - R_RANK + 1 AS FLOAT) / MAX(R_RANK) OVER(), 4) AS Normal_R_Rank
            ,ROUND(CAST(MAX(F_RANK) OVER() - F_RANK + 1 AS FLOAT) / MAX(F_RANK) OVER(), 4) AS Normal_F_Rank
            ,(LOG(1 + Monetary) - MIN(LOG(1 + Monetary)) OVER()) / NULLIF(MAX(LOG(1 + Monetary)) OVER() - MIN(LOG(1 + Monetary)) OVER(), 0) AS Normal_M_Rank
            FROM RANK_RFM
    ),
-- محاسبه امتیاز وزنی هر شاخص
CALCULATED_RFM AS
    (
        SELECT CustomerID
                ,Recency
                ,Frequency
                ,Monetary
                ,ROUND(Normal_R_Rank * @R_S,4) AS R_SCORE
                ,ROUND(Normal_F_Rank * @F_S,4) AS F_SCORE
                ,ROUND(Normal_M_Rank * @M_S,4) AS M_SCORE
        FROM NORMAL_RANK_RFM
    ),
-- محاسبه امتیاز نهایی RFM
RFM_SCORE_T AS
    (
        SELECT *
                ,ROUND(R_SCORE+F_SCORE+M_SCORE,4) AS RFM_SCORE
        FROM CALCULATED_RFM
    )
-- تعیین بخش مشتری بر اساس امتیاز نهایی
SELECT *
        ,CASE WHEN RFM_SCORE > 4.5 THEN 'High Value'
              WHEN RFM_SCORE > 3.5 THEN 'Medium Value'
              WHEN RFM_SCORE > 2.5 THEN 'Low Value'
              WHEN RFM_SCORE > 1.5 THEN 'Inactive'
              ELSE 'Lost'
              END AS ClustersName
FROM RFM_SCORE_T
ORDER BY RFM_SCORE DESC
