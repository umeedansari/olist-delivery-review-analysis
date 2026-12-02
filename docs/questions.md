# Business Questions

Definitions
- Late = order_delivered_customer_date > order_estimated_delivery_date
- Scope: delivered orders, purchases from 2017-01-01 to 2018-08-31 (view: clean_orders)
- Review-based results use only orders with a review (95,560 of 96,203)

Q1: Does late delivery lower review scores?
Metric: average review_score and % of 1-2 star reviews, late vs on-time, and by days-late bucket (0-3, 4-7, 8+).
Tables: clean_orders.
So what: if the gap is large, fix delivery before spending on marketing.
Check: rerun using the lowest review score per order (dedupe sensitivity).

Q2: Which states have the worst late-delivery rate?
Metric: % late orders, late order count, and average days late (late orders only), by customer_state. States with fewer than 100 orders are excluded.
Tables: clean_orders.
So what: target logistics fixes at the worst states.

Q3: Which product categories are most often late?
Metric: % late orders by product category (English name, Portuguese for 13 untranslated products, 'no_category' for 610 products with none). Minimum 100 orders per category.
Tables: clean_orders, order_items, products, product_category_translation.
So what: flag categories for seller or carrier review.
Limit: an order with items in several categories is counted in each.

Q4: Do customers whose first order was late repeat-buy less?
Metric: repeat rate (a second delivered order by the same customer_unique_id), late vs on-time first order.
Cohort: first orders before 2018-03-01, with 2018-01-01 as a robustness check, so every customer had months to return.
Tables: clean_orders.
So what: indicates whether lateness is linked to lower repeat buying.
Limit: repeat buying is rare (about 3 to 4% in the cohort), and this shows association, not cause.