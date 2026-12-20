Easy Levels: 
1. SELECT account_id, SUM(CASE WHEN transaction_type = 'Deposit' THEN amount ELSE (-amount) END)
FROM transactions
GROUP BY account_id

2. SELECT
  app_id,
  ROUND(100.0 * SUM(CASE 
    WHEN event_type = 'click' THEN 1 ELSE 0 END) 
  / SUM(CASE 
    WHEN event_type = 'impression' THEN 1 ELSE 0 END), 2) AS ctr_rate
FROM events
WHERE timestamp >= '2022-01-01' 
  AND timestamp < '2023-01-01'
GROUP BY app_id;

Medium Levels:
1. WITH cte AS (SELECT *
FROM customer_contracts
JOIN products
ON customer_contracts.product_id = products.product_id)


SELECT customer_id
FROM cte
GROUP BY customer_id
HAVING COUNT(DISTINCT product_category) = 3;


Hard Levels: