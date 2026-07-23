-- 月度经营指标：GMV、订单数、活跃客户、客单价、环比
WITH monthly AS (
    SELECT substr(OrderDate, 1, 7)            AS month,
           SUM(OrderAmount)                   AS gmv,
           COUNT(DISTINCT Invoice)            AS order_cnt,
           COUNT(DISTINCT CustomerID)         AS customer_cnt
    FROM orders
    GROUP BY month
)
SELECT month,
       ROUND(gmv, 2)                          AS gmv,
       order_cnt,
       customer_cnt,
       ROUND(gmv / order_cnt, 2)              AS aov,
       ROUND(100.0 * (gmv - LAG(gmv) OVER (ORDER BY month))
             / LAG(gmv) OVER (ORDER BY month), 1) AS gmv_mom_pct
FROM monthly
ORDER BY month;