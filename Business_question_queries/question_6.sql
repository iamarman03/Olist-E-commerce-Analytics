-- 6. Time between first and second orders.
WITH CUSTOMER_ORDERS AS (
    SELECT
        C.customer_unique_id,
        O.order_purchase_timestamp,
        ROW_NUMBER() OVER (
            PARTITION BY C.customer_unique_id
            ORDER BY O.order_purchase_timestamp
        ) AS RN,
        LEAD(O.order_purchase_timestamp) OVER (
            PARTITION BY C.customer_unique_id
            ORDER BY O.order_purchase_timestamp
        ) AS SECOND_ORDER_DATE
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