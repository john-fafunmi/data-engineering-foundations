-- Lesson 1: A short note on 'CTEs and Subqueries'
-- Exercise 1
WITH cte AS (SELECT artist_name, 
genre, 
concert_revenue, 
number_of_members, 
(concert_revenue / number_of_members) AS revenue_per_band_member, ROW_NUMBER() OVER (PARTITION BY genre ORDER By (concert_revenue / number_of_members) DESC) AS row_num
FROM concerts)

SELECT artist_name, 
genre, 
concert_revenue, 
number_of_members, 
revenue_per_band_member
FROM cte
WHERE row_num = 1
ORDER BY revenue_per_band_member DESC;

-- Exercise 2
WITH cte AS (SELECT *
FROM customer_contracts
JOIN products
ON customer_contracts.product_id = products.product_id)

SELECT customer_id
FROM cte
GROUP BY customer_id
HAVING COUNT(DISTINCT product_category) = 3;

-- Exercise 3
WITH cte AS (SELECT order_id, item, ROW_NUMBER() OVER (ORDER BY order_id ASC) AS row_num
FROM orders)

SELECT order_id, CASE
WHEN row_num % 2 = 1 THEN COALESCE(LEAD(item, 1) OVER (ORDER BY row_num ASC), item)
ELSE LAG(item, 1) OVER (ORDER BY row_num ASC) END AS swapped
FROM cte
ORDER BY order_id ASC

-- Lesson 2: A short note on 'WINDOW FUNCTIONS'
-- Exercise 1
WITH cte AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY card_name ORDER BY issue_year ASC) AS row_num 
FROM monthly_cards_issued)

SELECT card_name, issued_amount
FROM cte
WHERE row_num = 1
ORDER BY issued_amount DESC

-- Lesson 3: A short note on 'SQL Ranking'
-- Exercise 1
WITH cte AS (SELECT artists.artist_name, DENSE_RANK() OVER (ORDER BY COUNT(artist_name) DESC) AS artist_rank
FROM artists
JOIN songs 
USING (artist_id)
JOIN global_song_rank
USING (song_id)
WHERE global_song_rank.rank <= 10
GROUP BY artists.artist_name)

SELECT *
FROM cte
WHERE artist_rank <= 5

-- Exercise 2
WITH cte AS (SELECT *, 
COUNT(*) OVER (PARTITION BY user_id ORDER BY transaction_date DESC) AS purchase_count, 
ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY transaction_date DESC) AS LOL

FROM user_transactions)

SELECT transaction_date, user_id, purchase_count
FROM cte
WHERE LOL = 1
ORDER BY transaction_date ASC

-- Exercise 3
WITH cte AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY CAST(measurement_time AS DATE) ORDER BY measurement_time ASC) AS row_num, CAST(measurement_time AS DATE) AS measurement_day
FROM measurements)

SELECT measurement_day, SUM(CASE WHEN row_num % 2 = 1 THEN measurement_value END) AS odd_sum, 
SUM(CASE WHEN row_num % 2 = 0 THEN measurement_value END) AS even_sum
FROM cte
GROUP BY measurement_day
ORDER BY measurement_day ASC

-- Lesson 4: A short note on 'LEAD and LAG functions
-- Exercise 1
WITH daily_txns AS (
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


-- Lesson 5: A short note on 'Self Joins'
-- Exercise 1 
SELECT
  b1.genre,
  b1.book_title AS current_book,
  b2.book_title AS suggested_book
FROM goodreads AS b1
INNER JOIN goodreads AS b2
  ON b1.genre = b2.genre
WHERE b1.book_id != b2.book_id
ORDER BY b1.book_title;

-- Lesson 6: A short note on 'UNION'
-- Exercise 1
WITH cte AS (SELECT item_type, 
SUM(square_footage) AS batch, 
COUNT(item_type) AS items_per_batch
FROM inventory
GROUP BY item_type),
second_cte AS (SELECT *, 
CASE WHEN item_type = 'prime_eligible' THEN (FLOOR(500000 / batch)) ELSE FLOOR((500000 - (900 * 555.20)) / 128.50) END AS batches
FROM cte
)

SELECT item_type, items_per_batch * batches
FROM second_cte

-- Lesson 7: A short note on 'String Functions
-- Exercise 1
SELECT * 
FROM customers
WHERE LOWER(customer_name) LIKE '%son' AND age = 20 AND gender = 'Male'


 

