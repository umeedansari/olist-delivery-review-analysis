-- 05_analysis.sql | Olist late delivery vs review score
-- Source: clean_orders (delivered orders, purchases 2017-01-01 to 2018-08-31)
-- Late = delivered after the estimated delivery date
-- Review-based results use only orders with a review (95,560 of 96,203)


-- Q1: late vs on-time review scores
select is_late,
       count(*)                    as orders,
       count(review_score)         as reviewed_orders,
       round(avg(review_score), 2) as avg_score,
       round(count(*) filter (where review_score <= 2) * 100.0
             / count(review_score), 2) as pct_1_2_star
from clean_orders
group by is_late;


-- Q1b: review score by days late (late orders only)
-- Bucket '0-3' includes orders late by under 1 day (days_late rounds to 0.0).
select case
           when days_late <= 3 then '0-3'
           when days_late <= 7 then '4-7'
           else '8+'
       end as late_bucket,
       count(*)                    as orders,
       count(review_score)         as reviewed_orders,
       round(avg(review_score), 2) as avg_score,
       round(count(*) filter (where review_score <= 2) * 100.0
             / count(review_score), 2) as pct_1_2_star
from clean_orders
where is_late
group by late_bucket
order by min(days_late);


-- Q2: late delivery by customer state (states with 100+ orders)
select customer_state,
       count(*)                                                      as orders,
       count(*) filter (where is_late)                               as late_orders,
       round(count(*) filter (where is_late) * 100.0 / count(*), 2)  as pct_late,
       round(avg(days_late) filter (where is_late), 1)               as avg_days_late
from clean_orders
group by customer_state
having count(*) >= 100
order by pct_late desc;

-- Q2b: states excluded from Q2 (fewer than 100 orders)
-- Excluded states: ___ (fill in from the result)
select customer_state, count(*) as orders
from clean_orders
group by customer_state
having count(*) < 100
order by orders desc;


-- Q3: late delivery by product category (categories with 100+ orders)
-- An order with items in several categories is counted in each of them,
-- so category totals will not sum to the total order count.
-- Untranslated categories (13 products) fall back to their Portuguese name.
-- 'no_category' = products with no category in the source data (610 products).
with product_category as (
    select p.product_id,
           coalesce(t.product_category_name_english,
                    p.product_category_name) as category
    from products as p
    left join product_category_translation as t
        on p.product_category_name = t.product_category_name
),
order_category as (
    select i.order_id,
           pc.category
    from order_items as i
    left join product_category as pc
        on i.product_id = pc.product_id
)
select coalesce(oc.category, 'no_category')                              as category,
       count(distinct o.order_id)                                        as total_orders,
       count(distinct o.order_id) filter (where o.is_late)               as late_orders,
       round(count(distinct o.order_id) filter (where o.is_late) * 100.0
             / count(distinct o.order_id), 2)                            as pct_late
from clean_orders as o
left join order_category as oc on oc.order_id = o.order_id
group by coalesce(oc.category, 'no_category')
having count(distinct o.order_id) >= 100
order by pct_late desc, total_orders desc;


-- TODO Sensitivity check: rerun Q1 keeping the LOWEST review score per order
-- (instead of the latest) and confirm the late vs on-time gap still holds.

-- TODO Q4: repeat purchase rate for customers whose first order was late vs on-time.