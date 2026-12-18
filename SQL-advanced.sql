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
ORDER BY revenue_per_band_member DESC

-- Exercise 2
