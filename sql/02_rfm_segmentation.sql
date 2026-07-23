-- RFM 客户分层：五分位打分并映射到业务分群
WITH base AS (
    SELECT CustomerID,
           CAST(julianday('2011-12-09') - julianday(MAX(OrderDate)) AS INT) AS recency,
           COUNT(DISTINCT Invoice) AS frequency,
           ROUND(SUM(OrderAmount), 2) AS monetary
    FROM orders
    GROUP BY CustomerID
),
scored AS (
    SELECT *,
           NTILE(5) OVER (ORDER BY recency DESC) AS r_score,
           NTILE(5) OVER (ORDER BY frequency)    AS f_score,
           NTILE(5) OVER (ORDER BY monetary)     AS m_score
    FROM base
)
SELECT CASE
         WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN '重要价值客户'
         WHEN r_score <= 2 AND f_score >= 4 AND m_score >= 4 THEN '重要挽留客户'
         WHEN r_score >= 4 AND f_score <= 2                  THEN '新客户'
         WHEN r_score <= 2 AND f_score <= 2                  THEN '流失客户'
         ELSE '一般客户'
       END AS segment,
       COUNT(*)                    AS customers,
       ROUND(AVG(recency), 1)      AS avg_recency,
       ROUND(AVG(frequency), 1)    AS avg_frequency,
       ROUND(SUM(monetary), 2)     AS total_value,
       ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS value_pct
FROM scored
GROUP BY segment
ORDER BY total_value DESC;