-------------------------- Bài1 -------------------------

ALTER TABLE order_items
ADD COLUMN price_at_purchase DECIMAL(10,2) AFTER quantity
-- UPDATE để điền dữ liệu cho cột mới (lấy từ current_price của products)
UPDATE order_items oi
JOIN products p on oi.product_id  = p.id
SET oi.price_at_purchase = p.current_price
-- Viết query tính tổng tiền đơn hàng sử dụng cột mới
SELECT o.id as order_id, u.full_name as customer_name , SUM(oi.quantity * oi.price_at_purchase) as total_order FROM orders o
JOIN users u on o.user_id = u.id
JOIN order_items oi on o.id = oi.order_id
GROUP BY o.id ,u.full_name


-------------------------- Bài2 -------------------------
SELECT u.id ,u.full_name , SUM(oi.quantity * oi.price_at_purchase) as total_spent FROM users u
JOIN orders o on u.id = o.user_id
JOIN order_items oi on o.id = oi.order_id
WHERE o.order_date >= '2026-01-01' AND o.order_date<'2026-02-01' AND o.status='completed'
GROUP BY u.id , u.full_name
ORDER BY total_spent DESC LIMIT 5


-------------------------- Bài 3 -------------------------
SELECT u.id ,u.full_name,COUNT(cm.user_id) as comment_quantity  FROM users u
JOIN comments cm ON u.id = cm.user_id
GROUP BY u.id ,u.full_name 
ORDER BY comment_quantity DESC
LIMIT 5

-------------------------- Bài 4 -------------------------
SELECT p.id , p.name, p.current_price, count(cm.id) AS comment_count FROM products p
LEFT JOIN comments cm ON p.id = cm.product_id
GROUP BY p.id,p.name,p.current_price
ORDER BY comment_count  DESC

-------------------------- Bài 5 -------------------------
SELECT u.id ,u.full_name ,SUM(oi.price_at_purchase * oi.quantity) as total_cost ,(SELECT AVG(user_total) FROM (SELECT SUM(oi.price_at_purchase * oi.quantity) AS user_total 
FROM order_items oi
JOIN orders o2 on oi.order_id = o2.id 
WHERE o2.order_date >= '2026-01-01' AND o2.order_date < '2026-02-01' 
AND o2.status = 'completed'
GROUP BY o2.user_id)  as avg_total) as avg_cost  FROM users u
JOIN orders o on u.id = o.user_id
JOIN order_items oi on oi.order_id = o.id 
WHERE o.order_date >= '2026-01-01' AND o.order_date < '2026-02-01' 
  AND o.status = 'completed'
GROUP BY u.id,u.full_name
HAVING total_cost>avg_cost

-------------------------- Bài 6 -------------------------
SELECT p.category , p.name ,SUM(oi.quantity) AS total_sold FROM products p
JOIN order_items oi on p.id = oi.product_id 
GROUP BY p.category,p.name
HAVING (p.category, total_sold) IN (SELECT p2.category , MAX(sum_qty) FROM (SELECT product_id , SUM(quantity) as sum_qty FROM order_items 
GROUP BY product_id) as t
JOIN products p2 on t.product_id = p2.id
GROUP BY p2.category)

-------------------------- Bài 7 -------------------------
SELECT u.full_name as 'Tên khách hàng' ,
 IFNULL(table1.total_orders,0) as'Tổng số đơn hàng',
 IFNULL(table1.total_spent,0) as 'Tổng số tiền đã chi' ,
 IFNULL(table2.total_cmt,0) AS 'Số lượng bình luận',
 ROUND(IFNULL(table1.total_spent/table1.total_orders,0),2 )as 'Đơn hàng trung bình (tổng tiền / số đơn)'
FROM users u
LEFT JOIN (
SELECT o.user_id , COUNT(DISTINCT o.id) as total_orders, sum(oi.quantity * oi.price_at_purchase) as total_spent FROM orders o 
JOIN order_items oi on o.id = oi.order_id
WHERE o.status = 'completed' AND o.order_date >= '2026-01-01' AND o.order_date < '2026-02-01'
GROUP BY o.user_id
) as table1 on table1.user_id = u.id
LEFT JOIN (
SELECT cm.user_id ,count(cm.user_id)as total_cmt FROM comments cm 
WHERE cm.created_at >= '2026-01-01' 
      AND cm.created_at < '2026-02-01'
GROUP BY cm.user_id
) as table2 on table2.user_id = u.id 
ORDER BY `Tổng số tiền đã chi` DESC;

-------------------------- Bài 8 -------------------------
SELECT p.id ,p.name, p.current_price ,p.category FROM products p
WHERE p.id NOT IN (
SELECT oi.product_id FROM orders o
JOIN order_items oi on o.id = oi.order_id
WHERE o.`status` ='completed'
GROUP BY oi.product_id
)

-------------------------- Bài 9 -------------------------
SELECT DATE_FORMAT(o.order_date,'%m/%Y') as 'Tháng/Năm' ,
   SUM(oi.price_at_purchase * oi.quantity) as 'Tổng doanh thu',
	 COUNT(DISTINCT o.id)  AS 'Số đơn hàng',
	 ROUND(SUM(oi.quantity * oi.price_at_purchase) / COUNT(DISTINCT o.id), 2) AS 'Giá trị đơn trung bình'
FROM orders o
JOIN order_items oi on o.id = oi.order_id  
WHERE o.status = 'completed'
  AND (
      (o.order_date >= '2025-12-01' AND o.order_date < '2026-01-01') 
      OR 
      (o.order_date >= '2026-01-01' AND o.order_date < '2026-02-01') 
  )
GROUP BY DATE_FORMAT(o.order_date,'%m/%Y') 

-------------------------- Bài 10 -------------------------
SELECT u.full_name as Ten , count(DISTINCT o.id) as SoDonHang, 
 SUM(oi.price_at_purchase * oi.quantity) as TongChiTieu
 FROM users u
JOIN orders o on u.id = o.user_id
LEFT JOIN order_items oi on o.id = oi.order_id
WHERE o.status = 'completed' 
  AND o.order_date >= '2026-01-01' 
  AND o.order_date < '2026-02-01'
GROUP BY u.id, u.full_name
HAVING SoDonHang >= 2 AND TongChiTieu > 30000000