-- 2. Top categories by revenue and how concentrated it is.
WITH Top_categories as(
SELECT P.product_category_name,
ROUND(SUM(O.price),2) AS revenue
FROM olist_order_items_dataset AS O
JOIN olist_products_dataset AS P
ON O.product_id=P.product_id
GROUP BY P.product_category_name)
SELECT C.product_category_name,T.product_category_name_english  AS CATEGORY,C.revenue,
ROUND(revenue/SUM(C.revenue)OVER()*100,2)AS REVENUE_PERCENTAGE,
ROUND(
	SUM(C.revenue)OVER(ORDER BY C.revenue DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)/SUM(C.revenue)OVER()*100,2
    )AS CUMULATIVE_REVENUE_PERCENTAGE
FROM Top_categories AS C
JOIN product_category_name_translation AS T 
ON C.product_category_name=T.product_category_name
ORDER BY revenue DESC;