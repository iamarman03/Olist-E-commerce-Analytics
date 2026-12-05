-- 4. Late deliveries and their effect on review scores.
SELECT 
(CASE WHEN DATE(order_estimated_delivery_date)<DATE(order_delivered_customer_date)
	 THEN 'LATE DELIVERY'
     ELSE 'ON TIME' END) AS DELIVERY_STATUS,
COUNT(*) AS ORDERS,
ROUND(AVG(R.review_score),2) AS AVG_REVIEW_SCORE
FROM olist_order_delivered AS O
JOIN olist_order_reviews_dataset AS R
ON O.order_id=R.order_id
GROUP BY DELIVERY_STATUS;