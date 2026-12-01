-- 04_clean_views.sql | one row per delivered order, Jan 2017 to Aug 2018
drop view if exists clean_orders;

create view clean_orders as
with latest_review as (
    select order_id, review_score,
           row_number() over (
               partition by order_id
               order by review_answer_timestamp desc
           ) as rn
    from order_reviews
)
select o.order_id,
       c.customer_unique_id,
       c.customer_state,
       o.order_purchase_timestamp,
       o.order_delivered_customer_date,
       o.order_estimated_delivery_date,
       round(extract(epoch from (o.order_delivered_customer_date
             - o.order_estimated_delivery_date)) / 86400.0, 1) as days_late,
       (o.order_delivered_customer_date > o.order_estimated_delivery_date) as is_late,
       r.review_score
from orders o
join customers c on c.customer_id = o.customer_id
left join latest_review r on r.order_id = o.order_id and r.rn = 1
where o.order_status = 'delivered'
  and o.order_delivered_customer_date is not null
  and o.order_purchase_timestamp >= '2017-01-01'
  and o.order_purchase_timestamp <  '2018-09-01';

-- View check 1: one row per order (both numbers must match)
select count(*), count(distinct order_id) from clean_orders;

-- View check 2: orders in the view with no review
select count(*)
from clean_orders
where review_score is null;

-- View check 3: orders in the view with no items
select count(*)
from clean_orders o
left join order_items i on i.order_id = o.order_id
where i.order_id is null;