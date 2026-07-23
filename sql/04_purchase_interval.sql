-- 购买间隔分布：流失阈值的推导依据
WITH gaps AS (
    SELECT CustomerID,
           CAST(julianday(OrderDate)
                - julianday(LAG(OrderDate) OVER (PARTITION BY CustomerID
                                                 ORDER BY OrderDate)) AS INT) AS gap_days
    FROM orders
),
valid AS (
    SELECT gap_days,
           NTILE(100) OVER (ORDER BY gap_days) AS pct
    FROM gaps WHERE gap_days IS NOT NULL
)
SELECT pct AS percentile, MAX(gap_days) AS gap_days
FROM valid
WHERE pct IN (50, 75, 85, 90, 95)
GROUP BY pct ORDER BY pct;