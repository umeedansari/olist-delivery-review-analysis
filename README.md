# Olist delivery and reviews: does late delivery lower review scores?

SQL, Python and Power BI analysis of 96,203 delivered orders from the Olist Brazilian e-commerce dataset (Jan 2017 to Aug 2018).

![Dashboard](images/dashboard.png)

## Key findings

- **Late orders get much lower reviews.** On-time orders average 4.29 stars (9.20% rated 1-2 stars). Late orders average 2.57 (54.06% rated 1-2 stars). Overall, 7,822 of 96,203 orders (8.13%) arrived late.
- **The score falls as the delay grows.** Average score by days late: 3.76 (0-3 days), 2.30 (4-7 days), 1.73 (8+ days). The share of 1-2 star reviews rises from 19.35% to 61.67% to 78.42%.
- **Late rates vary far more by state than by product category.** By state they range from 2.88% (RO) to 23.99% (AL); AL, MA (19.64%) and PI (16.00%) are the worst. Categories with 100+ orders range from about 4% to 13%.
- **Customers whose first order was late repeat-buy less.** For first orders before 2018-03-01 the repeat rate is 3.19% vs 4.04% (p = 0.0064); before 2018-01-01 it is 2.93% vs 4.25% (p = 0.0007).

## Limits

- Every result is an association, not proof of cause. Seller, product and state effects were not controlled for.
- Revenue impact was not measured.
- Beyond 60 days late there are only 84 orders, so those averages are noise.
- Repeat buying is rare (about 3-4% in the cohorts), and "first order" means first inside the analysis window.
- The two repeat-purchase cutoffs overlap, so they are one robustness check, not two independent tests.

## Data

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle): 9 tables, currency in BRL. The raw files are not in this repo.

Scope: delivered orders purchased 2017-01-01 to 2018-08-31. Every exclusion and decision is in [docs/data_quality_log.md](docs/data_quality_log.md). The main ones:

- 775 orders with no items, plus 14 orders with contradictory or missing delivery dates, were excluded.
- 547 orders have more than one review. I keep the latest, and a check using the lowest score changed the averages by 0.01.
- 643 delivered orders have no review. They are kept and drop out of review averages (95,560 reviewed orders).
- Late = delivered after the estimated delivery date.

## Method

- **SQL (PostgreSQL):** data quality checks, a cleaned view (`clean_orders`, one row per order), CTEs, window functions, and anti-joins. Questions are in [docs/questions.md](docs/questions.md).
- **Python:** pandas for validation, matplotlib and seaborn for charts, and a two-proportion z-test (statsmodels) for the repeat-purchase gap.
- **Power BI:** one-page dashboard built on `clean_orders`.

Results and what they do and do not show are in [docs/findings.md](docs/findings.md).

## Repo layout

```
sql/        01_schema, 02_load, 03_checks, 04_clean_views, 05_analysis
notebooks/  01_eda.ipynb          (TODO: add the notebook name if charts live elsewhere)
docs/       questions, data_quality_log, findings
images/     charts and dashboard screenshot
```

## How to run

1. Download the Olist CSVs from Kaggle into `data/raw/`.
2. Copy `.env.example` to `.env` and set your database credentials.
3. Start PostgreSQL (`docker compose up -d`), then run the SQL files in `sql/` in numeric order.
4. `uv sync`, then open the notebook and select the `.venv` interpreter.