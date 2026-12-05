CREATE DATABASE olist;

USE olist;

show tables;


DESCRIBE olist_sellers_dataset;
DESCRIBE product_category_name_translation;
DESCRIBE olist_orders_dataset;
DESCRIBE olist_order_items_dataset;
DESCRIBE olist_customers_dataset;
DESCRIBE olist_geolocation_dataset;
DESCRIBE olist_order_payments_dataset;
DESCRIBE olist_order_reviews_dataset;
DESCRIBE olist_products_dataset;


-- Changing the datatype of columns containing Date and Time for the Table - "olist_orders_dataset"
SELECT * FROM olist_orders_dataset;
ALTER TABLE olist_orders_dataset
MODIFY COLUMN order_purchase_timestamp DATETIME,
MODIFY COLUMN order_approved_at DATETIME,
MODIFY COLUMN order_delivered_carrier_date DATETIME,
MODIFY COLUMN order_delivered_customer_date DATETIME,
MODIFY COLUMN order_estimated_delivery_date DATETIME;

DESCRIBE olist_orders_dataset;

-- ****************
-- PREPROCESSING
-- ****************

-- TASK-1: Changing the datatype of columns containing Date and Time for the Table - "olist_order_items_dataset"
ALTER TABLE olist_order_items_dataset
MODIFY COLUMN shipping_limit_date DATETIME;

DESCRIBE olist_order_items_dataset;


-- Changing the datatype of columns containing Date and Time for the Table - "olist_order_reviews_dataset"
ALTER TABLE olist_order_reviews_dataset
MODIFY COLUMN review_creation_date DATETIME,
MODIFY COLUMN review_answer_timestamp DATETIME;

DESCRIBE olist_order_reviews_dataset;


-- These are the columns in the OLIST Database that have DATETIME datatype;
SELECT TABLE_NAME,COLUMN_NAME,DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'olist'
AND DATA_TYPE = 'datetime'
ORDER BY TABLE_NAME, COLUMN_NAME;


-- TASK-2: Data quality;  Table that we checked contains Null. Others either don't contain or they are irrelivent.
-- for olist_orders_dataset;
SELECT
SUM(CASE WHEN order_purchase_timestamp IS NULL THEN 1 ELSE 0 END)AS order_purchase_timestamp,
SUM(CASE WHEN order_approved_at IS NULL THEN 1 ELSE 0 END) AS order_approved_at,
SUM(CASE WHEN order_delivered_carrier_date IS NULL THEN 1 ELSE 0 END) AS order_delivered_carrier_date,
SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END) AS order_delivered_customer_date,
SUM(CASE WHEN order_estimated_delivery_date IS NULL THEN 1 ELSE 0 END) AS order_estimated_delivery_date
FROM olist_orders_dataset;


-- for olist_order_items_dataset
SELECT 
SUM(CASE WHEN shipping_limit_date IS NULL THEN 1 ELSE 0 END)AS shipping_limit_date,
SUM(CASE WHEN freight_value IS NULL THEN 1 ELSE 0 END)AS freight_value,
SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END)AS price
FROM olist_order_items_dataset;


-- FOR olist_order_reviews_dataset
SELECT 
SUM(CASE WHEN review_score IS NULL THEN 1 ELSE 0 END)AS review_score,
SUM(CASE WHEN review_comment_title IS NULL THEN 1 ELSE 0 END)AS review_comment_title,
SUM(CASE WHEN review_comment_message IS NULL THEN 1 ELSE 0 END)AS review_comment_message,
SUM(CASE WHEN review_creation_date IS NULL THEN 1 ELSE 0 END)AS review_creation_date,
SUM(CASE WHEN review_answer_timestamp IS NULL THEN 1 ELSE 0 END)AS review_answer_timestamp
FROM olist_order_reviews_dataset;


-- for olist_products_dataset
SELECT 
SUM(CASE WHEN product_category_name IS NULL THEN 1 ELSE 0 END)AS product_category_name,
SUM(CASE WHEN product_photos_qty IS NULL THEN 1 ELSE 0 END)AS product_photos_qty,
SUM(CASE WHEN product_weight_g IS NULL THEN 1 ELSE 0 END)AS product_weight_g
FROM olist_products_dataset;



-- Task 3: checking Duplicates:
-- for  olist_sellers_dataset
SELECT review_id
FROM olist_order_reviews_dataset
GROUP BY review_id
HAVING COUNT(review_id)>1;


-- for olist_customers_dataset
SELECT customer_id
FROM olist_customers_dataset
GROUP BY customer_id
HAVING COUNT(customer_id)>1;


-- for olist_order_payments_dataset
SELECT order_id,payment_sequential
FROM olist_order_payments_dataset
GROUP BY order_id,payment_sequential
HAVING COUNT(*)>1;



-- for olist_order_items_dataset
SELECT order_item_id,order_id
FROM olist_order_items_dataset
GROUP BY order_item_id,order_id
HAVING COUNT(*)>1;


-- for olist_geolocation_dataset
SELECT geolocation_zip_code_prefix,geolocation_lat,geolocation_lng,geolocation_city,geolocation_state,count(*)as total
FROM olist_geolocation_dataset
GROUP BY geolocation_zip_code_prefix,geolocation_lat,geolocation_lng,geolocation_city,geolocation_state
HAVING COUNT(*)>1;



SELECT SUM(total - 1) AS duplicate_rows
FROM (
    SELECT COUNT(*) AS total
    FROM olist_geolocation_dataset
    GROUP BY
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state
    HAVING COUNT(*) > 1
) AS duplicates;


-- Creating another table(olist_geolocation_dataset_cleaned) for olist_geolocation_dataset without Duplicates;
CREATE TABLE olist_geolocation_dataset_cleaned AS
SELECT DISTINCT * FROM olist_geolocation_dataset;

SELECT count(*) FROM olist_geolocation_dataset_cleaned;



-- Task-4: There are different statuses of orders.
SELECT order_status
FROM olist_orders_dataset
GROUP BY order_status;



-- Creating table that contains the rows with only "Delivered" order_status;
CREATE TABLE olist_order_delivered AS 
SELECT * FROM olist_orders_dataset
WHERE order_status='delivered';

SELECT COUNT(*) FROM olist_order_delivered;




-- TASK-5: Adding primary Keys;
-- FOR olist_customers_dataset
ALTER TABLE olist_customers_dataset
MODIFY customer_id VARCHAR(35);

ALTER TABLE olist_customers_dataset
ADD PRIMARY KEY(customer_id);


-- FOR olist_order_items_dataset
ALTER TABLE olist_order_items_dataset
MODIFY order_id VARCHAR(35);

ALTER TABLE olist_order_items_dataset
ADD PRIMARY KEY(order_id,order_item_id);


-- FOR olist_order_payments_dataset
ALTER TABLE olist_order_payments_dataset
MODIFY order_id VARCHAR(35);

ALTER TABLE olist_order_payments_dataset
ADD PRIMARY KEY(order_id,payment_sequential);


-- FOR olist_order_reviews_dataset
ALTER TABLE olist_order_reviews_dataset
MODIFY review_id VARCHAR(100);

ALTER TABLE olist_order_reviews_dataset
ADD PRIMARY KEY(review_id);


-- FOR olist_orders_dataset
ALTER TABLE olist_orders_dataset
MODIFY order_id VARCHAR(35);

ALTER TABLE olist_orders_dataset
ADD PRIMARY KEY(order_id);


-- FOR olist_order_delivered
ALTER TABLE olist_order_delivered
MODIFY order_id VARCHAR(35);

ALTER TABLE olist_order_delivered
ADD PRIMARY KEY(order_id);


-- FOR product_category_name_translation
ALTER TABLE product_category_name_translation
MODIFY product_category_name VARCHAR(100);

ALTER TABLE product_category_name_translation
ADD PRIMARY KEY(product_category_name);


-- FOR olist_sellers_dataset
ALTER TABLE olist_sellers_dataset
MODIFY seller_id VARCHAR(35);

ALTER TABLE olist_sellers_dataset
ADD PRIMARY KEY(seller_id);


-- FOR olist_products_dataset
ALTER TABLE olist_products_dataset
MODIFY product_id VARCHAR(35);

ALTER TABLE olist_products_dataset
ADD PRIMARY KEY(product_id);



SELECT 
TABLE_NAME,
COLUMN_NAME,
CONSTRAINT_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA='olist' AND CONSTRAINT_NAME='PRIMARY';





-- TASK-6: Basic exploration;
-- 1. Find the total number of orders in each order status.
SELECT order_status,COUNT(*) AS NUM_OF_ORDERS
FROM olist_orders_dataset
GROUP BY order_status
ORDER BY NUM_OF_ORDERS DESC;



-- 2. Find the earliest and latest order purchase dates.
SELECT MAX(order_purchase_timestamp)AS LATEST,
MIN(order_purchase_timestamp)AS EARLIEST
FROM olist_orders_dataset;



-- 3. Find the top 5 product categories with the highest number of products.
SELECT product_category_name, COUNT(*)
FROM olist_products_dataset
GROUP BY product_category_name
ORDER BY COUNT(*) DESC
LIMIT 5;



-- 4. Calculate the average product price for each product category.
SELECT p.product_category_name, round(AVG(o.price),2) AS average_price
FROM olist_order_items_dataset AS o
JOIN olist_products_dataset AS p
ON o.product_id=p.product_id
GROUP BY p.product_category_name
ORDER BY average_price DESC;



-- 5. Find the top 10 customers who have placed the most orders.
SELECT C.customer_unique_id,COUNT(*)AS NUM_OF_ORDERS
FROM olist_orders_dataset AS O
JOIN olist_customers_dataset AS C
ON O.customer_id=C.customer_id
GROUP BY C.customer_unique_id
ORDER BY NUM_OF_ORDERS DESC
LIMIT 10;




-- 6. Calculate the total revenue generated by each month using delivered orders.
SELECT YEAR(order_purchase_timestamp)AS ORDER_YEAR,
MONTH(order_purchase_timestamp)AS ORDER_MONTH,
ROUND(SUM(payment_value),2)AS TOTAL_REVENUE,
COUNT(DISTINCT O.order_id)AS NUMBER_OF_ORDERS
FROM olist_order_delivered AS O
JOIN olist_order_payments_dataset AS P
ON O.order_id=P.order_id
GROUP BY YEAR(order_purchase_timestamp),MONTH(order_purchase_timestamp)
ORDER BY YEAR(order_purchase_timestamp),MONTH(order_purchase_timestamp);




-- 7. Find the top 10 sellers based on their total sales revenue.
SELECT seller_id,COUNT(DISTINCT order_id)AS num_of_orders,ROUND(SUM(price),2)AS total_revenue
FROM olist_order_items_dataset
GROUP BY seller_id
ORDER BY total_revenue DESC
LIMIT 10;



-- 8. Calculate the average review score for each product category.
SELECT P.product_category_name,AVG(R.review_score)AS AVG_REVIEW_SCORE
FROM olist_order_items_dataset AS O
JOIN olist_order_reviews_dataset AS R
ON O.order_id=R.order_id
JOIN olist_products_dataset AS P
ON O.product_id=P.product_id
GROUP BY P.product_category_name
ORDER BY AVG_REVIEW_SCORE DESC;



-- 9. Find the number of orders placed by customers from each state.
SELECT C.customer_state,COUNT(*) AS NUM_OF_ORDERS
FROM olist_customers_dataset AS C
JOIN olist_orders_dataset AS O
ON C.customer_id=O.customer_id
GROUP BY C.customer_state
ORDER BY NUM_OF_ORDERS DESC;



-- 10. Identify customers who have placed more than 2 orders.
SELECT C.customer_unique_id,COUNT(O.order_id) as num_of_orders
FROM olist_orders_dataset AS O
JOIN olist_customers_dataset AS C
ON C.customer_id=O.customer_id
GROUP BY C.customer_unique_id
HAVING num_of_orders>2
ORDER BY num_of_orders DESC;




-- 11. Find the orders that were placed in 2017 and count the total number of orders placed in each month.
SELECT MONTH(order_purchase_timestamp),COUNT(*) AS NUM_OF_ORDERS
FROM olist_orders_dataset
WHERE YEAR(order_purchase_timestamp)=2017
GROUP BY MONTH(order_purchase_timestamp)
ORDER BY MONTH(order_purchase_timestamp);



-- 12. Find the top 10 products (by `product_id) that generated the highest total revenue.
SELECT O.product_id,ROUND(SUM(O.price),2) AS total_revenue
FROM olist_order_items_dataset AS O 
GROUP BY O.product_id
ORDER BY total_revenue DESC
LIMIT 10;



-- 13. Find the customers who have never placed an order.
SELECT c.customer_unique_id
FROM olist_customers_dataset c
LEFT JOIN olist_orders_dataset o
ON c.customer_id = o.customer_id
WHERE o.customer_id IS NULL;



-- 14. Calculate the total number of orders and the average order payment value for each payment type.
SELECT P.payment_type,
COUNT(DISTINCT P.order_id) AS num_of_orders,
ROUND(AVG(P.payment_value), 2) AS avg_payment_value
FROM olist_order_payments_dataset AS P
JOIN olist_orders_dataset AS O
ON P.order_id=O.order_id
GROUP BY P.payment_type;



-- 15. Find the sellers whose total revenue is greater than the average revenue generated by all sellers.
SELECT S.seller_id,ROUND(SUM(S.price),2) AS REVENUE
FROM olist_order_items_dataset AS S
GROUP BY S.seller_id
HAVING SUM(S.price)>(
	SELECT AVG(seller_revenue)
		FROM(
		SELECT SUM(price) AS seller_revenue
		FROM olist_order_items_dataset
	GROUP BY seller_id
	) AS temp)
ORDER BY REVENUE DESC;



-- 16. Categorize orders into three groups based on their total payment value:    Find the number of orders in each category.
--     * Low – less than 100
--     * Medium – between 100 and 500
--     * High – greater than 500
WITH order_payments AS (
SELECT
	order_id,
	SUM(payment_value) AS total_payment
FROM olist_order_payments_dataset
GROUP BY order_id
)
SELECT
	(CASE
        WHEN total_payment < 100 THEN 'Low'
        WHEN total_payment BETWEEN 100 AND 500 THEN 'Medium'
        ELSE 'High'
	END) AS payment_category,
COUNT(*) AS total_orders
FROM order_payments
GROUP BY payment_category;



-- 17. Find the top 3 product categories with the highest average product freight value (freight_value).
SELECT product_category_name,ROUND(AVG(freight_value),2) AS avg_freight_value
FROM olist_order_items_dataset AS O
JOIN olist_products_dataset AS P
ON O.product_id=P.product_id
GROUP BY product_category_name
ORDER BY avg_freight_value DESC
LIMIT 3;




-- 18. Find customers who have placed at least one order that was delivered late. 
SELECT DISTINCT customer_id
FROM olist_order_delivered 
WHERE order_estimated_delivery_date<order_delivered_customer_date;



-- 19. Find the monthly revenue and the cumulative revenue over time using delivered orders.
WITH monthly AS (
SELECT YEAR(O.order_purchase_timestamp) AS year_,
MONTH(O.order_purchase_timestamp) AS month_,
SUM(I.price) AS monthly_revenue
FROM olist_order_delivered AS O
JOIN olist_order_items_dataset AS I ON O.order_id = I.order_id
GROUP BY YEAR(O.order_purchase_timestamp), MONTH(O.order_purchase_timestamp)
)
SELECT year_, month_,
ROUND(monthly_revenue, 2) AS monthly_revenue,
ROUND(SUM(monthly_revenue) OVER (ORDER BY year_, month_), 2) AS cumulative_revenue
FROM monthly
ORDER BY year_, month_;




-- 20. Rank sellers based on their total revenue and display the top 10 sellers using a ranking function.
SELECT seller_id,
ROUND(SUM(price), 2) AS total_revenue,
RANK() OVER (ORDER BY SUM(price) DESC) AS revenue_rank
FROM olist_order_items_dataset
GROUP BY seller_id
ORDER BY revenue_rank
LIMIT 10;



-- 21. Calculate the total revenue for each month using a CTE. Consider only delivered orders.
WITH MONTHLY_REVENUE AS(
SELECT YEAR(order_purchase_timestamp) AS ORDER_YEAR,
MONTH(order_purchase_timestamp)AS ORDER_MONTH,
ROUND(SUM(payment_value),2)AS TOTAL_REVENUE
FROM olist_order_delivered AS O
JOIN olist_order_payments_dataset AS P
ON O.order_id=P.order_id
GROUP BY  YEAR(order_purchase_timestamp),MONTH(order_purchase_timestamp)
ORDER BY YEAR(order_purchase_timestamp),MONTH(order_purchase_timestamp)
)
SELECT * FROM MONTHLY_REVENUE;
 
 
 
 
-- 22. Find customers who placed more than one order. Display their customer_unique_id and total number of orders.
WITH CUMSTOMERS AS (
SELECT C.customer_unique_id,COUNT(*)
FROM olist_orders_dataset AS O
JOIN olist_customers_dataset AS C
ON O.customer_id=C.customer_id
GROUP BY C.customer_unique_id
HAVING COUNT(*)>1
)
SELECT * FROM CUMSTOMERS; 
 
 
 
-- 23. Display only sellers whose revenue is greater than the average revenue across all sellers. 
WITH average_revenue AS(
	SELECT ROUND(AVG(SUM_PRICE),2) AS AVG_REVENUE
	FROM(
		SELECT seller_id,SUM(price) AS SUM_PRICE
		FROM olist_order_items_dataset
		GROUP BY seller_id) AS T
)
SELECT seller_id,ROUND(SUM(price),2) AS  seller_revenue
FROM olist_order_items_dataset
GROUP BY seller_id
HAVING seller_revenue>(
	SELECT AVG_REVENUE
    FROM average_revenue
)ORDER BY seller_revenue DESC;



-- 24. Calculate monthly revenue and display the previous month’s revenue alongside the current month’s revenue.
SELECT *,
LAG(monthly_revenue) OVER(ORDER BY ORDER_YEAR,ORDER_MONTH) AS PREV_MONTH
FROM
(SELECT YEAR(O.order_purchase_timestamp)AS ORDER_YEAR,
MONTH(O.order_purchase_timestamp)AS ORDER_MONTH,
ROUND(SUM(price),2)AS monthly_revenue
FROM olist_orders_dataset AS O
JOIN olist_order_items_dataset AS P
ON O.order_id=P.order_id
GROUP BY YEAR(O.order_purchase_timestamp),MONTH(O.order_purchase_timestamp)
)AS T
ORDER BY ORDER_YEAR,ORDER_MONTH;



-- 25. For each customer, display their order date and the date of their previous order. Consider customer placed multiple orders.
WITH placed_multiple AS(
SELECT C.customer_unique_id,DATE(O.order_purchase_timestamp) AS DATE_,
ROW_NUMBER() OVER(PARTITION BY C.customer_unique_id ORDER BY DATE(O.order_purchase_timestamp)) AS REPEATED,
LAG(DATE(O.order_purchase_timestamp)) OVER(PARTITION BY C.customer_unique_id ORDER BY DATE(O.order_purchase_timestamp)) AS PREV_DATE
FROM olist_customers_dataset AS C
JOIN olist_orders_dataset AS O
ON O.customer_id=C.customer_id
)
SELECT customer_unique_id,DATE_,PREV_DATE FROM placed_multiple
WHERE REPEATED>1;
 
 

-- 26. Calculate monthly revenue and calculate the percentage change in revenue compared with the previous month. 
WITH monthly_revenue AS(
SELECT YEAR(order_purchase_timestamp)AS YEAR_,
MONTH(order_purchase_timestamp)AS MONTH_,
ROUND(SUM(P.payment_value),2) AS REVENUE
FROM olist_order_payments_dataset AS P
JOIN olist_orders_dataset AS O
ON O.order_id=P.order_id
GROUP BY YEAR(order_purchase_timestamp),MONTH(order_purchase_timestamp)
ORDER BY YEAR(order_purchase_timestamp),MONTH(order_purchase_timestamp)
)
SELECT YEAR_,MONTH_,REVENUE,LAG(REVENUE) OVER(ORDER BY YEAR_,MONTH_)AS PREV_MON,
ROUND(((REVENUE-LAG(REVENUE) OVER(ORDER BY YEAR_,MONTH_))/LAG(REVENUE) OVER(ORDER BY YEAR_,MONTH_))*100,2) AS percentage_change
FROM  monthly_revenue;
 
 

-- 27. Calculate each customer’s total spending and divide customers into 4 groups, based on total spending from highest to lowest. 
WITH total_spending AS (
SELECT  C.customer_unique_id,SUM(P.payment_value)AS SPENDING
FROM olist_orders_dataset AS O
JOIN olist_customers_dataset AS C
ON O.customer_id=C.customer_id
JOIN olist_order_payments_dataset AS P
ON O.order_id=P.order_id
GROUP BY C.customer_unique_id)
SELECT  customer_unique_id,SPENDING,
NTILE(4) OVER(ORDER BY SPENDING DESC) AS BUCKET
FROM total_spending;
 


-- 28. Calculate total revenue for each seller and divide sellers into 5 performance groups, from highest revenue to lowest. 
WITH total_revenue AS(
SELECT O.seller_id,SUM(O.price)AS REVENUE
FROM olist_order_items_dataset AS O
GROUP BY O.seller_id
)
SELECT seller_id,REVENUE,
NTILE(5) OVER(ORDER BY REVENUE DESC) AS BUCKET
FROM total_revenue;
 


-- ****************************************************************************************************
-- BUSSINESS QUESTIONS
-- ****************************************************************************************************

-- 1. Monthly revenue and month-over-month growth.
WITH  Monthly_revenue AS(
SELECT YEAR(O.order_purchase_timestamp) AS YEAR_,
MONTH(O.order_purchase_timestamp)AS MONTH_,
ROUND(SUM(I.price),2) AS revenue
FROM olist_order_items_dataset AS I
JOIN olist_order_delivered AS O
ON O.order_id=I.order_id
GROUP BY YEAR(O.order_purchase_timestamp),MONTH(O.order_purchase_timestamp)
)
SELECT YEAR_,MONTH_,revenue,
revenue-LAG(revenue)OVER(ORDER BY YEAR_,MONTH_) AS month_growth,
ROUND(
100 * (revenue - LAG(revenue) OVER (ORDER BY YEAR_, MONTH_))/ LAG(revenue) OVER (ORDER BY YEAR_, MONTH_), 1
) AS mom_growth_pct
FROM  Monthly_revenue;
 
 
 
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
SELECT CUSTOMER_NTILE,COUNT(*) AS customers,
ROUND(SUM(revenue), 2) AS decile_revenue,
ROUND(100 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 2) AS revenue_share_pct
FROM customers
GROUP BY CUSTOMER_NTILE
ORDER BY CUSTOMER_NTILE;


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
 
 
 
-- 6. Time between first and second orders.
WITH CUSTOMER_ORDERS AS (
SELECT
C.customer_unique_id,
O.order_purchase_timestamp,
ROW_NUMBER() OVER(PARTITION BY C.customer_unique_id ORDER BY O.order_purchase_timestamp) AS RN,
LEAD(O.order_purchase_timestamp) OVER(PARTITION BY C.customer_unique_id ORDER BY O.order_purchase_timestamp) AS SECOND_ORDER_DATE
FROM olist_orders_dataset O
JOIN olist_customers_dataset C
ON O.customer_id = C.customer_id
),
TIME_INTERVAL AS (
SELECT
customer_unique_id,
DATEDIFF(SECOND_ORDER_DATE, order_purchase_timestamp) AS DATE_INTERVAL
FROM CUSTOMER_ORDERS
WHERE RN = 1
AND SECOND_ORDER_DATE IS NOT NULL
)
SELECT
    CASE
        WHEN DATE_INTERVAL = 0 THEN '0 (same day)'
        WHEN DATE_INTERVAL <= 30 THEN '1-30'
        WHEN DATE_INTERVAL <= 90 THEN '31-90'
        WHEN DATE_INTERVAL <= 180 THEN '91-180'
        ELSE '180+'
    END AS GAP_BUCKET,
COUNT(*) AS CUSTOMERS
FROM TIME_INTERVAL
GROUP BY GAP_BUCKET; 
 
 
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
ORDER BY AVG_PAYMENT_VALUE DESC;
 