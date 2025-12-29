
CREATE TABLE ecommerce_transactions (
    transaction_id      INT PRIMARY KEY,
    user_id             INT NOT NULL,
    product_id          INT NOT NULL,
    category            VARCHAR(50),
    quantity            INT CHECK (quantity > 0),
    price               NUMERIC(10,2) CHECK (price >= 0),
    payment_method      VARCHAR(30),
    city                VARCHAR(50),
    transaction_date    DATE NOT NULL,
    total_amount        NUMERIC(12,2) CHECK (total_amount >= 0)
);


drop table if exists user_activity;
CREATE TABLE user_activity 
(
    log_id                  INT PRIMARY KEY,
    user_id                 INT NOT NULL,
    session_id              INT NOT NULL,
    device                  VARCHAR(20),
    browser                 VARCHAR(30),
    page_visited            VARCHAR(30),
    session_duration_sec    INT CHECK (session_duration_sec >= 0),
    event_time              TIMESTAMP NOT NULL,
    is_conversion           int
);



Select * From ecommerce_transactions;


Select * From user_activity;

--1. Find total revenue per city

select city, sum(total_amount)
from ecommerce_transactions
group by city;


--2. Top 5 users by total spending

select user_id, sum(total_amount) as total_value
from ecommerce_transactions
group by user_id
order by total_value
limit 5;



--3. Monthly revenue trend

SELECT
    DATE_TRUNC('month', transaction_date) AS month,
    SUM(total_amount) AS revenue
FROM ecommerce_transactions
GROUP BY month
ORDER BY month;



--4. Revenue contribution percentage by category

SELECT
    category,
    ROUND(
        SUM(total_amount) * 100.0 /
        (SELECT SUM(total_amount) FROM ecommerce_transactions),
        2
    ) AS revenue_percentage
FROM ecommerce_transactions
GROUP BY category;




--5. Average order value (AOV)

select avg(total_amount) as average_amount
from ecommerce_transactions;


--6. Users with more than 5 transactions

SELECT user_id, COUNT(*) AS order_count
FROM ecommerce_transactions
GROUP BY user_id
HAVING COUNT(*) > 5;



--7. Most used browser for conversions

SELECT browser, COUNT(*) AS conversions
FROM user_activity
WHERE is_conversion = 1
GROUP BY browser
ORDER BY conversions DESC;



--8. Funnel analysis (page visits)
Select * From user_activity;


select page_visited, count(*) as visits
From user_activity
group by page_visited
order by visits desc;


--9. Avg session duration for converted vs non-converted users

select is_conversion,
Round(avg(session_duration_sec),2) as avg_duration
from user_activity
group by is_conversion;



--10.Join activity + transactions to compute revenue per device
Select * From ecommerce_transactions;

Select * From user_activity;

select u.device,
sum(e.total_amount) as total_revenue
from ecommerce_transactions e
join
user_activity u
ON e.user_id = u.user_id
group by u.device;




--11. Identify users who converted but never purchased

SELECT DISTINCT u.user_id
FROM user_activity u
LEFT JOIN ecommerce_transactions e
ON u.user_id = e.user_id
WHERE u.is_conversion = 1
AND e.user_id IS NULL;




--12. Daily revenue moving average (7 days)

SELECT
    transaction_date,
    SUM(total_amount) AS daily_revenue,
    ROUND(
        AVG(SUM(total_amount)) OVER (
            ORDER BY transaction_date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ), 2
    ) AS moving_avg_7d
FROM ecommerce_transactions
GROUP BY transaction_date
ORDER BY transaction_date;



--13. Rank users by spending within each city

SELECT
    user_id,
    city,
    SUM(total_amount) AS total_spent,
    RANK() OVER (PARTITION BY city ORDER BY SUM(total_amount) DESC) AS city_rank
FROM ecommerce_transactions
GROUP BY user_id, city;


--14. Percentage of COD payments

SELECT
    ROUND(
        COUNT(*) FILTER (WHERE payment_method = 'COD') * 100.0 / COUNT(*),
        2
    ) AS cod_percentage
FROM ecommerce_transactions;


--15. Users active on multiple devices

SELECT user_id
FROM user_activity
GROUP BY user_id
HAVING COUNT(DISTINCT device) > 1;








