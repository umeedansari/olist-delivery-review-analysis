-- 03_checks.sql | Olist raw data quality checks

-- 1. Row / distinct counts
select count(distinct customer_unique_id) as unique_customers from customers;
select count(*) as geo_rows from geolocation;
select count(distinct order_id) from order_items;
select count(distinct order_id) from order_payments;
select count(distinct review_id) from order_reviews;
select count(distinct order_id) from order_reviews;
select count(distinct order_id) from orders;
select count(*) from product_category_translation;
select count(distinct product_id) from products;
select count(distinct seller_id) from sellers;

-- 2. Orders per status
select order_status, count(*) as orders
from orders
group by order_status
order by orders desc;

-- 3. Orders with no items: count, then statuses
select count(*)
from orders o
left join order_items i on i.order_id = o.order_id
where i.order_id is null;

select o.order_status, count(*) as orders
from orders o
left join order_items i on i.order_id = o.order_id
where i.order_id is null
group by o.order_status
order by orders desc;

-- 4a. Delivery date present but status not delivered
select count(*) from orders
where order_delivered_customer_date is not null
  and order_status <> 'delivered';

-- 4b. Status delivered but delivery date NULL
select count(*) from orders
where order_delivered_customer_date is null
  and order_status = 'delivered';

-- 5. Delivered before purchased
select count(*) from orders
where order_delivered_customer_date < order_purchase_timestamp;

-- 6. Orders per year-month
select extract(year from order_purchase_timestamp)  as yr,
       extract(month from order_purchase_timestamp) as mth,
       count(*) as orders
from orders
group by yr, mth
order by yr, mth;

-- 7. Repeat customers (includes canceled orders)
with customer_orders as (
    select c.customer_unique_id, count(o.order_id) as n_orders
    from customers c
    join orders o on o.customer_id = c.customer_id
    group by c.customer_unique_id
)
select count(*) filter (where n_orders > 1) as repeat_customers,
       count(*)                             as total_customers,
       round(count(*) filter (where n_orders > 1) * 100.0 / count(*), 2) as repeat_pct
from customer_orders;

-- 8. Orders with more than one review
select count(*)
from (
    select order_id
    from order_reviews
    group by order_id
    having count(*) > 1
) t;