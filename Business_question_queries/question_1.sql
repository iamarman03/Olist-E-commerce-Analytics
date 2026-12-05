-- 1. Monthly revenue and month-over-month growth.
WITH  Monthly_revenue AS(
SELECT YEAR(O.order_purchase_timestamp) AS YEAR_,
MONTH(O.order_purchase_timestamp)AS MONTH_,
ROUND(SUM(I.price),2) AS revenue
FROM olist_order_items_dataset AS I
JOIN olist_order_delivered AS O
ON O.order_id=I.order_id
WHERE DATE(order_purchase_timestamp) >= '2017-01-01' 
AND DATE(order_purchase_timestamp)<= '2018-08-31'
GROUP BY YEAR(O.order_purchase_timestamp),MONTH(O.order_purchase_timestamp)
)
SELECT YEAR_,MONTH_,revenue,
revenue-LAG(revenue)OVER(ORDER BY YEAR_,MONTH_) AS month_growth,
ROUND(
100 * (revenue - LAG(revenue) OVER (ORDER BY YEAR_, MONTH_))/ LAG(revenue) OVER (ORDER BY YEAR_, MONTH_), 1) AS growth_pct
FROM  Monthly_revenue
ORDER BY YEAR_, MONTH_;