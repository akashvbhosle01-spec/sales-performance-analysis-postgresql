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


---Null values check isliye karte hain kyunki missing data analysis ko affect karta hai. Jaise price null ho to revenue galat ho sakta hai, order_date null ho to monthly trend nahi banega, aur customer_age null ho to customer segmentation weak ho jayegi.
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
--------------------------------------------------------------------------------------------
--3. Data type / format check
--Ye batata hai ki PostgreSQL ne har column ko kis type me store kiya hai.

SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'sales';


SELECT DISTINCT returned
FROM sales;

SELECT DISTINCT customer_gender
FROM sales;

SELECT DISTINCT payment_method
FROM sales;

SELECT DISTINCT region
FROM sales;

SELECT DISTINCT category
FROM sales;
-----------------------------------------------------------------
--4.Invalid values check
--kuch negative value to nhi hai, usake liye ye queary lagaya, like negative price, decimal discount. 

SELECT *
FROM sales
WHERE price < 0
   OR discount < 0
   OR discount > 1
   OR quantity <= 0
   OR delivery_time_days < 0
   OR total_amount < 0
   OR shipping_cost < 0
   OR customer_age < 0
   OR customer_age > 120
   OR order_date > CURRENT_DATE;

--------------------------------------------------------------------------------------
--5.Outliers check
--Outliers check ka matlab hota hai aisi values dhoondhna jo baaki data se bahut alag ho. 
--Ye hamesha galat nahi hoti, lekin suspicious ho sakti hai aur analysis ko distort kar sakti hai

---------------------------------------------------------------------------------------------------------

