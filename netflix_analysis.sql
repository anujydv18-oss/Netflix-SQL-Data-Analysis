-- =========================================================
-- Netflix SQL Data Analysis
-- Author: Anuj Yadav
-- Description: SQL analysis using Netflix user, country,
--              and subscription data.
-- =========================================================


-- =========================================================
-- 1. BASIC DATA EXPLORATION
-- =========================================================

-- View all users
SELECT *
FROM netflixuser;


-- Count total users
SELECT COUNT(*) AS total_users
FROM netflixuser;


-- Find minimum, maximum and average monthly revenue
SELECT
    MIN(monthly_revenue) AS min_revenue,
    MAX(monthly_revenue) AS max_revenue,
    AVG(monthly_revenue) AS avg_revenue
FROM netflixuser;


-- =========================================================
-- 2. FILTERING
-- =========================================================

-- Users with monthly revenue greater than 15
SELECT *
FROM netflixuser
WHERE monthly_revenue > 15;


-- Users with revenue between 10 and 20
SELECT *
FROM netflixuser
WHERE monthly_revenue BETWEEN 10 AND 20;


-- =========================================================
-- 3. AGGREGATION & GROUP BY
-- =========================================================

-- Total revenue
SELECT SUM(monthly_revenue) AS total_revenue
FROM netflixuser;


-- Average revenue by subscription
SELECT
    subscription_id,
    AVG(monthly_revenue) AS avg_revenue
FROM netflixuser
GROUP BY subscription_id;


-- Number of users by subscription
SELECT
    subscription_id,
    COUNT(*) AS total_users
FROM netflixuser
GROUP BY subscription_id;


-- =========================================================
-- 4. HAVING
-- =========================================================

-- Subscription types having more than 100 users
SELECT
    subscription_id,
    COUNT(*) AS total_users
FROM netflixuser
GROUP BY subscription_id
HAVING COUNT(*) > 100;


-- =========================================================
-- 5. JOINS
-- =========================================================

-- Users with their subscription type
SELECT
    n.user_id,
    n.monthly_revenue,
    s.subscription_type
FROM netflixuser AS n
JOIN subscription AS s
    ON n.subscription_id = s.subscription_id;


-- Revenue by subscription type
SELECT
    s.subscription_type,
    SUM(n.monthly_revenue) AS total_revenue
FROM netflixuser AS n
JOIN subscription AS s
    ON n.subscription_id = s.subscription_id
GROUP BY s.subscription_type;


-- Revenue by country
SELECT
    c.country,
    SUM(n.monthly_revenue) AS total_revenue
FROM netflixuser AS n
JOIN country AS c
    ON n.country_id = c.country_id
GROUP BY c.country
ORDER BY total_revenue DESC;


-- =========================================================
-- 6. CASE STATEMENT
-- =========================================================

-- Categorize users based on monthly revenue
SELECT
    user_id,
    monthly_revenue,
    CASE
        WHEN monthly_revenue > 15 THEN 'High'
        WHEN monthly_revenue >= 8 THEN 'Medium'
        ELSE 'Low'
    END AS revenue_segment
FROM netflixuser;


-- =========================================================
-- 7. SUBQUERIES
-- =========================================================

-- Users whose revenue is above the overall average
SELECT *
FROM netflixuser
WHERE monthly_revenue >
      (SELECT AVG(monthly_revenue)
       FROM netflixuser);


-- Find the user(s) with the highest revenue
SELECT *
FROM netflixuser
WHERE monthly_revenue =
      (SELECT MAX(monthly_revenue)
       FROM netflixuser);


-- =========================================================
-- 8. CTE
-- =========================================================

-- Country-wise revenue ranking
WITH country_revenue AS (
    SELECT
        c.country,
        SUM(n.monthly_revenue) AS total_revenue
    FROM netflixuser AS n
    JOIN country AS c
        ON n.country_id = c.country_id
    GROUP BY c.country
)
SELECT *
FROM country_revenue
ORDER BY total_revenue DESC;


-- =========================================================
-- 9. WINDOW FUNCTIONS
-- =========================================================

-- Rank users by monthly revenue
SELECT
    user_id,
    monthly_revenue,
    RANK() OVER (
        ORDER BY monthly_revenue DESC
    ) AS revenue_rank
FROM netflixuser;


-- Dense rank users by monthly revenue
SELECT
    user_id,
    monthly_revenue,
    DENSE_RANK() OVER (
        ORDER BY monthly_revenue DESC
    ) AS revenue_rank
FROM netflixuser;


-- Row number based on revenue
SELECT
    user_id,
    monthly_revenue,
    ROW_NUMBER() OVER (
        ORDER BY monthly_revenue DESC
    ) AS row_num
FROM netflixuser;


-- =========================================================
-- 10. SECOND HIGHEST REVENUE
-- =========================================================

WITH ranked_users AS (
    SELECT
        user_id,
        monthly_revenue,
        DENSE_RANK() OVER (
            ORDER BY monthly_revenue DESC
        ) AS rnk
    FROM netflixuser
)
SELECT *
FROM ranked_users
WHERE rnk = 2;


-- =========================================================
-- 11. HIGHEST-REVENUE USER ABOVE AVERAGE
-- =========================================================

WITH above_average AS (
    SELECT
        user_id,
        monthly_revenue,
        DENSE_RANK() OVER (
            ORDER BY monthly_revenue DESC
        ) AS rnk
    FROM netflixuser
    WHERE monthly_revenue >
          (SELECT AVG(monthly_revenue)
           FROM netflixuser)
)
SELECT *
FROM above_average
WHERE rnk = 1;


-- =========================================================
-- END OF ANALYSIS
-- =========================================================
