-- 03_checks.sql | Olist data quality checks

-- 1. Row / distinct counts
select count(distinct customer_unique_id) as unique_customers from customers;   -- 96096
select count(*) as geo_rows from geolocation; --1000163
select count(distinct order_id) from order_items; --  98666
select count(distinct order_id) from order_payments; -- 99440
select count(distinct review_id) from order_reviews; --98410
select count(distinct order_id) from order_reviews; --98673
select count(distinct order_id) from orders; -- 99441
select count(*) from product_category_translation; --71
select count(distinct product_id) from products; -- 32951
select count(distinct seller_id) from sellers; --3095

-- 2. Orders per status
select order_status, count(*) as orders
from orders
group by order_status
order by orders desc;

-- 3. Orders with no items: count, then statuses
select count(*)
from orders o
left join order_items i on i.order_id = o.order_id
where i.order_id is null; --775

select o.order_status, count(*) as orders
from orders o
left join order_items i on i.order_id = o.order_id
where i.order_id is null
group by o.order_status
order by orders desc;

-- 4a. Delivery date present but status not delivered
select count(*) from orders
where order_delivered_customer_date is not null
  and order_status <> 'delivered'; --6

-- 4b. Status delivered but delivery date NULL
select count(*) from orders
where order_delivered_customer_date is null
  and order_status = 'delivered'; --8

-- 5. Delivered before purchased
select count(*) from orders
where order_delivered_customer_date < order_purchase_timestamp; --0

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
) t; --547