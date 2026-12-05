-- 8. Payment types and installments vs order value
WITH distinct_orders AS(
SELECT order_id,payment_type,payment_installments,
ROUND(SUM(payment_value),2) AS TOTAL_ORDER_VALUE
FROM olist_order_payments_dataset 
GROUP BY order_id,payment_type,payment_installments
)
SELECT payment_type,payment_installments,
ROUND(SUM(TOTAL_ORDER_VALUE), 2) AS TOTAL_PAYMENT_VALUE,
COUNT(DISTINCT order_id)AS TOTAL_ORDERS,
ROUND(SUM(TOTAL_ORDER_VALUE)/COUNT(DISTINCT order_id),2) AS AVG_PAYMENT_VALUE
FROM distinct_orders
GROUP BY payment_type,payment_installments
ORDER BY AVG_PAYMENT_VALUE DESC 
