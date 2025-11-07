-- Tạo bảng customers
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50)
);

-- Tạo bảng orders
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    order_date DATE,
    total_price DECIMAL(10,2)
);

-- Tạo bảng order_items
CREATE TABLE order_items (
    item_id SERIAL PRIMARY KEY,
    order_id INT REFERENCES orders(order_id),
    product_id INT,
    quantity INT,
    price DECIMAL(10,2)
);

-- Insert dữ liệu vào bảng customers
INSERT INTO customers (customer_id, customer_name, city) VALUES
(1, 'Nguyễn Văn A', 'Hà Nội'),
(2, 'Trần Thị B', 'Đà Nẵng'),
(3, 'Lê Văn C', 'Hồ Chí Minh'),
(4, 'Phạm Thị D', 'Hà Nội');

-- Insert dữ liệu vào bảng orders
INSERT INTO orders (order_id, customer_id, order_date, total_price) VALUES
(101, 1, '2024-12-20', 3000),
(102, 2, '2025-01-05', 1500),
(103, 1, '2025-02-10', 2500),
(104, 3, '2025-02-15', 4000),
(105, 4, '2025-03-01', 800);

-- Insert dữ liệu vào bảng order_items
INSERT INTO order_items (item_id, order_id, product_id, quantity, price) VALUES
(1, 101, 1, 2, 1500),
(2, 102, 2, 1, 1500),
(3, 103, 3, 5, 500),
(4, 104, 2, 4, 1000);
-- YÊU CẦU 1: Viết truy vấn hiển thị tổng doanh thu và tổng số đơn hàng của mỗi khách hàng
--            a. Chỉ hiển thị khách hàng có tổng doanh thu > 2000
--            b. Dùng ALIAS: total_revenue và order_count
Select o.customer_id,sum(o.total_price) as total_revenue,count(o.order_id) as order_count from Orders as o
join customers as ct on ct.customer_id = o.customer_id
group by o.customer_id 
having sum(o.total_price) > 2000
-- YÊU CẦU 2: Viết truy vấn con (Subquery) để tìm doanh thu trung bình của tất cả khách hàng
--            a. Sau đó hiển thị những khách hàng có doanh thu lớn hơn mức trung bình đó
Select ct.customer_id, 
sum(o.total_price) 
from customers as ct inner join orders as o on ct.customer_id = o.customer_id
group by ct.customer_id
having sum(o.total_price) > (
Select avg(o.total_price) as total from orders as o  join customers as ct on ct.customer_id = o.customer_id);  
-- YÊU CẦU 3: Dùng HAVING + GROUP BY để lọc ra thành phố có tổng doanh thu cao nhất
-- ================================================================

SELECT 
    customers.city AS thanh_pho,
    SUM(orders.total_price) AS tong_doanh_thu,
    COUNT(orders.order_id) AS so_don_hang
FROM customers
INNER JOIN orders ON customers.customer_id = orders.customer_id
GROUP BY customers.city
ORDER BY tong_doanh_thu DESC
LIMIT 1;
-- YÊU CẦU 4: (Mở rộng) Hãy dùng INNER JOIN giữa customers, orders, order_items 
--            để hiển thị chi tiết:
--            a. Tên khách hàng, tên thành phố, tổng sản phẩm đã mua, tổng chi tiêu
-- ================================================================

SELECT 
    customers.customer_id,
    customers.customer_name AS ten_khach_hang,
    customers.city AS thanh_pho,
    COUNT(order_items.item_id) AS so_san_pham_da_mua,
    SUM(order_items.quantity) AS tong_so_luong,
    SUM(order_items.quantity * order_items.price) AS tong_chi_tieu
FROM customers
INNER JOIN orders ON customers.customer_id = orders.customer_id
INNER JOIN order_items ON orders.order_id = order_items.order_id
GROUP BY customers.customer_id, customers.customer_name, customers.city
ORDER BY tong_chi_tieu DESC;
