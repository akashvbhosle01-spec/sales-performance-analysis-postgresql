DROP TABLE IF EXISTS sales;
CREATE TABLE sales(
    order_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20),
    product_id VARCHAR(20),
    category VARCHAR(50),
    price NUMERIC(10,2),
    discount NUMERIC(5,2),
    quantity INT,
    payment_method VARCHAR(30),
    order_date DATE,
    delivery_time_days INT,
    region VARCHAR(30),
    returned VARCHAR(10),
    total_amount NUMERIC(10,2),
    shipping_cost NUMERIC(10,2),
    profit_margin NUMERIC(10,2),
    customer_age INT,
    customer_gender VARCHAR(10)
);

SELECT * FROM sales;

COPY sales
FROM 'C:\temp_data\Sales Data\sales.data.csv'
DELIMITER ',' 
CSV HEADER;

---TO check for dublicates
SELECT order_id, COUNT(*) AS duplicate_count
FROM sales
GROUP BY order_id
HAVING COUNT(*) > 1;


--Agar aap full-row duplicates bhi check karna chahte ho
SELECT
    order_id, customer_id, product_id, category, price, discount, quantity,
    payment_method, order_date, delivery_time_days, region, returned,
    total_amount, shipping_cost, profit_margin, customer_age, customer_gender,
    COUNT(*) AS duplicate_count
FROM sales
GROUP BY
    order_id, customer_id, product_id, category, price, discount, quantity,
    payment_method, order_date, delivery_time_days, region, returned,
    total_amount, shipping_cost, profit_margin, customer_age, customer_gender
HAVING COUNT(*) > 1;


---Null values check isliye karte hain kyunki missing data analysis ko affect karta hai. .
--Jaise price null ho to revenue galat ho sakta hai, order_date null ho to monthly trend nahi banega, 
--aur customer_age null ho to customer segmentation weak ho jayegi
SELECT
    COUNT(*) AS total_rows,
    COUNT(*) - COUNT(order_id) AS null_order_id,
    COUNT(*) - COUNT(customer_id) AS null_customer_id,
    COUNT(*) - COUNT(product_id) AS null_product_id,
    COUNT(*) - COUNT(category) AS null_category,
    COUNT(*) - COUNT(price) AS null_price,
    COUNT(*) - COUNT(discount) AS null_discount,
    COUNT(*) - COUNT(quantity) AS null_quantity,
    COUNT(*) - COUNT(payment_method) AS null_payment_method,
    COUNT(*) - COUNT(order_date) AS null_order_date,
    COUNT(*) - COUNT(delivery_time_days) AS null_delivery_time_days,
    COUNT(*) - COUNT(region) AS null_region,
    COUNT(*) - COUNT(returned) AS null_returned,
    COUNT(*) - COUNT(total_amount) AS null_total_amount,
    COUNT(*) - COUNT(shipping_cost) AS null_shipping_cost,
    COUNT(*) - COUNT(profit_margin) AS null_profit_margin,
    COUNT(*) - COUNT(customer_age) AS null_customer_age,
    COUNT(*) - COUNT(customer_gender) AS null_customer_gender
FROM sales;


---Ye batayega ki blank strings to nahi hain.
SELECT
    COUNT(*) FILTER (WHERE TRIM(category) = '') AS blank_category,
    COUNT(*) FILTER (WHERE TRIM(payment_method) = '') AS blank_payment_method,
    COUNT(*) FILTER (WHERE TRIM(region) = '') AS blank_region,
    COUNT(*) FILTER (WHERE TRIM(returned) = '') AS blank_returned,
    COUNT(*) FILTER (WHERE TRIM(customer_gender) = '') AS blank_customer_gender
FROM sales;
-------------------------------------
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'sales';

---------------------------------------------------------------------------------------------------------
--This section evaluates overall sales revenue and identifies which time periods, categories, regions, 
--and payment methods contribute the most to business revenue.

--1. REVENUE ANALYSIS

SELECT * FROM sales;

--total revenue = overall business performance
--monthly trend = growth ya seasonality dekhne ke liye
--category revenue = top earning category identify karne ke liye
--region revenue = best market locate karne ke liye
--payment method revenue = customer transaction preference samajhne ke liye

1.TOTAL REVENUE
SELECT ROUND(SUM(total_amount),2) AS total_revenue
FROM sales;


2.MONTHLY REVENUE TREND
SELECT
	DATE_TRUNC('month', order_date) AS month,
	ROUND(SUM(total_amount),2) AS revenue
FROM sales
GROUP BY DATE_TRUNC('month',order_date)
ORDER BY month;


3. REVENUE BY CATEGORY
SELECT category,
	ROUND(sum(total_amount),2) AS revenue
FROM sales
GROUP by category
ORDER BY revenue DESC;


4. REVENUE BY REGION
SELECT region,
	ROUND(sum(total_amount),2) AS revenue
FROM sales
GROUP by region
ORDER BY revenue DESC;


5. REVENUE BY PAYMENT MONTHOD
SELECT payment_method,
	ROUND(sum(total_amount),2) AS revenue
FROM sales
GROUP by payment_method
ORDER BY revenue DESC;

-------------------------------------------------------------------------------------
2.Category Analysis

--Category analysis ka purpose hota hai samajhna ki kaunsi product categories business ko sabse zyada revenue, profit, aur sales volume de rahi hain..
--Isse hume pata chalta hai kaunsi categories strong perform kar rahi hain aur kaunsi weak hain

SELECT * FROM sales;

1. Profit by margin
SELECT category,
	ROUND(sum(profit_margin),2) AS profit
FROM sales
GROUP by category
ORDER BY profit DESC;


2. TOTAL order by category
SELECT category,
COUNT (DISTINCT order_id) AS total_order
FROM sales
GROUP BY category
ORDER BY total_order DESC;
 

3.Quantity Sold by Category
SELECT
    category,
    SUM(quantity) AS total_quantity_sold
FROM sales
GROUP BY category
ORDER BY total_quantity_sold DESC;

4.Average Order Value by Category
SELECT
    category,
    ROUND(AVG(total_amount), 2) AS avg_order_value
FROM sales
GROUP BY category
ORDER BY avg_order_value DESC;


5. Return Rate by Category
SELECT
    category,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE returned = 'Yes') / COUNT(*),
        2
    ) AS return_rate_percent
FROM sales
GROUP BY category
ORDER BY return_rate_percent DESC;

6. Profit Margin Percentage by Category
SELECT
    category,
    ROUND((SUM(profit_margin) / NULLIF(SUM(total_amount), 0)) * 100, 2) AS profit_percent
FROM sales
GROUP BY category
ORDER BY profit_percent DESC;

--har category ka total profit nikalti hai
--usse total revenue se divide karti hai
--NULLIF(SUM(total_amount), 0) zero division error se bachata hai
--* 100 percentage me convert karta hai
--ROUND(..., 2) final output clean karta hai

-------------------------------------------------------------------------------------------
3. regional analysis

SELECT * from sales

--Ye section business ke liye important hota hai because region-wise analysis se market performance, customer demand,
--logistics efficiency, aur expansion opportunity samajh aati hai

1. Revenue by region
SELECT
    region,
    ROUND(SUM(total_amount), 2) AS revenue
FROM sales
GROUP BY region
ORDER BY revenue DESC;

2. total order by region
SELECT
    region,
    COUNT(DISTINCT order_id) AS total_orders
FROM sales
GROUP BY region
ORDER BY total_orders DESC;

3. quantity sold by region
SELECT
    region,
    SUM(quantity) AS total_quantity_sold
FROM sales
GROUP BY region
ORDER BY total_quantity_sold DESC;

4. Profit by region
SELECT
    region,
    ROUND(SUM(profit_margin), 2) AS profit
FROM sales
GROUP BY region
ORDER BY profit DESC;

5. return rate by region
SELECT
    region,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE returned = 'Yes') / COUNT(*),
        2
    ) AS return_rate_percent
FROM sales
GROUP BY region
ORDER BY return_rate_percent DESC;

6. Average delivery time by region
SELECT
    region,
    ROUND(AVG(delivery_time_days), 2) AS avg_delivery_time_days
FROM sales
GROUP BY region
ORDER BY avg_delivery_time_days DESC;

7. Average order value by region
SELECT
    region,
    ROUND(AVG(total_amount), 2) AS avg_order_value
FROM sales
GROUP BY region
ORDER BY avg_order_value DESC;

--------------------------------------------------------------------------------------------

4.Return Analysis

--Return analysis ka purpose hota hai samajhna ki kitne orders return ho rahe hain, kis segment me return zyada hai, aur kin areas me issue ho sakta hai. 
--Ye section business ke liye important hai because high returns directly revenue, profit, aur customer satisfaction ko affect karte hain.

SELECT * FROM sales

1. OVerall return rate
SELECT
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE returned = 'Yes') / COUNT(*),
        2
    ) AS return_rate_percent
FROM sales;


2. Returned vs Non-Returned Orders
SELECT
    returned,
    COUNT(*) AS order_count
FROM sales
GROUP BY returned
ORDER BY order_count DESC;


3. Return Rate by Region
SELECT
    region,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE returned = 'Yes') / COUNT(*),
        2
    ) AS return_rate_percent
FROM sales
GROUP BY region
ORDER BY return_rate_percent DESC;


4. Return by category
SELECT
    category,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE returned = 'Yes') / COUNT(*),
        2
    ) AS return_rate_percent
FROM sales
GROUP BY category
ORDER BY return_rate_percent DESC;


5. Return Rate by Payment Method
SELECT
    payment_method,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE returned = 'Yes') / COUNT(*),
        2
    ) AS return_rate_percent
FROM sales
GROUP BY payment_method
ORDER BY return_rate_percent DESC;


6.Revenue impact by return
SELECT
    returned,
    ROUND(SUM(total_amount), 2) AS revenue
FROM sales
GROUP BY returned
ORDER BY revenue DESC;


7. profit impact by return
SELECT
    returned,
    ROUND(SUM(profit_margin), 2) AS profit
FROM sales
GROUP BY returned
ORDER BY profit DESC;

-----------------------------------------------------------------------------------------------------
5.Profit Analysis

--Profit analysis ka purpose hota hai samajhna ki business sirf sales hi nahi, balki actual earning kitni kar raha hai. .
--Revenue high hona achha hai, lekin real performance profit se samajh aati hai

SELECT * FROM sales;

1. Total profit
SELECT ROUND(SUM(profit_margin), 2) AS total_profit
FROM sales;


2. profit by category
SELECT
    category,
    ROUND(SUM(profit_margin), 2) AS profit
FROM sales
GROUP BY category
ORDER BY profit DESC;


3. profit by region
SELECT
    region,
    ROUND(SUM(profit_margin), 2) AS profit
FROM sales
GROUP BY region
ORDER BY profit DESC;

4. profit by payment method
SELECT
    payment_method,
    ROUND(SUM(profit_margin), 2) AS profit
FROM sales
GROUP BY payment_method
ORDER BY profit DESC;


5. monthly profit trend
SELECT
    DATE_TRUNC('month', order_date) AS month,
    ROUND(SUM(profit_margin), 2) AS profit
FROM sales
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month;


6. overall profit percentage
SELECT
    ROUND((SUM(profit_margin) / NULLIF(SUM(total_amount), 0)) * 100, 2) AS overall_profit_percent
FROM sales;


7. profit percentage by category
SELECT
    category,
    ROUND((SUM(profit_margin) / NULLIF(SUM(total_amount), 0)) * 100, 2) AS profit_percent
FROM sales
GROUP BY category
ORDER BY profit_percent DESC;


8.profir percentage by region
SELECT
    region,
    ROUND((SUM(profit_margin) / NULLIF(SUM(total_amount), 0)) * 100, 2) AS profit_percent
FROM sales
GROUP BY region
ORDER BY profit_percent DESC;
--------------------------------------------------------------------------------------------------------

6.Customer Segmentation

--Customer segmentation ka purpose hota hai customers ko alag groups me divide karke unka behavior samajhna. Is dataset me
--hum mostly customer_age aur customer_gender ke basis par segmentation kar sakte hain. Isse pata chalta hai kaunsa
--customer group zyada orders kar raha hai, zyada revenue la raha hai, aur zyada profit contribute kar raha hai.

SELECT * FROM sales

1. Order by customer gender
SELECT
    customer_gender,
    COUNT(*) AS order_count
FROM sales
GROUP BY customer_gender
ORDER BY order_count DESC;


2. Revenue by customer gender
SELECT
    customer_gender,
    ROUND(SUM(total_amount), 2) AS revenue
FROM sales
GROUP BY customer_gender
ORDER BY revenue DESC;


3. Profit by customer gender
SELECT
    customer_gender,
    ROUND(SUM(profit_margin), 2) AS profit
FROM sales
GROUP BY customer_gender
ORDER BY profit DESC;


4. Average order by customer gender
SELECT
    customer_gender,
    ROUND(AVG(total_amount), 2) AS avg_order_value
FROM sales
GROUP BY customer_gender
ORDER BY avg_order_value DESC;


5. Order by age group
SELECT
    CASE
        WHEN customer_age < 20 THEN 'Under 20'
        WHEN customer_age BETWEEN 20 AND 29 THEN '20-29'
        WHEN customer_age BETWEEN 30 AND 39 THEN '30-39'
        WHEN customer_age BETWEEN 40 AND 49 THEN '40-49'
        WHEN customer_age BETWEEN 50 AND 59 THEN '50-59'
        ELSE '60+'
    END AS age_group,
    COUNT(*) AS order_count
FROM sales
GROUP BY age_group
ORDER BY order_count DESC;


6. Revenue by age group
SELECT
    CASE
        WHEN customer_age < 20 THEN 'Under 20'
        WHEN customer_age BETWEEN 20 AND 29 THEN '20-29'
        WHEN customer_age BETWEEN 30 AND 39 THEN '30-39'
        WHEN customer_age BETWEEN 40 AND 49 THEN '40-49'
        WHEN customer_age BETWEEN 50 AND 59 THEN '50-59'
        ELSE '60+'
    END AS age_group,
    ROUND(SUM(total_amount), 2) AS revenue
FROM sales
GROUP BY age_group
ORDER BY revenue DESC;


7. Profit by age group
SELECT
    CASE
        WHEN customer_age < 20 THEN 'Under 20'
        WHEN customer_age BETWEEN 20 AND 29 THEN '20-29'
        WHEN customer_age BETWEEN 30 AND 39 THEN '30-39'
        WHEN customer_age BETWEEN 40 AND 49 THEN '40-49'
        WHEN customer_age BETWEEN 50 AND 59 THEN '50-59'
        ELSE '60+'
    END AS age_group,
    ROUND(SUM(profit_margin), 2) AS profit
FROM sales
GROUP BY age_group
ORDER BY profit DESC;


8. Customer Segment Summary by Age and Gender
SELECT
    customer_gender,
    CASE
        WHEN customer_age < 20 THEN 'Under 20'
        WHEN customer_age BETWEEN 20 AND 29 THEN '20-29'
        WHEN customer_age BETWEEN 30 AND 39 THEN '30-39'
        WHEN customer_age BETWEEN 40 AND 49 THEN '40-49'
        WHEN customer_age BETWEEN 50 AND 59 THEN '50-59'
        ELSE '60+'
    END AS age_group,
    COUNT(*) AS order_count,
    ROUND(SUM(total_amount), 2) AS revenue,
    ROUND(SUM(profit_margin), 2) AS profit
FROM sales
GROUP BY customer_gender, age_group
ORDER BY revenue DESC;

---------------------------------------------------------------------------------------------------------

--Project Overview
This project analyzes a sales dataset using PostgreSQL to understand business performance across revenue, categories, regions, returns, profit, and .
customer segments. The goal of the project is to convert raw transactional data into meaningful business insights that can support decision-making









