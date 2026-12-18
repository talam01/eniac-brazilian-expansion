USE magist;

-- 1. In relation to the products:

/* 1.1. What categories of tech products does Magist have? */

SELECT * FROM product_category_name_translation WHERE product_category_name_english IN 
('audio', 'cine_photo', 'electronics', 'computers_accessories', 'musical_instruments', 'music', 'pc_gamer', 'computers', 
'tablets_printing_image', 'security_and_services', 'signaling_and_security', 'telephony', 'fixed_telephony');

-- Trying to understand products categories from the reviews.
SELECT DISTINCT orr.review_comment_message
FROM order_reviews orr 
INNER JOIN order_items oi ON orr.order_id = oi.order_id AND review_comment_message IS NOT NULL
INNER JOIN products p ON oi.product_id = p.product_id 
INNER JOIN product_category_name_translation c ON p.product_category_name = c.product_category_name 
	AND c.product_category_name_english = 'housewares';

SELECT 
	c.product_category_name_english, 
	COUNT(DISTINCT o.order_id) num_of_orders, 
    ROUND(100 * (COUNT(DISTINCT o.order_id) / (SELECT COUNT(*) FROM orders WHERE order_status IN ('delivered', 'shipped', 'approved', 'processing')))) percentage
FROM orders o INNER JOIN order_items oi ON oi.order_id = o.order_id AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
    INNER JOIN products p ON oi.product_id = p.product_id INNER JOIN product_category_name_translation c ON p.product_category_name = c.product_category_name
GROUP BY c.product_category_name_english
HAVING num_of_orders > 0
ORDER BY percentage DESC;

/* 1.2. How many products of these tech categories have been sold (within the time window of the database snapshot)? 
What percentage does that represent from the overall number of products sold? */

-- All orders status: delivered, unavailable, shipped, canceled, invoiced, processing, approved, created
-- Solld orders status: delivered, shipped, processing, approved

WITH sold_products AS (
SELECT oi.order_id, oi.product_id FROM orders o INNER JOIN order_items oi ON oi.order_id = o.order_id AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
) SELECT 
	'Per product' category,
	COUNT(DISTINCT p.product_id) AS sold_tech_prod_count, 
	(SELECT COUNT(DISTINCT product_id) FROM sold_products) AS all_sold_prod_count, 
	ROUND((100 * (COUNT(DISTINCT p.product_id) / (SELECT COUNT(DISTINCT product_id) FROM sold_products))), 2) AS percentage
FROM products p INNER JOIN product_category_name_translation c ON p.product_category_name = c.product_category_name 
	AND c.product_category_name_english IN ('audio', 'cine_photo', 'electronics', 'computers_accessories', 'musical_instruments', 'music', 'pc_gamer', 'computers', 
		'tablets_printing_image', 'security_and_services', 'signaling_and_security', 'telephony', 'fixed_telephony')
INNER JOIN sold_products sp ON p.product_id = sp.product_id
UNION ALL
SELECT 
	'Per sale' category,
	COUNT(p.product_id) AS sold_tech_prod_count, 
	(SELECT COUNT(order_id) FROM sold_products) AS all_sold_prod_count, 
	ROUND((100 * (COUNT(p.product_id) / (SELECT COUNT(order_id) FROM sold_products))), 2) AS percentage
FROM products p INNER JOIN product_category_name_translation c ON p.product_category_name = c.product_category_name 
	AND c.product_category_name_english IN ('audio', 'cine_photo', 'electronics', 'computers_accessories', 'musical_instruments', 'music', 'pc_gamer', 'computers', 
		'tablets_printing_image', 'security_and_services', 'signaling_and_security', 'telephony', 'fixed_telephony')
INNER JOIN sold_products sp ON p.product_id = sp.product_id;

-- Different prices for the same products meaning it's better to use 'Per sale' figures to answer this question.
SELECT oi.product_id, COUNT(DISTINCT oi.price) price_count FROM orders o INNER JOIN order_items oi ON oi.order_id = o.order_id AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
GROUP BY oi.product_id ORDER BY price_count DESC;

SELECT DISTINCT price FROM order_items WHERE product_id = '437c05a395e9e47f9762e677a7068ce7';

/* 1.3. What’s the average price of the products being sold? */

SELECT 
	ROUND(AVG(oi.price), 2) AS price_avg
FROM order_items oi 
	INNER JOIN orders o ON oi.order_id = o.order_id 
		AND order_status IN ('delivered', 'shipped', 'approved', 'processing');

/* 1.4. Are expensive tech products popular? */
-- "popular" means we need all the sales, so we should NOT use DISTINCT
-- The mean is 120.21 from the previous question, the median is actully 75 after doing the prices distribution chart in Tableau, but let's calculate it using SQL:
-- 1. Find out prices count:
SELECT COUNT(*) FROM orders o INNER JOIN order_items oi ON oi.order_id = o.order_id AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing');

-- If count is an odd number we take the value in the middle, if it's even number we calculate the average value for the 2 numbers in the middle with the orders 55871 and 55872
SELECT ROUND(AVG(price)) FROM (SELECT oi.price FROM orders o INNER JOIN order_items oi ON oi.order_id = o.order_id 
AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing') ORDER BY oi.price ASC LIMIT 2 OFFSET 55870) X;

-- Getting my head around the numbers
WITH all_sales AS (
SELECT oi.order_id, oi.product_id, oi.price FROM orders o INNER JOIN order_items oi ON oi.order_id = o.order_id AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
) SELECT 'all_prices' category, MIN(price) cheapest, MAX(price) highest, COUNT(price) prices_count, ROUND(SUM(price)) total_revenue FROM all_sales
UNION ALL
SELECT 'tech_prices' category, MIN(s.price) cheapest, MAX(s.price) highest, COUNT(s.price) all_sales, ROUND(SUM(s.price)) total_revenue
FROM all_sales s INNER JOIN products p ON p.product_id = s.product_id
INNER JOIN product_category_name_translation c  ON p.product_category_name = c.product_category_name 
		AND c.product_category_name_english IN ('audio', 'cine_photo', 'electronics', 'computers_accessories', 'musical_instruments', 'music', 'pc_gamer', 'computers', 
			'tablets_printing_image', 'security_and_services', 'signaling_and_security', 'telephony', 'fixed_telephony');

-- Trying to find some kind of distribution with SQL (although it's much better to do that with Tableau)
-- The question is about Tech products, so query only those
-- Printing data horizontally (wide):
SELECT
	COUNT(CASE WHEN oi.price > 6000 THEN 1 END) AS over_6k,
    COUNT(CASE WHEN oi.price > 5000 AND oi.price <= 6000 THEN 1 END) AS over_5k,
    COUNT(CASE WHEN oi.price > 4000 AND oi.price <= 5000 THEN 1 END) AS over_4k,
    COUNT(CASE WHEN oi.price > 3000 AND oi.price <= 4000 THEN 1 END) AS over_3k,
    COUNT(CASE WHEN oi.price > 2000 AND oi.price <= 3000 THEN 1 END) AS over_2k,
    COUNT(CASE WHEN oi.price > 1000 AND oi.price <= 2000 THEN 1 END) AS over_1k,
    COUNT(CASE WHEN oi.price <= 1000 THEN 1 END) AS under_1k
FROM orders o INNER JOIN order_items oi ON oi.order_id = o.order_id AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
    INNER JOIN products p ON oi.product_id = p.product_id INNER JOIN product_category_name_translation c ON p.product_category_name = c.product_category_name 
		AND c.product_category_name_english IN ('audio', 'cine_photo', 'electronics', 'computers_accessories', 'musical_instruments', 'music', 'pc_gamer', 'computers', 
			'tablets_printing_image', 'security_and_services', 'signaling_and_security', 'telephony', 'fixed_telephony');

-- Printing data vertically (long):
-- Percentage of prices count within a category out of the total count of Tech prices (Tech sales) which is (16890)
SELECT category_max_price, COUNT(price) AS price_count, ROUND((100 * (COUNT(price) / 16890)), 2) percentage FROM (
	SELECT 
		CASE WHEN oi.price > 6000 THEN 6
			 WHEN oi.price > 5000 THEN 5
			 WHEN oi.price > 4000 THEN 4
			 WHEN oi.price > 3000 THEN 3
			 WHEN oi.price > 2000 THEN 2
			 WHEN oi.price > 1000 THEN 1
			 ELSE 0 END AS category_max_price, 
		price
	FROM orders o INNER JOIN order_items oi ON oi.order_id = o.order_id AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
    INNER JOIN products p ON oi.product_id = p.product_id INNER JOIN product_category_name_translation c ON p.product_category_name = c.product_category_name 
		AND c.product_category_name_english IN ('audio', 'cine_photo', 'electronics', 'computers_accessories', 'musical_instruments', 'music', 'pc_gamer', 'computers', 
			'tablets_printing_image', 'security_and_services', 'signaling_and_security', 'telephony', 'fixed_telephony')
) AS price_category_table
GROUP BY category_max_price
ORDER BY category_max_price;

-- More digging
SELECT category_max_price, COUNT(price) AS price_count, ROUND((100 * (COUNT(price) / 16890)), 2) percentage FROM (
	SELECT 
		CASE WHEN oi.price > 2000 THEN 7000
			 WHEN oi.price > 1800 THEN 2000
			 WHEN oi.price > 1600 THEN 1800
			 WHEN oi.price > 1400 THEN 1600
			 WHEN oi.price > 1200 THEN 1400
			 WHEN oi.price > 1000 THEN 1200
			 WHEN oi.price > 900 THEN 1000
			 WHEN oi.price > 800 THEN 900
			 WHEN oi.price > 700 THEN 800
			 WHEN oi.price > 600 THEN 700
			 WHEN oi.price > 500 THEN 600
			 WHEN oi.price > 400 THEN 500
			 WHEN oi.price > 300 THEN 400
			 WHEN oi.price > 200 THEN 300
			 WHEN oi.price > 100 THEN 200
			 ELSE 100 END AS category_max_price, 
		price
	FROM orders o INNER JOIN order_items oi ON oi.order_id = o.order_id AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
    INNER JOIN products p ON oi.product_id = p.product_id INNER JOIN product_category_name_translation c ON p.product_category_name = c.product_category_name 
		AND c.product_category_name_english IN ('audio', 'cine_photo', 'electronics', 'computers_accessories', 'musical_instruments', 'music', 'pc_gamer', 'computers', 
			'tablets_printing_image', 'security_and_services', 'signaling_and_security', 'telephony', 'fixed_telephony')
) AS price_category_table
GROUP BY category_max_price
ORDER BY category_max_price;

-- Obviously the median is in the 0-100 bin and the mean (120.21) is above the median and data is right-skewed
-- The answer is NOOOO

-- 2. In relation to the sellers:

/* 2.1. How many months of data are included in the magist database? */

SELECT 
	 -- Check for existing Null dates; if count > 0, then we need to investigate the dates with null values
	COUNT(CASE WHEN order_purchase_timestamp IS NULL THEN 1 END) null_count, 
	DATE_FORMAT(MIN(order_purchase_timestamp), '%d-%b-%Y') AS earliest, 
    DATE_FORMAT(MAX(order_purchase_timestamp), '%d-%b-%Y') AS latest, 
    TIMESTAMPDIFF(MONTH, MIN(order_purchase_timestamp), MAX(order_purchase_timestamp)) AS month_count 
FROM orders;

/* 2.2. How many sellers are there? How many Tech sellers are there? What percentage of overall sellers are Tech sellers? */

-- 3095 seller
SELECT COUNT(*) FROM sellers;

-- 3044 sellers actually sold products, we'll use this number
SELECT COUNT(DISTINCT oi.seller_id) FROM orders o INNER JOIN order_items oi ON oi.order_id = o.order_id AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing');

-- We use DISTINCT because we wanna know the row count of sellers
WITH all_sales AS (
SELECT oi.order_id, oi.seller_id, oi.product_id, oi.price FROM orders o INNER JOIN order_items oi ON oi.order_id = o.order_id AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
) SELECT 
	COUNT(DISTINCT s.seller_id) tech_sellers, 
    (SELECT COUNT(DISTINCT seller_id) FROM all_sales) all_sellers, 
    ROUND(100 * (COUNT(DISTINCT s.seller_id) / (SELECT COUNT(DISTINCT seller_id) FROM all_sales)), 2) percentage
FROM all_sales s INNER JOIN products p ON p.product_id = s.product_id
INNER JOIN product_category_name_translation c  ON p.product_category_name = c.product_category_name 
		AND c.product_category_name_english IN ('audio', 'cine_photo', 'electronics', 'computers_accessories', 'musical_instruments', 'music', 'pc_gamer', 'computers', 
			'tablets_printing_image', 'security_and_services', 'signaling_and_security', 'telephony', 'fixed_telephony');

/* 2.3. What is the total amount earned by all sellers? What is the total amount earned by all Tech sellers? */

-- This question already answered in question (1.4)
WITH all_sales AS (
SELECT oi.order_id, oi.seller_id, oi.product_id, oi.price FROM orders o INNER JOIN order_items oi ON oi.order_id = o.order_id AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
) SELECT 
	ROUND(SUM(s.price)) tech_revenue, 
    (SELECT ROUND(SUM(price)) FROM all_sales) total_revenue, 
    ROUND(100 * (ROUND(SUM(s.price)) / (SELECT ROUND(SUM(price)) FROM all_sales)), 2) percentage
FROM all_sales s INNER JOIN products p ON p.product_id = s.product_id
INNER JOIN product_category_name_translation c  ON p.product_category_name = c.product_category_name 
		AND c.product_category_name_english IN ('audio', 'cine_photo', 'electronics', 'computers_accessories', 'musical_instruments', 'music', 'pc_gamer', 'computers', 
			'tablets_printing_image', 'security_and_services', 'signaling_and_security', 'telephony', 'fixed_telephony');
        
/* 2.4. Can you work out the average monthly income of all sellers? Can you work out the average monthly income of Tech sellers? */

WITH tech_products AS (
	SELECT p.product_id FROM products p INNER JOIN product_category_name_translation c  ON p.product_category_name = c.product_category_name 
		AND c.product_category_name_english IN ('audio', 'cine_photo', 'electronics', 'computers_accessories', 'musical_instruments', 'music', 'pc_gamer', 'computers', 
			'tablets_printing_image', 'security_and_services', 'signaling_and_security', 'telephony', 'fixed_telephony')
), main_data AS (
	SELECT
		oi.seller_id, 
		MONTH(o.order_purchase_timestamp) AS purchase_month,
		(CASE WHEN oi.product_id IN (SELECT product_id FROM tech_products) THEN 1 ELSE 0 END) is_tech, 
		ROUND(SUM(oi.price)) monthly_rev
	FROM orders o INNER JOIN order_items oi ON oi.order_id = o.order_id AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
	GROUP BY oi.seller_id, purchase_month, is_tech
) SELECT is_tech, ROUND(AVG(monthly_rev)) FROM main_data GROUP BY is_tech
UNION
SELECT '0 & 1', ROUND(AVG(monthly_rev)) FROM main_data
UNION
SELECT 'All', ROUND(AVG(monthly_rev)) FROM (
SELECT 
	oi.seller_id, 
    MONTH(o.order_purchase_timestamp) AS purchase_month, 
    ROUND(SUM(oi.price), 2) AS monthly_rev
FROM order_items oi INNER JOIN orders o ON oi.order_id = o.order_id AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
GROUP BY oi.seller_id, purchase_month
ORDER BY oi.seller_id, purchase_month) X;

-- 3. In relation to the delivery time:

/* 3.1. What’s the average time between the order being placed and the product being delivered? */
-- The order is placed once it's approved
SELECT 
	ROUND(AVG(TIMESTAMPDIFF(MINUTE, order_approved_at, order_delivered_customer_date)), 2) AS diff_minutes, 
	ROUND(AVG(TIMESTAMPDIFF(HOUR, order_approved_at, order_delivered_customer_date)), 2) AS diff_hours, 
    ROUND(AVG(TIMESTAMPDIFF(DAY, order_approved_at, order_delivered_customer_date)), 2) AS diff_days
FROM orders WHERE order_approved_at IS NOT NULL AND order_delivered_customer_date IS NOT NULL;

/* 3.2. How many orders are delivered on time vs orders delivered with a delay? */
-- An order is delivered on time if delivery_date < estimated_date + 8 (My choice)

SELECT 
	COUNT(*) total_delivered, 
	COUNT(CASE WHEN TIMESTAMPDIFF(HOUR, order_estimated_delivery_date, order_delivered_customer_date) < 8 THEN 1 END) on_time_count, 
    ROUND(100 * ((COUNT(CASE WHEN TIMESTAMPDIFF(HOUR, order_estimated_delivery_date, order_delivered_customer_date) < 8 THEN 1 END)) / (COUNT(*)))) on_time_percentage, 
	COUNT(CASE WHEN TIMESTAMPDIFF(HOUR, order_estimated_delivery_date, order_delivered_customer_date) >= 8 THEN 1 END) delayed_count, 
    ROUND(100 * ((COUNT(CASE WHEN TIMESTAMPDIFF(HOUR, order_estimated_delivery_date, order_delivered_customer_date) >= 8 THEN 1 END)) / (COUNT(*)))) delayed_percentage
FROM orders WHERE order_estimated_delivery_date IS NOT NULL AND order_delivered_customer_date IS NOT NULL;

SELECT 'On Time' AS category, COUNT(*) AS total_count, ROUND(((COUNT(*)) / (SELECT COUNT(*) FROM orders WHERE order_estimated_delivery_date IS NOT NULL AND order_delivered_customer_date IS NOT NULL)) * 100) AS percentage
FROM orders WHERE order_estimated_delivery_date IS NOT NULL AND order_delivered_customer_date IS NOT NULL
AND TIMESTAMPDIFF(HOUR, order_estimated_delivery_date, order_delivered_customer_date) < 8
UNION
SELECT 'Delayed' AS category, COUNT(*) AS total_count, ROUND(((COUNT(*)) / (SELECT COUNT(*) FROM orders WHERE order_estimated_delivery_date IS NOT NULL AND order_delivered_customer_date IS NOT NULL)) * 100) AS percentage
FROM orders WHERE order_estimated_delivery_date IS NOT NULL AND order_delivered_customer_date IS NOT NULL
AND TIMESTAMPDIFF(HOUR, order_estimated_delivery_date, order_delivered_customer_date) >= 8;

/* 3.3. Is there any pattern for delayed orders, e.g. big products being delayed more often? */

-- This query orders partition records into 4 groups according to volume and check the percentage of delayed orders within each group
WITH order_sizes AS (
  SELECT
	oi.order_id,
	SUM(p.product_length_cm * p.product_height_cm * p.product_width_cm) AS volume_cm3
  FROM order_items oi
  JOIN products p ON p.product_id = oi.product_id
  WHERE product_length_cm IS NOT NULL OR product_height_cm IS NOT NULL OR product_width_cm IS NOT NULL OR product_weight_g IS NOT NULL
  GROUP BY oi.order_id
),
base AS (
  SELECT
	s.volume_cm3,
	TIMESTAMPDIFF(HOUR, order_estimated_delivery_date, order_delivered_customer_date) >= 8 AS is_late,
    -- NTILE first order the records by volume then devide the total count by 4 and give each record a group number
	NTILE(4) OVER (ORDER BY s.volume_cm3) AS group_number
  FROM orders o INNER JOIN order_sizes s ON s.order_id = o.order_id
  WHERE o.order_estimated_delivery_date IS NOT NULL AND o.order_delivered_customer_date IS NOT NULL
)
SELECT group_number,
       COUNT(*) AS num_of_records,
       MIN(volume_cm3) AS min_vol,
       MAX(volume_cm3) AS max_vol,
       AVG(is_late) AS late_rate, 
       ROUND(100* (SUM(is_late) / COUNT(*))) late_percentage
FROM base
GROUP BY group_number
ORDER BY group_number;
-- Percentages of delayed orders are the same within the 4 groups, which means no relation between volume and orders being delayed

-- Same query but partition according to weight
WITH order_sizes AS (
  SELECT
	oi.order_id,
	SUM(p.product_weight_g) AS weight_g
  FROM order_items oi
  JOIN products p ON p.product_id = oi.product_id
  WHERE product_length_cm IS NOT NULL OR product_height_cm IS NOT NULL OR product_width_cm IS NOT NULL OR product_weight_g IS NOT NULL
  GROUP BY oi.order_id
),
base AS (
  SELECT
	s.weight_g,
	TIMESTAMPDIFF(HOUR, order_estimated_delivery_date, order_delivered_customer_date) >= 8 AS is_late,
    -- NTILE first order the records by volume then devide the total count by 4 and give each record a group number
	NTILE(4) OVER (ORDER BY s.weight_g) AS group_number
  FROM orders o INNER JOIN order_sizes s ON s.order_id = o.order_id
  WHERE o.order_estimated_delivery_date IS NOT NULL AND o.order_delivered_customer_date IS NOT NULL
)
SELECT group_number,
       COUNT(*) AS num_of_records,
       MIN(weight_g) AS min_weight,
       MAX(weight_g) AS max_weight,
       AVG(is_late) AS late_rate, 
       ROUND(100* (SUM(is_late) / COUNT(*))) late_percentage
FROM base
GROUP BY group_number
ORDER BY group_number;
-- Percentages of delayed orders are close within the 4 groups, which means no relation between volume and orders being delayed

-- A comparison between (On-time, Delayed) vs (Weight, Volume)
WITH new_orders AS (SELECT
	o.order_id, 
    p.product_weight_g, 
    (product_length_cm * product_height_cm * product_width_cm) AS product_volume, 
    o.order_estimated_delivery_date, 
    o.order_delivered_customer_date
FROM orders o INNER JOIN order_items oi ON o.order_id = oi.order_id 
	AND o.order_estimated_delivery_date IS NOT NULL AND o.order_delivered_customer_date IS NOT NULL
INNER JOIN products p ON oi.product_id = p.product_id
) SELECT 
	'On-time' type, 
	COUNT(DISTINCT order_id) AS orders_count, 
	MIN(product_weight_g) AS min_weight, 
	ROUND(AVG(product_weight_g)) AS avg_weight, 
	MAX(product_weight_g) AS max_weight, 
	MIN(product_volume) AS min_volume, 
	ROUND(AVG(product_volume)) AS avg_volume, 
	MAX(product_volume) AS max_volume
FROM new_orders
WHERE TIMESTAMPDIFF(HOUR, order_estimated_delivery_date, order_delivered_customer_date) < 8
UNION ALL
SELECT 
	'Delayed' type, 
	COUNT(DISTINCT order_id) AS orders_count, 
	MIN(product_weight_g) AS min_weight, 
	ROUND(AVG(product_weight_g)) AS avg_weight, 
	MAX(product_weight_g) AS max_weight, 
	MIN(product_volume) AS min_volume, 
	ROUND(AVG(product_volume)) AS avg_volume, 
	MAX(product_volume) AS max_volume
FROM new_orders
WHERE TIMESTAMPDIFF(HOUR, order_estimated_delivery_date, order_delivered_customer_date) >= 8;
-- Again nUmbers don't suggest any pattern

-- Only 1 tech category out of top 5 categories experiencing delay
-- Looking at top 5 categories being delayed, nothing suggest a pattern involving categories or their products' sizes
SELECT 
	product_category_name_english, 
    COUNT(order_id) total_orders, 
    SUM(is_late) delayed_orders, 
    -- percentage of late orders out of the same category total orders
    ROUND(100 * ((SUM(is_late)) / (COUNT(order_id)))) percentage
FROM (SELECT 
	o.order_id, 
    c.product_category_name_english, 
    ROUND(AVG(CASE WHEN TIMESTAMPDIFF(HOUR, order_estimated_delivery_date, order_delivered_customer_date) >= 8 THEN 1 ELSE 0 END)) is_late
FROM orders o INNER JOIN order_items oi ON o.order_id = oi.order_id AND o.order_estimated_delivery_date IS NOT NULL AND o.order_delivered_customer_date IS NOT NULL
	INNER JOIN products p ON oi.product_id = p.product_id
    INNER JOIN product_category_name_translation c ON p.product_category_name = c.product_category_name
GROUP BY o.order_id, c.product_category_name_english) X
GROUP BY product_category_name_english
ORDER BY percentage DESC;

-- Nothing suggest a pattern involving late delivery and customer city
SELECT 
	city, 
    COUNT(order_id) total_orders, 
    SUM(is_late) delayed_orders, 
    -- percentage of late orders out of the same city total orders
    ROUND(100 * ((SUM(is_late)) / (COUNT(order_id)))) percentage
FROM (SELECT
	o.order_id, 
    g.city, 
    ROUND(AVG(CASE WHEN TIMESTAMPDIFF(HOUR, o.order_estimated_delivery_date, o.order_delivered_customer_date) >= 8 THEN 1 ELSE 0 END)) is_late
FROM orders o INNER JOIN customers c ON o.customer_id = c.customer_id
	INNER JOIN geo g on c.customer_zip_code_prefix = g.zip_code_prefix
WHERE o.order_estimated_delivery_date IS NOT NULL AND o.order_delivered_customer_date IS NOT NULL
GROUP BY o.order_id, g.city) X
GROUP BY city
ORDER BY total_orders DESC;