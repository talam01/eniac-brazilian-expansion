-- This average is only for prices tags, should be used only in specific cases
SELECT 'prices tags', ROUND(AVG(DISTINCT oi.price)) avrg
FROM order_items oi INNER JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
UNION
-- This average is for all sold prices
SELECT 'sold prices', ROUND(AVG(oi.price)) avrg
FROM order_items oi INNER JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
UNION
-- Avg. Sold Tech prices
-- 278
SELECT 'Sold Tech prices', ROUND(AVG(oi.price)) avrg
FROM order_items oi INNER JOIN orders o ON oi.order_id = o.order_id AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
INNER JOIN products p ON p.product_id = oi.product_id
INNER JOIN product_category_name_translation c ON p.product_category_name = c.product_category_name 
	AND c.product_category_name_english IN ('audio', 'cine_photo', 'electronics', 'computers_accessories', 'musical_instruments', 'music', 'pc_gamer', 'computers', 
	'tablets_printing_image', 'security_and_services', 'signaling_and_security', 'telephony', 'fixed_telephony')
UNION
-- Avg. Orders price
-- 137
SELECT 'Orders price', ROUND(AVG(total_price)) avrg FROM (
SELECT o.order_id, SUM(oi.price) total_price
FROM order_items oi INNER JOIN orders o ON oi.order_id = o.order_id
AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
GROUP BY o.order_id) X
UNION
-- Avg. Tech orders price
-- 121
SELECT 'Tech orders price', ROUND(AVG(total_price)) avrg FROM (
SELECT o.order_id, SUM(oi.price) total_price
FROM order_items oi INNER JOIN orders o ON oi.order_id = o.order_id AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
INNER JOIN products p ON p.product_id = oi.product_id
INNER JOIN product_category_name_translation c ON p.product_category_name = c.product_category_name 
	AND c.product_category_name_english IN ('audio', 'cine_photo', 'electronics', 'computers_accessories', 'musical_instruments', 'music', 'pc_gamer', 'computers', 
	'tablets_printing_image', 'security_and_services', 'signaling_and_security', 'telephony', 'fixed_telephony')
GROUP BY o.order_id) X;


-- Comparing Magist's sales with Eniac figures
SELECT
  'Items' type, 
  COUNT(*) AS total_sold,
  SUM(oi.price > 540) AS above_threshold,
  ROUND(100 * SUM(oi.price > 540) / COUNT(*), 2) AS pct_above_threshold,
  ROUND(SUM(oi.price), 2) AS total_revenue, 
  ROUND(SUM(CASE WHEN oi.price > 540 THEN oi.price END), 2) AS revenue_above_threshold, 
  ROUND(100 * SUM(CASE WHEN oi.price > 540 THEN oi.price END) / SUM(oi.price), 2) AS pct_revenue_above_threshold
FROM order_items oi JOIN orders o ON oi.order_id = o.order_id AND o.order_status IN ('delivered','shipped','approved','processing')
UNION ALL
SELECT
  'Orders' type, 
  COUNT(*) AS total_sold,
  SUM(total_price > 710) AS above_threshold,
  ROUND(100 * SUM(total_price > 710) / COUNT(*), 2) AS pct_above_threshold,
  ROUND(SUM(total_price), 2) AS total_revenue,
  ROUND(SUM(CASE WHEN total_price> 710 THEN total_price END), 2) AS revenue_above_threshold, 
  ROUND(100 * SUM(CASE WHEN total_price> 710 THEN total_price END) / SUM(total_price), 2) AS pct_revenue_above_threshold
FROM (SELECT o.order_id, SUM(oi.price) total_price
FROM order_items oi INNER JOIN orders o ON oi.order_id = o.order_id
AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
GROUP BY o.order_id) X
UNION ALL
SELECT
  'Tech items' type, 
  COUNT(*) AS total_sold,
  SUM(oi.price > 540) AS above_threshold,
  ROUND(100 * SUM(oi.price > 540) / 111742, 2) AS pct_above_threshold,
  ROUND(SUM(oi.price), 2) AS total_revenue, 
  ROUND(SUM(CASE WHEN oi.price > 540 THEN oi.price END), 2) AS revenue_above_threshold, 
  ROUND(100 * SUM(CASE WHEN oi.price > 540 THEN oi.price END) / 13432874.37, 2) AS pct_revenue_above_threshold
FROM order_items oi JOIN orders o ON oi.order_id = o.order_id AND o.order_status IN ('delivered','shipped','approved','processing')
INNER JOIN products p ON p.product_id = oi.product_id
INNER JOIN product_category_name_translation c ON p.product_category_name = c.product_category_name 
	AND c.product_category_name_english IN ('audio', 'cine_photo', 'electronics', 'computers_accessories', 'musical_instruments', 'music', 'pc_gamer', 'computers', 
	'tablets_printing_image', 'security_and_services', 'signaling_and_security', 'telephony', 'fixed_telephony')
UNION ALL
SELECT
  'Tech orders' type, 
  COUNT(*) AS total_sold,
  SUM(total_price > 710) AS above_threshold,
  ROUND(100 * SUM(total_price > 710) / 97887, 2) AS pct_above_threshold,
  ROUND(SUM(total_price), 2) AS total_revenue,
  ROUND(SUM(CASE WHEN total_price> 710 THEN total_price END), 2) AS revenue_above_threshold, 
  ROUND(100 * SUM(CASE WHEN total_price> 710 THEN total_price END) / 13432874.37, 2) AS pct_revenue_above_threshold
FROM (SELECT o.order_id, SUM(oi.price) total_price
FROM order_items oi INNER JOIN orders o ON oi.order_id = o.order_id AND o.order_status IN ('delivered','shipped','approved','processing')
INNER JOIN products p ON p.product_id = oi.product_id
INNER JOIN product_category_name_translation c ON p.product_category_name = c.product_category_name 
	AND c.product_category_name_english IN ('audio', 'cine_photo', 'electronics', 'computers_accessories', 'musical_instruments', 'music', 'pc_gamer', 'computers', 
	'tablets_printing_image', 'security_and_services', 'signaling_and_security', 'telephony', 'fixed_telephony')
GROUP BY o.order_id) X;


-- Data used to make Prices Distribution chart
WITH tech_products AS (SELECT DISTINCT p.product_id FROM products p INNER JOIN product_category_name_translation c ON p.product_category_name = c.product_category_name 
	AND c.product_category_name_english IN ('audio', 'cine_photo', 'electronics', 'computers_accessories', 'musical_instruments', 'music', 'pc_gamer', 'computers', 
	'tablets_printing_image', 'security_and_services', 'signaling_and_security', 'telephony', 'fixed_telephony'))
SELECT oi.product_id, oi.price, (CASE WHEN oi.product_id IN (SELECT product_id FROM tech_products) THEN 1 ELSE 0 END) AS is_tech
FROM order_items oi INNER JOIN orders o ON oi.order_id = o.order_id
AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing');


-- Data used to make Orders Price Distribution chart
WITH tech_orders AS (SELECT DISTINCT oi.order_id FROM order_items oi INNER JOIN orders o ON oi.order_id = o.order_id
INNER JOIN products p ON p.product_id = oi.product_id
INNER JOIN product_category_name_translation c ON p.product_category_name = c.product_category_name 
	AND c.product_category_name_english IN ('audio', 'cine_photo', 'electronics', 'computers_accessories', 'musical_instruments', 'music', 'pc_gamer', 'computers', 
	'tablets_printing_image', 'security_and_services', 'signaling_and_security', 'telephony', 'fixed_telephony'))
SELECT o.order_id, SUM(oi.price) AS order_rev, (CASE WHEN o.order_id IN (SELECT order_id FROM tech_orders) THEN 1 ELSE 0 END) AS is_tech
FROM order_items oi INNER JOIN orders o ON oi.order_id = o.order_id
AND o.order_status IN ('delivered', 'shipped', 'approved', 'processing')
GROUP BY o.order_id;

-- Customers don't have a profile, a customer gets a new id for each purchase, so we can't do any study on customers
SELECT customer_id, MIN(order_purchase_timestamp) purchase_date, COUNT(order_purchase_timestamp) purchase_count FROM orders GROUP BY customer_id ORDER BY purchase_count DESC;


-- Data used to make Monthly Revenue chart
SELECT 
	YEAR(order_purchase_timestamp) year,
	MONTH(order_purchase_timestamp) month,
    COUNT(o.order_id) order_count, 
    ROUND(SUM(oi.price)) AS rev
FROM orders o INNER JOIN order_items oi ON oi.order_id = o.order_id
WHERE order_status IN ('delivered', 'shipped', 'approved', 'processing')
GROUP BY YEAR(order_purchase_timestamp), MONTH(order_purchase_timestamp) 
ORDER BY YEAR(order_purchase_timestamp), MONTH(order_purchase_timestamp);


-- Data used to make Delivery stages bar chart
-- average of per-order ratios
WITH X AS (SELECT order_id, customer_id, 
	order_purchase_timestamp, 
	order_approved_at, TIMESTAMPDIFF(MINUTE, order_purchase_timestamp, order_approved_at) purchase_approved, 
    -- This stage percentage of full delivery duration
	ROUND(((TIMESTAMPDIFF(MINUTE, order_purchase_timestamp, order_approved_at) / TIMESTAMPDIFF(MINUTE, order_purchase_timestamp, order_delivered_customer_date))* 100)) purchase_approved_percetage, 
	order_delivered_carrier_date, TIMESTAMPDIFF(MINUTE, order_approved_at, order_delivered_carrier_date) approved_carrier, 
	ROUND(((TIMESTAMPDIFF(MINUTE, order_approved_at, order_delivered_carrier_date) / TIMESTAMPDIFF(MINUTE, order_purchase_timestamp, order_delivered_customer_date))* 100)) approved_carrier_percetage,
	order_delivered_customer_date, TIMESTAMPDIFF(MINUTE, order_delivered_carrier_date, order_delivered_customer_date) carrier_delivered, 
	ROUND(((TIMESTAMPDIFF(MINUTE, order_delivered_carrier_date, order_delivered_customer_date) / TIMESTAMPDIFF(MINUTE, order_purchase_timestamp, order_delivered_customer_date))* 100)) carrier_delivered_percetage,
	TIMESTAMPDIFF(MINUTE, order_purchase_timestamp, order_delivered_customer_date) purchase_delivered
FROM orders
-- Make sure no NULL vlaues
WHERE order_approved_at IS NOT NULL AND order_delivered_carrier_date IS NOT NULL AND order_delivered_customer_date IS NOT NULL 
-- Exclude records where carrier_date > customer_date
AND TIMESTAMPDIFF(MINUTE, order_delivered_carrier_date, order_delivered_customer_date) > 0
-- Exclude records where approve_date > carrier_date
AND TIMESTAMPDIFF(MINUTE, order_approved_at, order_delivered_carrier_date) > 0), 
-- Select only orders where seller and customer are in the same city
Y AS (SELECT * FROM X WHERE order_id IN (
	SELECT DISTINCT o.order_id FROM orders o 
	INNER JOIN order_items oi ON o.order_id = oi.order_id
	INNER JOIN customers c ON o.customer_id = c.customer_id
	INNER JOIN sellers s ON oi.seller_id = s.seller_id
	INNER JOIN geo cg ON c.customer_zip_code_prefix = cg.zip_code_prefix
	INNER JOIN geo sg ON s.seller_zip_code_prefix = sg.zip_code_prefix
    -- Get only orders being purchased from 1 seller
    WHERE o.order_id IN (SELECT DISTINCT order_id FROM order_items GROUP BY order_id HAVING COUNT(DISTINCT seller_id) = 1)
    -- Get only orders where seller and customer are in the same city
	AND cg.city = sg.city)), 
-- Select only orders with Tech products
Z AS (SELECT * FROM X WHERE order_id IN (
	SELECT DISTINCT order_id FROM order_items oi INNER JOIN products p ON p.product_id = oi.product_id
		INNER JOIN product_category_name_translation c  ON p.product_category_name = c.product_category_name 
		AND c.product_category_name_english IN ('audio', 'cine_photo', 'electronics', 'computers_accessories', 'musical_instruments', 'music', 
		'pc_gamer', 'computers', 'tablets_printing_image', 'security_and_services', 'signaling_and_security', 'telephony', 'fixed_telephony')))
-- Results from X, and Z are similar
SELECT
	'X' source, 
	'purchase_approved' part, 
    ROUND(AVG(purchase_approved)) min_diff_avg,
    ROUND(AVG(purchase_approved) / 60, 1) hour_diff_avg, 
    ROUND(AVG(purchase_approved) / 60 / 24, 1) day_diff_avg, 
    ROUND(AVG(purchase_approved_percetage)) percetage_avg
FROM X
UNION
SELECT
	'Y' source, 
	'purchase_approved' part, 
    ROUND(AVG(purchase_approved)) min_diff_avg,
    ROUND(AVG(purchase_approved) / 60, 1) hour_diff_avg, 
    ROUND(AVG(purchase_approved) / 60 / 24, 1) day_diff_avg, 
    ROUND(AVG(purchase_approved_percetage)) percetage_avg
FROM Y
UNION
SELECT
	'X' source, 
	'approved_carrier' part, 
    ROUND(AVG(approved_carrier)) min_diff_avg,
    ROUND(AVG(approved_carrier) / 60, 1) hour_diff_avg, 
    ROUND(AVG(approved_carrier) / 60 / 24, 1) day_diff_avg, 
    ROUND(AVG(approved_carrier_percetage)) percetage_avg
FROM X
UNION
SELECT
	'Y' source, 
	'approved_carrier' part, 
    ROUND(AVG(approved_carrier)) min_diff_avg,
    ROUND(AVG(approved_carrier) / 60, 1) hour_diff_avg, 
    ROUND(AVG(approved_carrier) / 60 / 24, 1) day_diff_avg, 
    ROUND(AVG(approved_carrier_percetage)) percetage_avg
FROM Y
UNION
SELECT
	'X' source, 
	'carrier_delivered' part, 
    ROUND(AVG(carrier_delivered)) min_diff_avg,
    ROUND(AVG(carrier_delivered) / 60, 1) hour_diff_avg, 
    ROUND(AVG(carrier_delivered) / 60 / 24, 1) day_diff_avg, 
    ROUND(AVG(carrier_delivered_percetage)) percetage_avg
FROM X
UNION
SELECT
	'Y' source, 
	'carrier_delivered' part, 
    ROUND(AVG(carrier_delivered)) min_diff_avg,
    ROUND(AVG(carrier_delivered) / 60, 1) hour_diff_avg, 
    ROUND(AVG(carrier_delivered) / 60 / 24, 1) day_diff_avg, 
    ROUND(AVG(carrier_delivered_percetage)) percetage_avg
FROM Y
UNION
SELECT
	'X' source, 
	'purchase_delivered' part, 
    ROUND(AVG(purchase_delivered)) min_diff_avg, 
    ROUND(AVG(purchase_delivered) / 60, 1) hour_diff_avg, 
    ROUND(AVG(purchase_delivered) / 60 / 24, 1) day_diff_avg, 
    '100' percetage_avg
FROM X
UNION
SELECT
	'Y' source, 
	'purchase_delivered' part, 
    ROUND(AVG(purchase_delivered)) min_diff_avg, 
    ROUND(AVG(purchase_delivered) / 60, 1) hour_diff_avg, 
    ROUND(AVG(purchase_delivered) / 60 / 24, 1) day_diff_avg, 
    '100' percetage_avg
FROM Y;


-- Data used to make Reviews calegories bar chart
SELECT
	'All reviews' category, 
    COUNT(CASE WHEN review_score = 1 THEN 1 END) AS score_1,
    COUNT(CASE WHEN review_score = 2 THEN 1 END) AS score_2,
    COUNT(CASE WHEN review_score = 3 THEN 1 END) AS score_3,
    COUNT(CASE WHEN review_score = 4 THEN 1 END) AS score_4,
    COUNT(CASE WHEN review_score = 5 THEN 1 END) AS score_5, 
    COUNT(CASE WHEN review_score < 4 THEN 1 END) AS score_bad, 
    COUNT(CASE WHEN review_score >= 4 THEN 1 END) AS score_good, 
    COUNT(*) AS score_all
FROM order_reviews
UNION
SELECT
	'All reviews with comment' category, 
    COUNT(CASE WHEN review_score = 1 THEN 1 END) AS score_1,
    COUNT(CASE WHEN review_score = 2 THEN 1 END) AS score_2,
    COUNT(CASE WHEN review_score = 3 THEN 1 END) AS score_3,
    COUNT(CASE WHEN review_score = 4 THEN 1 END) AS score_4,
    COUNT(CASE WHEN review_score = 5 THEN 1 END) AS score_5, 
    COUNT(CASE WHEN review_score < 4 THEN 1 END) AS score_bad, 
    COUNT(CASE WHEN review_score >= 4 THEN 1 END) AS score_good, 
    COUNT(*) AS score_all
FROM order_reviews
WHERE review_comment_message IS NOT NULL AND TRIM(review_comment_message) != ''
UNION
SELECT
	'Late or not received' category, 
    COUNT(CASE WHEN review_score = 1 THEN 1 END) AS score_1,
    COUNT(CASE WHEN review_score = 2 THEN 1 END) AS score_2,
    COUNT(CASE WHEN review_score = 3 THEN 1 END) AS score_3,
    COUNT(CASE WHEN review_score = 4 THEN 1 END) AS score_4,
    COUNT(CASE WHEN review_score = 5 THEN 1 END) AS score_5, 
    COUNT(CASE WHEN review_score < 4 THEN 1 END) AS score_bad, 
    COUNT(CASE WHEN review_score >= 4 THEN 1 END) AS score_good, 
    COUNT(*) AS score_all
FROM order_reviews
WHERE LOWER(TRIM(review_comment_message)) LIKE '%atras%'
   OR LOWER(TRIM(review_comment_message)) LIKE '%demor%'
   OR LOWER(TRIM(review_comment_message)) LIKE '%não recebi%'
   OR LOWER(TRIM(review_comment_message)) LIKE '%não chegou%'
   OR LOWER(TRIM(review_comment_message)) LIKE '%não entrega%'
UNION
SELECT
	'Wrong or incomplete' category, 
    COUNT(CASE WHEN review_score = 1 THEN 1 END) AS score_1,
    COUNT(CASE WHEN review_score = 2 THEN 1 END) AS score_2,
    COUNT(CASE WHEN review_score = 3 THEN 1 END) AS score_3,
    COUNT(CASE WHEN review_score = 4 THEN 1 END) AS score_4,
    COUNT(CASE WHEN review_score = 5 THEN 1 END) AS score_5, 
    COUNT(CASE WHEN review_score < 4 THEN 1 END) AS score_bad, 
    COUNT(CASE WHEN review_score >= 4 THEN 1 END) AS score_good, 
    COUNT(*) AS score_all
FROM order_reviews
WHERE LOWER(TRIM(review_comment_message)) LIKE '%errado%'
   OR LOWER(TRIM(review_comment_message)) LIKE '%diferente%'
   OR LOWER(TRIM(review_comment_message)) LIKE '%trocad%'
   OR LOWER(TRIM(review_comment_message)) LIKE '%faltando%'
   OR LOWER(TRIM(review_comment_message)) LIKE '%faltou%'
   OR LOWER(TRIM(review_comment_message)) LIKE '%incompleto%'
UNION
SELECT
	'Damaged or defective' category, 
    COUNT(CASE WHEN review_score = 1 THEN 1 END) AS score_1,
    COUNT(CASE WHEN review_score = 2 THEN 1 END) AS score_2,
    COUNT(CASE WHEN review_score = 3 THEN 1 END) AS score_3,
    COUNT(CASE WHEN review_score = 4 THEN 1 END) AS score_4,
    COUNT(CASE WHEN review_score = 5 THEN 1 END) AS score_5, 
    COUNT(CASE WHEN review_score < 4 THEN 1 END) AS score_bad, 
    COUNT(CASE WHEN review_score >= 4 THEN 1 END) AS score_good, 
    COUNT(*) AS score_all
FROM order_reviews
WHERE LOWER(TRIM(review_comment_message)) LIKE '%quebrad%'
   OR LOWER(TRIM(review_comment_message)) LIKE '%danificad%'
   OR LOWER(TRIM(review_comment_message)) LIKE '%amassad%'
   OR LOWER(TRIM(review_comment_message)) LIKE '%defeito%'
UNION
SELECT
	'The Post Office' category, 
    COUNT(CASE WHEN review_score = 1 THEN 1 END) AS score_1,
    COUNT(CASE WHEN review_score = 2 THEN 1 END) AS score_2,
    COUNT(CASE WHEN review_score = 3 THEN 1 END) AS score_3,
    COUNT(CASE WHEN review_score = 4 THEN 1 END) AS score_4,
    COUNT(CASE WHEN review_score = 5 THEN 1 END) AS score_5, 
    COUNT(CASE WHEN review_score < 4 THEN 1 END) AS score_bad, 
    COUNT(CASE WHEN review_score >= 4 THEN 1 END) AS score_good, 
    COUNT(*) AS score_all
FROM order_reviews
WHERE LOWER(TRIM(review_comment_message)) LIKE '%correio%'
   OR LOWER(TRIM(review_comment_message)) LIKE '%carteiro%'
   OR LOWER(TRIM(review_comment_message)) LIKE '%sedex%'
   OR LOWER(TRIM(review_comment_message)) LIKE '%agencia%'
   OR LOWER(TRIM(review_comment_message)) LIKE '%agência%';
