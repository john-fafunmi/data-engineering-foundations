-- Lesson 1: A short note on 'HAVING'

-- Exercise 1:
SELECT ticker, MIN(open) AS min
FROM stock_prices
GROUP BY ticker
HAVING MIN(open) > 100;

-- Exercise 2:
SELECT candidate_id 
FROM candidates
GROUP BY candidate_id
HAVING COUNT(skill) > 2;

-- Lesson 2: A short note on 'DISTINCT'

-- Exercise 1
SELECT category, COUNT(DISTINCT product) 
FROM product_spend
GROUP by category;

-- Lesson 3: A short note on 'SQL ARITHMETIC'

-- Exercise 1
SELECT drug, (total_sales - cogs) AS total_profit
FROM pharmacy_sales
GROUP BY total_profit, drug
ORDER BY total_profit DESC
LIMIT 3;

-- Exercise 2
SELECT card_name, (MAX(issued_amount) - MIN(issued_amount)) AS difference
FROM monthly_cards_issued
GROUP BY card_name
ORDER BY difference DESC;

-- Exercise 3
SELECT ticker, COUNT(CASE WHEN close > 1.1 * open OR close < 0.9 * open THEN 1 END) AS count
FROM stock_prices
GROUP BY ticker
ORDER BY count DESC;

-- Lesson 4: A short note on 'MATH FUNCTIONS'
-- Exercise 1
SELECT drug, CEIL((total_sales) / (units_sold)) AS unit_cost 
FROM pharmacy_sales
group by drug, total_sales, units_sold, manufacturer
HAVING manufacturer = 'Merck'
ORDER BY unit_cost ASC;

-- Lesson 5: A short note on 'CASE'
-- Exercise 1
SELECT 
  actor, 
  character, 
  platform, 
  avg_likes, 
  CASE 
    WHEN avg_likes >= 15000 THEN 'Super Likes' 
    WHEN avg_likes BETWEEN 5000 AND 14999 THEN 'Good Likes' 
    ELSE 'Low Likes' 
  END AS likes_category
FROM marvel_avengers
ORDER BY avg_likes DESC;

-- Lesson 6: A short note on 'JOINS'
-- Exercise 1
SELECT * 
FROM trades
JOIN users
  ON trades.user_id = users.user_id;

-- Exercise 2
SELECT city, COUNT(status) as total_orders
FROM trades
JOIN users
  ON trades.user_id = users.user_id
WHERE status = 'Completed'
GROUP BY city
ORDER BY total_orders DESC
LIMIT 3;

-- Exercise 3
SELECT pages.page_id
FROM pages
LEFT JOIN page_likes
  ON pages.page_id = page_likes.page_id
WHERE liked_date IS NULL
ORDER BY page_id ASC;

-- Lesson 7: a short note on 'DATE FUNCTIONS'
-- Exercise 1
SELECT user_id, EXTRACT(DAY FROM (MAX(post_date) - MIN(post_date))) AS days_between
FROM posts
WHERE post_date >= '01/01/2021' AND post_date < '01/01/2022'
GROUP BY user_id
HAVING COUNT(user_id) > 1;

-- Exercise 2
SELECT emails.user_id
FROM emails
JOIN texts
  ON emails.email_id = texts.email_id
WHERE action_date = signup_date + INTERVAL '1 day' AND texts.signup_action = 'Confirmed';

-- Exercise 3
