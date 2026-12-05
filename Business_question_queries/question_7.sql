-- 7. Revenue and AVG delivery time by state
WITH Revenue_by_state AS(
SELECT C.customer_state,
ROUND(SUM(I.price),2) AS REVENUE
FROM olist_order_delivered AS O
JOIN olist_order_items_dataset AS I
ON O.order_id=I.order_id
JOIN olist_customers_dataset AS C 
ON C.customer_id=O.customer_id
GROUP BY C.customer_state
),
delivery_time_by_state AS(
SELECT C.customer_state,
ROUND(AVG(DATEDIFF(DATE(order_delivered_customer_date),DATE(order_purchase_timestamp)))) AS AVG_delivery_time_DAYS
FROM olist_order_delivered AS O
JOIN olist_customers_dataset AS C 
ON C.customer_id=O.customer_id
GROUP BY C.customer_state
)
SELECT R.customer_state,D.AVG_delivery_time_DAYS,R.REVENUE
FROM delivery_time_by_state AS D
JOIN Revenue_by_state AS R
ON R.customer_state=D.customer_state;