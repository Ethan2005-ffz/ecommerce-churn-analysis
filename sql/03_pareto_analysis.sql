-- 帕累托分析：前20%客户贡献多少营收
WITH cust AS (
    SELECT CustomerID, SUM(OrderAmount) AS total
    FROM orders GROUP BY CustomerID
),
ranked AS (
    SELECT CustomerID, total,
           ROW_NUMBER() OVER (ORDER BY total DESC) AS rn,
           COUNT(*)    OVER ()                     AS n_cust,
           SUM(total)  OVER (ORDER BY total DESC)  AS cum_value,
           SUM(total)  OVER ()                     AS all_value
    FROM cust
)
SELECT CASE
         WHEN rn <= n_cust * 0.2 THEN 'Top 20%'
         WHEN rn <= n_cust * 0.5 THEN 'Top 20-50%'
         ELSE 'Bottom 50%'
       END AS tier,
       COUNT(*) AS customers,
       ROUND(SUM(total), 2) AS revenue,
       ROUND(100.0 * SUM(total) / MAX(all_value), 1) AS revenue_pct
FROM ranked
GROUP BY tier
ORDER BY revenue DESC;