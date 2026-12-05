-- 3. Top 10% of customers and their revenue share. 
WITH customers AS (
SELECT C.customer_unique_id,SUM(I.price) AS revenue,
NTILE(10) OVER(ORDER BY SUM(I.price) DESC) AS CUSTOMER_NTILE
FROM olist_order_items_dataset AS I
JOIN olist_order_delivered AS O
ON O.order_id=I.order_id
JOIN olist_customers_dataset AS C
ON C.customer_id=O.customer_id
GROUP BY C.customer_unique_id
)
SELECT CUSTOMER_NTILE,COUNT(*) AS num_of_customers,
ROUND(SUM(revenue), 2) AS decile_revenue,
ROUND(100 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 2) AS revenue_share_pct
FROM customers
GROUP BY CUSTOMER_NTILE
ORDER BY CUSTOMER_NTILE;
