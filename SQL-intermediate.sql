-- Lesson 1: A short note on 'HAVING'
SELECT ticker, MIN(open) AS min
FROM stock_prices
GROUP BY ticker
HAVING MIN(open) > 100