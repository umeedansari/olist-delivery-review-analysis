# Business Questions

Definitions
- Late = order_delivered_customer_date > order_estimated_delivery_date
- Scope: delivered orders, purchases from 2017-01-01 to 2018-08-31 (view: clean_orders)
- Review-based results use only orders with a review (95,560 of 96,203)

Q1: Does late delivery lower review scores?
Metric: average review_score and % of 1-2 star reviews, late vs on-time.
Tables: clean_orders.
So what: if the gap is large, fix delivery before spending on marketing.

Q2: Which states have the worst late-delivery rate?
Metric: % late orders and average days late, by customer_state (minimum 100 orders per state).
Tables: clean_orders.
So what: target logistics fixes at the worst states.

Q3: Which product categories are most often late?
Metric: % late orders by English category name (minimum 100 orders).
Tables: clean_orders, order_items, products, product_category_translation.
So what: flag categories for seller or carrier review.

Q4: Do customers whose first order was late repeat-buy less?
Metric: repeat rate (2+ orders by customer_unique_id), late vs on-time first order.
Tables: clean_orders.
So what: shows whether lateness costs future revenue.
Limit: only 3.12% of customers repeat, so treat as indicative only.