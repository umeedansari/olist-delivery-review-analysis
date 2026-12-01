# Data Quality Log

| # | Issue | Rows | Decision |
|---|-------|------|----------|
| 1 | Orders with no items | 775 (603 unavailable, 164 canceled, 5 created, 2 invoiced, 1 shipped) | Excluded. 99% are unavailable or canceled, and with no items there is no category or price. |
| 2 | Non-delivered orders with a delivery date | 6 | Excluded. Status and date contradict each other. |
| 3 | Delivered orders with no delivery date | 8 | Excluded. Delay can't be calculated. |
| 4 | Orders with more than one review | 547 | Keep the latest by review_answer_timestamp. Sensitivity check planned: rerun using the lowest score. |
| 5 | Thin months | 2016 (329 orders), 2018-09 (16), 2018-10 (4) | Window: 2017-01-01 to 2018-08-31 by purchase date. |
| 6 | Repeat customers | 2,997 of 96,096 (3.12%) | Repeat-purchase question treated as indicative only. |
| 7 | Status spelled "canceled" | n/a | Documented. Filters use the exact spelling. |
| 8 | Delivered before purchased | 0 | None needed. |
| 9 | Delivered orders in view with no review | 643 (0.67%) | Kept. They drop out of review averages automatically. Review-based sample is 95,560. |
| 10 | Orders in view with no items | 0 | None needed. |
| 11 | Products with no category | 610 products | Shown as 'no_category'. Not recoverable from the data. |
| 12 | Products with untranslated category | 13 | Shown under their Portuguese category name. |
| 13 | Orders with items in several categories | n/a | Counted in each category, so category totals do not sum to 96,203. |
| 14 | States with fewer than 100 orders | AC (80), AP (67), RR (40) | Excluded from the state analysis (Q2). |

## Final view
clean_orders: 96,203 rows, one per order_id (verified).