use project ;

show tables;

desc customers;

desc order_details;

desc orders;

desc products;

select * from customers;

select * from order_details;

select * from orders;

select * from products;

 --                                              --
 -- Adding primary key and foreign fey in tables --
 
 -- Customers table
alter table customers 
add constraint pk_customers primary key (customer_id);

-- Products table
alter table products 
add constraint pk_products primary key (product_id);

-- Orders table
alter table orders 
add constraint pk_orders primary key (order_id);

-- OrderDetails table
alter table order_details 
add constraint pk_orderdetails primary key (order_detail_id);

-- -----------------------------------------------------------------------------------------------

-- Adding thr foreign key to connect tables --
-- Orders → Customers
alter table orders 
add constraint fk_orders_customer
foreign key (customer_id) references customers(customer_id);

-- OrderDetails → Orders
alter table order_details 
add constraint fk_orderdetails_order
foreign key (order_id) references orders(order_id);

-- OrderDetails → Products
alter table order_details 
add constraint fk_orderdetails_product
foreign key (product_id) references products(product_id);

--                                    --
-- Basic Selection & Filtering Queries--
 -- 1.Show the first 20 rows of the customers table. --
 select * from  customers limit 20;

-- 2. Retrieves customers whose country is mexico. --
select * from  customers where Country="Mexico";

-- 3. List all products in the Electronics category. --
select * from products where Category="Electronics";

-- 4. Find orders placed in 2024. -- 
select * from orders where year(order_date)=2024;

-- 5.Show the 10 most expensive products. --
select product_id, product_name, price
from products
order by price desc
limit 10;


 -- Aggregation Queries --
-- 6.Count the total number of customers. --
select count(*) as Total_Customers from Customers;

-- 6. Calculate the average price of all products. --
select avg(price) as avg_price from products;

-- 7. Count orders for each payment method. -- 
select payment_method,count(*) as Total_Orders from Orders
Group by payment_method;

-- 8. Compute total revenue from all orders. -- 
select  sum(total_amount) as total_revenue from orders;

-- 9.Find the customer with the highest loyalty points. --
select first_name, last_name, loyalty_points
from customers
order by loyalty_points desc
limit 1;

 --                             --
 -- Joins --
-- 10. List all orders with customer names. --
select o.order_id, c.first_name, c.last_name, o.order_date
from orders o
join customers c on o.customer_id = c.customer_id;

-- 11.Show all products in each order. --
select o.order_id, p.product_name, od.quantity
from order_details od
join orders o on od.order_id = o.order_id
join products p on od.product_id = p.product_id;

-- 12. Customers who never placed an order. --
select c.customer_id, c.first_name, c.last_name
from customers ca
left join orders o on c.customer_id = o.customer_id
where o.order_id is null;

-- 13. Create a view for customer spending. -- 
create view customer_order_summary as
select c.customer_id, c.first_name, c.last_name,
       count(o.order_id) as total_orders,
       sum(o.total_amount) as total_spent
from customers c
join orders o on c.customer_id = o.customer_id
group by c.customer_id, c.first_name, c.last_name;
 
-- 14. Find top 5 customers by spending using the view. -- 
select * 
from customer_order_summary
order by total_spent desc
limit 5;

-- 15. Orders with more than 10 items. --
select order_id
from order_details
group by order_id
having sum(quantity) > 10;

-- Window Functions --
-- 16. Rank customers by total spending. --
select c.customer_id, c.first_name, c.last_name,
       sum(o.total_amount) as total_spent,
       rank() over (order by sum(o.total_amount) desc) as rank_by_spending
from customers c
join orders o on c.customer_id = o.customer_id
group by c.customer_id, c.first_name, c.last_name;


-- 17. Previous order date per customer. --
select order_id, customer_id, order_date,
       lag(order_date) over (partition by customer_id order by order_date) as previous_order_date
from orders;

-- String & Date Functions -- 
-- 18. Customers in cities starting with 'B'. --
select first_name, last_name, city
from customers
where city like 'B%';

-- 19. Extract email domain. --
select email, substring_index(email, '@', -1) as domain
from customers;

-- 20 Delivery duration for orders. --
select order_id, datediff(delivery_date, shipping_date) as delivery_days
from orders;

-- 21.Orders in the last 30 days. --
select order_id, order_date
from orders
where order_date >= date_sub(curdate(), interval 30 day);

-- 22. Top-selling products per category.. --
select category, product_name, sum(quantity) as total_sold,
       rank() over (partition by category order by sum(quantity) desc) as rank_in_category
from order_details od
join products p on od.product_id = p.product_id
group by category, product_name;

