-- 5. Repeat purchase rate
WITH  Repeat_purchase AS(
SELECT C.customer_unique_id,COUNT(*) AS REPEATED,
(CASE WHEN COUNT(*) >1 THEN 'REPEATED' ELSE 'NOT REPEATED' END) AS REPEAT_STATUS
FROM olist_orders_dataset AS O
JOIN olist_customers_dataset AS C
ON C.customer_id=O.customer_id
GROUP BY C.customer_unique_id
),
Repeat_purchase_STATUS AS(
SELECT REPEAT_STATUS,COUNT(*) AS COUNT_
FROM Repeat_purchase
GROUP BY REPEAT_STATUS
)
SELECT REPEAT_STATUS,COUNT_,
ROUND(SUM(COUNT_) OVER(PARTITION BY REPEAT_STATUS)*100/SUM(COUNT_)OVER(),2) AS Repeat_purchase_rate
FROM Repeat_purchase_STATUS;