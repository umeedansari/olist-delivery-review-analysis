# Findings

Scope: delivered orders, purchases 2017-01-01 to 2018-08-31 (96,203 orders). Late = delivered after the estimated date. Overall late rate: 7,822 of 96,203 orders (8.1%).

## Q1: Does late delivery lower review scores?

- **Fact:** On-time orders average 4.29 stars, with 9.20% rated 1-2 stars (87,902 reviewed orders). Late orders average 2.57, with 54.06% rated 1-2 stars (7,658 reviewed orders).
- **Fact:** The score falls as the delay grows.

| Delay | Orders | Avg score | % 1-2 star |
|---|---|---|---|
| On-time | 88,381 | 4.29 | 9.20 |
| 0-3 days late | 2,677 | 3.76 | 19.35 |
| 4-7 days late | 1,832 | 2.30 | 61.67 |
| 8+ days late | 3,313 | 1.73 | 78.42 |

- **Fact:** Late orders score 1.72 points lower, and their 1-2 star share is about 5.9 times higher (my arithmetic).
- **Fact:** The result is robust to the dedupe rule. Keeping the lowest score per order instead of the latest changes the averages by 0.01.
- **Hypothesis:** Delay itself drives the low scores. The drop with each delay bucket supports this, but seller, category, and product quality were not controlled for.
- **Limit:** Beyond 60 days late there are only 84 orders (80 reviewed), and beyond 100 days only 39 (37 reviewed). Their averages (2.84 and 3.0) are too noisy to interpret, so the delay effect is read from the 8+ day bucket as a whole (3,313 orders), not from the extreme tail.
- **Limit:** Five orders arrived more than 100 days early. They are too few to matter and were kept in the data.

## Q2: Which states have the worst late-delivery rate?

- **Fact:** The highest late rates are AL (23.99%, 396 orders), MA (19.64%, 713), and PI (16.00%, 475). The lowest are RO (2.88%, 243) and AM (4.14%, 145).
- **Fact:** Rate and severity differ. SE is late 15.36% of the time, by 16.9 days on average. AL is late more often (23.99%), but by 9.2 days on average.
- **Fact:** The biggest volume is RJ: 12,310 orders at 13.52% late, which is about 1,660 late orders. SP has 40,399 orders at 5.90%.
- **Limit:** AM's 20.9-day average rests on about 6 late orders (my arithmetic), so I don't draw conclusions from it.
- **Hypothesis:** Distance, carrier performance, or sellers explain the state gap. The data can't confirm it.

## Q3: Which product categories are most often late?

- **Fact:** Categories look similar compared with states. Late rates run from about 4% to 13%, against 2.88% to 23.99% for states.
- **Fact:** The highest rates are audio (13.01%, 346 orders), fashion_underwear_beach (12.82%, 117), and books_technical (10.94%, 256). The lowest is air_conditioning (4.13%, 242).
- **Limit:** The top categories have small samples, so a gap of a few points may be noise.
- **Fact:** Categories with the most late orders (bed_bath_table 811, health_beauty 773, sports_leisure 584) have near-average rates. They matter because of volume.
- **Limit:** Orders with items in several categories are counted in each. 610 products have no category.
- **Hypothesis:** Geography is a stronger lever than category. The data points that way but doesn't prove it.

## Q4: Do customers whose first order was late repeat-buy less?

| First-order cohort | On-time repeat rate | Late repeat rate | Customers (on-time / late) |
|---|---|---|---|
| Before 2018-03-01 | 4.04% | 3.19% | 51,003 / 4,262 |
| Before 2018-01-01 | 4.25% | 2.93% | 39,335 / 2,799 |

- **Fact:** Late-first-order customers repeated less in both cohorts. The relative gap is about 21% and 31% (my arithmetic).
- **Fact:** Repeat buying is rare either way (about 3 to 4% in these cohorts).
- **Not tested:** I have not run a significance test. Do it in Python before using the word "significant".
- **Limit:** A repeat means a second delivered order inside the analysis window.
- **Hypothesis:** A bad first delivery reduces return purchases. The sample of repeaters in the late group is small (82 to 136).
- **Fact:** A two-proportion z-test finds the gap statistically significant at both cutoffs (2018-03-01: z = -2.73, p = 0.0064; 2018-01-01: z = -3.38, p = 0.0007). The cohorts overlap, so this is one robustness check, not two independent results.
- **Limit:** Significance shows the gap is unlikely to be chance. It does not show cause, because state, seller, and category were not controlled for. The effect is small in absolute terms (about 1 percentage point).
- **Limit:** "First order" means first within the analysis window. A customer's earlier 2016 orders are not visible.

## What the data cannot show

- Causation. Every result here is an association.
- Revenue impact. I did not measure revenue.
- Reasons behind the state and category gaps (carriers, sellers, distance).
- Anything beyond this marketplace and period.

## Recommendation (for discussion, not proven)

1. Treat deliveries more than 3 days late as the priority. That is where review scores drop sharply, from 3.76 to 2.30.
2. Investigate late rates in AL, MA, PI, and in RJ because of its volume, starting with carriers and sellers.
3. Do not target categories first. The state gap is larger.