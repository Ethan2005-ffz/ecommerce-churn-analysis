-- 退货行为与客户价值的关系
WITH cust AS (
    SELECT o.CustomerID,
           COUNT(DISTINCT o.Invoice) AS order_cnt,
           SUM(o.OrderAmount)        AS total_value
    FROM orders o GROUP BY o.CustomerID
),
ret AS (
    SELECT CustomerID, COUNT(DISTINCT Invoice) AS return_cnt
    FROM returns GROUP BY CustomerID
),
joined AS (
    SELECT c.CustomerID, c.order_cnt, c.total_value,
           COALESCE(r.return_cnt, 0) AS return_cnt,
           1.0 * COALESCE(r.return_cnt, 0) / c.order_cnt AS return_rate,
           NTILE(4) OVER (ORDER BY c.total_value) AS value_quartile
    FROM cust c LEFT JOIN ret r ON c.CustomerID = r.CustomerID
)
SELECT value_quartile,
       COUNT(*)                        AS customers,
       ROUND(AVG(order_cnt), 1)        AS avg_orders,
       ROUND(AVG(total_value), 2)      AS avg_value,
       ROUND(AVG(return_rate), 3)      AS avg_return_rate
FROM joined
GROUP BY value_quartile ORDER BY value_quartile;