Easy Levels: 
1. SELECT account_id, SUM(CASE WHEN transaction_type = 'Deposit' THEN amount ELSE (-amount) END)
FROM transactions
GROUP BY account_id;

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

3. WITH cte AS (SELECT employees.employee_id, 
COUNT(DISTINCT queries.query_id) AS distinct_queries
FROM employees
LEFT JOIN queries
ON queries.employee_id = employees.employee_id
AND query_starttime >= '07/01/2023 00:00:00'
AND query_starttime <= '09/30/2023 23:59:59'
GROUP BY employees.employee_id)

SELECT DISTINCT distinct_queries, COUNT(employee_id) AS employee_count
FROM cte
GROUP BY distinct_queries
ORDER BY distinct_queries ASC;

4.SELECT ROUND((SUM(item_count * order_occurrences) / SUM(order_occurrences))::numeric, 1) AS mean
FROM items_per_order;

5. SELECT manufacturer, COUNT(DISTINCT product_id) AS drug_count, SUM(cogs - total_sales)
FROM pharmacy_sales
WHERE (cogs - total_sales ) > 0
GROUP BY manufacturer
ORDER BY drug_count DESC;

6. WITH manufacturer_sales AS (
  SELECT
    manufacturer,
    TRUNC(ROUND(SUM(total_sales::numeric), -6) / 1000000) AS sales_millions
  FROM pharmacy_sales
  GROUP BY manufacturer
)
SELECT
  manufacturer,
  CONCAT('$', sales_millions, ' million') AS sales_mil
FROM manufacturer_sales
ORDER BY sales_millions DESC, manufacturer DESC;

7. WITH cte AS (SELECT DISTINCT policy_holder_id, COUNT(policy_holder_id) OVER (PARTITION BY policy_holder_id ORDER BY policy_holder_id ASC) as policy_count
FROM callers
ORDER BY policy_holder_id ASC)

SELECT SUM(CASE WHEN policy_count >= 3 THEN 1 ELSE 0 END)
FROM cte;

8. SELECT * 
FROM customers
WHERE LOWER(customer_name) LIKE '%son' AND age = 20 AND gender = 'Male'

9. SELECT * 
FROM ic_products





Medium Levels:
1. WITH cte AS (SELECT *
FROM customer_contracts
JOIN products
ON customer_contracts.product_id = products.product_id)

2. WITH cte AS (SELECT *, 
ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY transaction_date ASC)
FROM transactions)

SELECT user_id, spend, transaction_date
FROM cte
WHERE row_number = 3;


SELECT customer_id
FROM cte
GROUP BY customer_id
HAVING COUNT(DISTINCT product_category) = 3;

3. WITH cte AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY CAST(measurement_time AS DATE) ORDER BY measurement_time ASC) AS row_num, CAST(measurement_time AS DATE) AS measurement_day
FROM measurements)

SELECT measurement_day, SUM(CASE WHEN row_num % 2 = 1 THEN measurement_value END) AS odd_sum, 
SUM(CASE WHEN row_num % 2 = 0 THEN measurement_value END) AS even_sum
FROM cte
GROUP BY measurement_day
ORDER BY measurement_day ASC;

4. WITH cte AS (SELECT DISTINCT employee_id, name, salary
FROM employee
ORDER BY salary DESC)

SELECT salary as second_highest_salary
FROM cte
LIMIT 1
OFFSET 1;

5. WITH cte AS (SELECT age_bucket, SUM(time_spent) FILTER (WHERE activity_type IN ('open', 'send')) AS denom,
SUM(time_spent) FILTER (WHERE activity_type = 'open') AS time_spent_opening,
SUM(time_spent) FILTER (WHERE activity_type = 'send') AS time_spent_sending
FROM activities
LEFT JOIN age_breakdown
USING (user_id)
GROUP BY age_bucket)

SELECT age_bucket, 
ROUND((time_spent_sending / denom) * 100.0, 2) AS send_perc, 
ROUND((time_spent_opening / denom) * 100.0, 2) AS open_perc
FROM cte;

6. WITH cte AS (SELECT *, 
AVG(tweet_count) OVER (PARTITION BY user_id
    ORDER BY tweet_date ASC
    RANGE BETWEEN INTERVAL '2 day' PRECEDING AND CURRENT ROW) AS average

FROM tweets)

SELECT user_id, tweet_date, ROUND(average, 2) AS rolling_avg_3d
FROM cte;

7. WITH cte AS (SELECT category,
product,
SUM(spend) AS total_sum,
ROW_NUMBER() OVER (PARTITION BY category ORDER BY SUM(spend) DESC) AS rn
FROM product_spend
WHERE EXTRACT(YEAR FROM transaction_date) = 2022
GROUP BY category, product
ORDER BY category ASC, total_sum DESC)

SELECT category, product, total_sum
FROM cte
WHERE rn <= 2;

8. WITH cte AS (SELECT *, 
DENSE_RANK() OVER (PARTITION BY department_name ORDER BY salary DESC) as rank_num
FROM employee 
JOIN department
USING (department_id))

SELECT department_name, name, salary
FROM cte
WHERE rank_num <= 3
ORDER BY department_name ASC, salary DESC, name ASC;

9. WITH cte AS (SELECT COUNT(DISTINCT user_id) AS total_count,
SUM(CASE WHEN signup_action = 'Confirmed' THEN 1 ELSE 0 END) AS total_confirmed
FROM emails
LEFT JOIN texts
ON emails.email_id = texts.email_id)

SELECT ROUND((total_confirmed * 1.0 / total_count), 2) AS confirm_rate
FROM cte;

10. WITH first_cte AS (SELECT *,
RANK() OVER (PARTITION BY ticker ORDER BY open DESC) AS rank
FROM stock_prices),

second_cte AS (SELECT *,
RANK() OVER (PARTITION BY ticker ORDER BY open ASC) AS low_rank
FROM stock_prices)

SELECT first_cte.ticker, 
TO_CHAR(first_cte.date, 'Mon-YYYY') AS highest_mth,
first_cte.open AS highest_open, 
TO_CHAR(second_cte.date, 'Mon-YYYY') AS lowest_mth,
second_cte.open AS lowest_open
FROM first_cte
JOIN second_cte
USING (ticker)
WHERE rank = 1 AND low_rank = 1
ORDER BY ticker ASC;

11. WITH cte AS (SELECT user_id, song_id, song_plays
FROM songs_history

UNION ALL

SELECT user_id, song_id, COUNT(song_id) AS song_plays
FROM songs_weekly
WHERE DATE(listen_time) <= '2022-08-04'
GROUP BY user_id, song_id)

SELECT user_id, song_id, SUM(song_plays)
FROM cte
GROUP BY user_id, song_id
ORDER BY sum DESC;

12. WITH cte AS (SELECT *, 
DENSE_RANK () OVER (PARTITION BY category_name ORDER BY sales_quantity DESC, rating DESC)
FROM products
JOIN product_sales
ON products.product_id = product_sales.product_id
)

SELECT category_name, product_name
FROM cte
WHERE dense_rank = 1;

13. WITH daily_txns AS (
  SELECT
    user_id,
    transaction_date::date AS txn_date
  FROM transactions
  GROUP BY user_id, transaction_date::date
),
spree_check AS (
  SELECT
    user_id,
    txn_date,
    LEAD(txn_date, 2) OVER (PARTITION BY user_id ORDER BY txn_date) AS next_two_days
  FROM daily_txns
)
SELECT DISTINCT user_id
FROM spree_check
WHERE next_two_days - txn_date = 2
ORDER BY user_id ASC;

14. WITH cte AS (SELECT *, DENSE_RANK() OVER (ORDER BY order_occurrences DESC) as dr
FROM items_per_order)

SELECT item_count
FROM cte
WHERE dr = 1
ORDER BY item_count ASC;

15. WITH cte AS (SELECT COUNT(DISTINCT case_id) AS total_ids,
SUM(CASE WHEN call_category = 'n/a' OR call_category IS NULL THEN 1 ELSE 0 END) AS uncategorized
FROM callers)

SELECT ROUND((uncategorized * 1.0 / total_ids) * 100,1)
FROM cte;

16. WITH cte AS (SELECT COUNT(phone_info.caller_id) as total_id, 
SUM(CASE WHEN phone_info.country_id != receiver_info.country_id THEN 1 ELSE 0 END) as intern_call
FROM phone_calls
LEFT JOIN phone_info
ON phone_calls.caller_id = phone_info.caller_id
LEFT JOIN phone_info as receiver_info
ON phone_calls.receiver_id = receiver_info.caller_id)

SELECT ROUND((intern_call *1.0 / total_id) * 100, 1)
FROM cte;

Hard Levels: