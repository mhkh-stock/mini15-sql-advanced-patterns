# Mini #15 — SQL Advanced Patterns Pack — Full Documentation

I am Muhammad Hashir. I built this project as the fourth pack in my SQL series. It teaches ten
advanced SQL patterns. Each pattern gets one file. Each file answers one business question.

All data in this project is SAMPLE / DEMO data. The shop is fictional. The customers, products, and
orders are fictional too. I do not claim any of it as real client data or real business data.

## 1. Overview

My SQL series builds up in steps. Mini #1 covered window functions. Mini #3 covered CTEs and joins.
Mini #10 covered subqueries and EXISTS. This pack, Mini #15, covers the advanced patterns a working
analyst reaches for every week:

- A recursive CTE that builds a calendar spine.
- Gaps and islands, for runs of consecutive months.
- Window frames with `ROWS BETWEEN`.
- `LAG`, for comparing a row with the row before it.
- `NTILE` and `PERCENT_RANK`, for quartiles and positions.
- Conditional aggregation, to pivot rows into columns.
- Set operators: `UNION`, `EXCEPT`, and `INTERSECT`.
- A self-join, to find products bought together.
- A hand-built rollup with `UNION ALL`.
- Cumulative share, for Pareto-style analysis.

The dataset is the same fictional shop as Mini #1, Mini #3, and Mini #10. I invented no new rows for
this pack. That choice is deliberate. The same shop means all four packs reconcile with each other
on the same numbers.

The headline numbers are:

| Measure | Value |
|---|---|
| Customers | 12 (10 ordered, 2 never ordered) |
| Products | 9 (8 sold, 1 never sold) |
| Orders | 32 |
| Order lines | 52 |
| Period | January to June 2026 |
| Total revenue | PKR 346,800 |
| Average order value | PKR 10,837.50 |
| Queries | 10, one pattern per file |
| Verification checks | 66, all passing |

The engine is SQLite. The pack needs SQLite 3.25 or newer, because window functions and recursive
CTEs are required. I verified it on SQLite 3.45.1 with Python 3.12.3. Only the Python standard
library is used. There is nothing to install.

## 2. Business problem

Basic SQL answers basic questions. Real analysis asks harder ones. A shop owner or a manager asks
questions like these:

- What did we earn each month, including months with no sales?
- Which customers order month after month, without a break?
- Is revenue really growing, or was one month just lucky?
- How long does a customer wait between two orders?
- Who are our top spenders, and how concentrated is revenue?
- How does each category perform, month by month, side by side?
- Who started buying this quarter? Which products sold in both quarters?
- Which products are bought together in the same order?
- What are the category subtotals, and the grand total under them?
- How many customers does it take to reach 80% of revenue?

Each question looks simple. Each one hides a trap. A plain `GROUP BY month` can never show a month
with no orders, because that month has no rows. A streak is not a count; it is a run, and runs need
a different trick. A first order has no previous order, so its gap is unknown, not zero. SQLite has
no `PIVOT`, no `ROLLUP`, and no `GROUPING SETS`, so those shapes must be built by hand.

So the problem I set myself was this. Take one small shop that I already know well. Answer ten
harder questions about it. Use one named advanced pattern per answer. Prove every number with a
check script, so the answers are not just printed, they are asserted.

## 3. What it delivers

The project delivers ten SQL files, ten saved outputs, one answers summary, and one runner script
that rebuilds the database, runs every query, and asserts 66 checks.

Each query, its question, and its verified headline answer:

| File | Pattern | Verified answer |
|---|---|---|
| `01_month_spine_recursive_cte.sql` | Recursive CTE | 8 spine months, Jan to Aug 2026. Jul and Aug show PKR 0. Six selling months sum to PKR 346,800. |
| `02_ordering_streaks_gaps_and_islands.sql` | Gaps and islands | 23 streaks. The longest is 2 months. Seven customers reached it. Nobody ordered 3 months running. |
| `03_running_total_moving_average.sql` | Window frames | 6 months. Running total ends at PKR 346,800. The 3-month moving average peaks in June at PKR 76,400. |
| `04_days_between_orders_lag.sql` | `LAG` | 32 orders, 22 gaps. Average gap 53.64 days. Longest wait 102 days, Zainab Ali. |
| `05_spend_quartiles_ntile.sql` | `NTILE`, `PERCENT_RANK` | 12 customers in quartiles of 3. Top quartile spent PKR 147,400. |
| `06_category_pivot_by_month.sql` | Conditional aggregation | 6 months by 4 categories, plus an other-categories column. Row and column totals reconcile. |
| `07_quarter_sets_union_except_intersect.sql` | Set operators | 15 rows. Only Ali Nawaz first bought in Q2. Seven of 8 sold products sold in both quarters. |
| `08_products_bought_together_self_join.sql` | Self-join | 14 product pairs. Top pair: Mechanical Keyboard and Ceramic Mug Set, together in 4 orders. |
| `09_category_subtotals_union_all.sql` | `UNION ALL` rollup | 4 categories plus grand total. Kitchen leads at PKR 106,000. |
| `10_cumulative_share_pareto.sql` | Cumulative share | 10 buyers. It takes 7 of them to reach 80% of revenue, at 80.65%. |

Every SQL file opens with a comment block. The comment states the business question. It explains the
pattern in plain words. It also states the finding, so a reader knows what to look for in the
output.

The saved outputs in `outputs/` are plain text, one file per query, with headers.
`outputs/SUMMARY.md` collects the ten headline answers in one table, with a reconciliation section.
The runner regenerates all of them on every run.

## 4. Data

The data is SAMPLE / DEMO data. It is the same shop as my earlier SQL packs. The seed file says so
in its header, and so does the data dictionary in `data/README.md`.

There are four tables. The schema is in `data/schema.sql`. The rows are in `data/seed.sql`. The
built database, `data/demo.db`, is not uploaded to GitHub. It is rebuilt by the runner, and
`.gitignore` keeps it out of the repo.

### customers — 12 rows

One row per customer. Columns: `customer_id` (primary key, 1 to 12), `name`, `city`, and
`signup_date` as an ISO date.

The 12 customers live in 7 cities. Karachi and Lahore have 3 customers each. Islamabad has 2.
Faisalabad, Multan, Peshawar, and Quetta have 1 each.

Two customers never ordered. Hira Shah of Peshawar signed up on 2026-05-02. Danish Iqbal of Quetta
signed up on 2026-05-19. They are in the data on purpose. Several queries must handle customers with
no orders, and handle them honestly.

### products — 9 rows

One row per product. Columns: `product_id` (primary key, 1 to 9), `name`, `category`, and
`unit_price` in PKR. The price must be above zero. The schema enforces that with a check.

There are 4 categories. Electronics has 4 products. Furniture and Kitchen have 2 each. Stationery
has 1, the Notebook Set.

One product never sold. It is the Bluetooth Speaker, product 9, list price PKR 6,500. Like the
never-ordered customers, it is there to test the queries. A category total or a product list must
not quietly lose it, and must not invent sales for it.

The products and list prices are: Wireless Mouse PKR 2,500, Mechanical Keyboard PKR 8,500, Laptop
Stand PKR 4,500, Office Chair PKR 18,000, Desk Lamp PKR 4,200, Notebook Set PKR 1,200, Ceramic Mug
Set PKR 3,200, Dinner Set 24pc PKR 14,500, and Bluetooth Speaker PKR 6,500.

### orders — 32 rows

One row per order. Columns: `order_id` (primary key, 1 to 32), `customer_id` pointing at customers,
and `order_date` as an ISO date.

Orders run from 2026-01-08 to 2026-06-28. Ten of the twelve customers ordered. Ayesha Khan, Bilal
Ahmed, and Fatima Noor ordered 4 times each. Six customers ordered 3 times each. Ali Nawaz ordered
twice.

Orders per month: January 5, February 6, March 4, April 5, May 5, and June 7. That adds up to 32.

### order_items — 52 rows

One row per order line. Columns: `order_item_id` (primary key), `order_id` pointing at orders,
`product_id` pointing at products, `quantity`, and `unit_price_at_sale` in PKR. Quantity and sale
price must both be above zero.

The 52 lines carry 81 units in total. Quantity per line runs from 1 to 5. Fourteen orders have a
single line. Sixteen orders have two lines. Two orders have three lines.

Revenue is always `quantity * unit_price_at_sale`. The sale price is the price actually charged. In
this seed, the sale price equals the list price on every one of the 52 lines. I verified that
directly. The column still matters, because the queries read the sale price, not the list price. If
a discount ever appears in the data, the totals follow the money charged.

### Totals the whole pack reconciles to

- Total revenue: PKR 346,800.
- Average order value: PKR 10,837.50, which is 346,800 / 32.
- Monthly revenue: Jan PKR 37,100, Feb PKR 50,000, Mar PKR 30,500, Apr PKR 62,100, May PKR 72,900,
  Jun PKR 94,200.
- Category revenue: Kitchen PKR 106,000, Furniture PKR 105,600, Electronics PKR 104,000, Stationery
  PKR 31,200.
- Customer spend, highest to lowest: Ayesha Khan PKR 56,700, Bilal Ahmed PKR 46,600, Fatima Noor PKR
  44,100, Maryam Iqbal PKR 37,400, Usman Tariq PKR 34,800, Omar Sheikh PKR 34,100, Hassan Raza PKR
  26,000, Zainab Ali PKR 25,400, Sana Malik PKR 23,600, Ali Nawaz PKR 18,100.
- Median customer spend across the 10 buyers: PKR 34,450.

These totals match Mini #1, Mini #3, and Mini #10. That is the point of reusing the shop.

## 5. Architecture / pipeline

The pipeline is small and fully scripted. One command runs everything:

```text
data/schema.sql + data/seed.sql
        |
        v
run_queries.py  ->  builds data/demo.db
        |
        v
sql/01..10  ->  outputs/*.txt  (one text file per query)
        |
        v
66 checks  ->  outputs/SUMMARY.md
```

Step by step, `run_queries.py` does this:

1. It deletes `data/demo.db` if it exists. Every run starts from a clean database. No stale rows can
   survive.
2. It creates the database from `data/schema.sql`, then loads `data/seed.sql`.
3. It checks the base counts: 12 customers, 9 products, 32 orders, 52 lines.
4. It runs every file in `sql/`, in filename order. For each query it writes the result to
   `outputs/` as a text file, header row first, values separated by ` | `.
5. It asserts the checks for each query. Every check prints PASS or FAIL, with the actual value
   beside it.
6. It runs three variant checks on an in-memory copy of the database. The copy gets a new product, a
   new category, an August 2026 order, and a duplicate order line. The queries must still behave.
   The real database is not touched.
7. It checks that `.gitignore` really ignores the built database, and that the data file headers
   name Mini #15.
8. It writes `outputs/SUMMARY.md` from the run's own results.
9. It exits with code 1 if any check failed, and 0 if all passed.

There is no server, no scheduler, and no external service. The whole pack runs offline, in well
under a second.

## 6. Database design

The design is a simple operational schema. It is not a star schema. That topic has its own pack,
Mini #16. Here the shape is the classic shop shape:

```text
customers 1 ---< orders 1 ---< order_items >--- 1 products
```

- `customers.customer_id` is the primary key.
- `products.product_id` is the primary key.
- `orders.order_id` is the primary key. `orders.customer_id` references `customers`.
- `order_items.order_item_id` is the primary key. `order_items.order_id` references `orders`.
  `order_items.product_id` references `products`.

Foreign keys are declared in the schema. The schema also turns on `PRAGMA foreign_keys = ON` for the
session that loads it. Two check constraints guard the money columns: `products.unit_price > 0`,
`order_items.quantity > 0`, and `order_items.unit_price_at_sale > 0`.

Dates are stored as ISO text, `YYYY-MM-DD`. SQLite has no date type, and ISO text sorts correctly as
plain text. The queries use `strftime` to take months out of dates, and `julianday` to count days
between dates.

There are no extra indexes. With 32 orders and 52 lines, every query is instant without them. The
primary keys still give each table its row identity.

One design choice matters for the analysis. Revenue lives on the order line, not on the order and
not on the product. So every revenue figure is a sum over order lines, grouped by whatever the
question needs: month, category, customer, or product pair.

## 7. Transformation & analysis logic

This section explains each query. The order matches the file numbers. For each one I state the
pattern, how it works, and what it found.

### Query 01 — Month spine with a recursive CTE

A `GROUP BY month` only returns months that have orders. A month with no sales disappears. That is
wrong for a monthly report. The reader cannot tell "zero sales" from "missing data".

The fix is a spine: one row per calendar month, built first, then real revenue joined onto it. The
spine is built by a recursive CTE. The anchor row is the first month in the data, 2026-01. Each
recursive step adds one month. It stops at the last month, which I set two months past the latest
order on purpose. So the spine runs January to August 2026.

Monthly revenue is computed separately, then left-joined onto the spine. `COALESCE` turns missing
months into honest zeros. July and August 2026 show 0 orders and PKR 0. The six selling months sum
to PKR 346,800.

The bounds come from the data, using `MIN` and `MAX` on `order_date`. On a longer dataset the spine
follows the data. Only the two extra months at the end are fixed by choice.

### Query 02 — Ordering streaks, gaps and islands

The question: what is each customer's longest run of consecutive months with an order?

First I reduce orders to distinct customer-months. This step matters. Hassan Raza ordered twice in
March 2026. For a streak, March is still one month. So the pack has 31 distinct customer-months, not
32.

Then each month becomes a plain integer: `year * 12 + month`. Inside each customer, `ROW_NUMBER()`
counts 1, 2, 3 across their months. For consecutive months, both counters rise by 1 together. So
`month_no - row_number` stays constant across the whole run. That constant is the island key. A gap
month breaks the run, and the constant changes. Grouping by the constant gives one row per streak.

The result is 23 streaks. Eight of them are 2 months long. Fifteen are single months. The 2-month
streaks belong to 7 different customers, because Fatima Noor has two separate 2-month streaks:
January to February, and May to June. Nobody ordered in 3 months running. Usman Tariq and Sana Malik
ordered in February, April, and June. That is every second month, never two in a row. Hassan Raza
also never managed two months in a row.

### Query 03 — Running total and moving average, window frames

A window function looks at a frame: a slice of rows around the current row. The frame is mine to
choose, and this query chooses two different frames over the same monthly revenue.

`ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` makes the running total. It grows month by month:
PKR 37,100, then 87,100, then 117,600, then 179,700, then 252,600, and finally 346,800.

`ROWS BETWEEN 2 PRECEDING AND CURRENT ROW` makes a 3-month moving average. January averages just
itself, PKR 37,100. February averages two months, PKR 43,550. From March on, each value averages
three months: 39,200, then 47,533.33, then 55,166.67, then 76,400 in June.

March is a dip month, PKR 30,500. The moving average smooths it. June is both the peak month, PKR
94,200, and the peak 3-month average, PKR 76,400. So the growth is real. It is not one lucky month.

This query also builds its own month spine, from the first to the last order month. A zero-sales
month inside the range would stay in the series with PKR 0, instead of vanishing and silently
changing the moving average. The variant check proves this: with a fake August order added, July
still appears with 0 revenue.

I use `ROWS` frames, not the default `RANGE` frame. Months are unique here, so both would agree. But
`ROWS` is explicit. It behaves the same even when values tie. I would rather say so in code than
hope.

### Query 04 — Days between orders with LAG

`LAG` reaches back one row inside a partition. Here the partition is the customer, ordered by order
date. So each order can see the customer's previous order, with no self-join.

First, each order is totalled from its lines. Then the query shows the order date, the order total,
the previous order date, the days since the previous order, the previous total, and the change in
spend. Days are counted with `julianday` difference, cast to an integer.

The first order of each customer has no previous order. Its gap columns are NULL. That is correct.
"No previous order" is a fact. It is not a 0-day gap. Ten rows are first orders, so 32 orders give
22 gaps.

The average gap is 53.64 days. The shortest gap is 22 days. It happens twice: Fatima Noor, 14 May to
5 June, and Omar Sheikh, 30 January to 21 February. The longest wait is Zainab Ali's 102 days, from
12 February to 25 May.

The same `LAG` pattern gives month-over-month revenue change. The runner checks that separately.
June revenue, PKR 94,200, is up PKR 21,300 on May, which is +29.22%. That agrees with the self-join
version in Mini #10 query 10. Two different methods, same answer.

### Query 05 — Spend quartiles with NTILE and PERCENT_RANK

This query ranks all 12 customers by total spend. It uses a left join, so the 2 customers who never
ordered appear with PKR 0 and 0 orders. They are part of the customer base. A quartile of the base
must include them.

`NTILE(4)` splits the ranked list into 4 buckets. With 12 customers, each quartile has exactly 3
people. Quartile 1 is the top spenders: Ayesha Khan PKR 56,700, Bilal Ahmed PKR 46,600, Fatima Noor
PKR 44,100. Together they spent PKR 147,400, which is 42.50% of all revenue.

Quartile 2 is Maryam Iqbal, Usman Tariq, and Omar Sheikh. Together they spent PKR 106,300. Quartile
3 is Hassan Raza, Zainab Ali, and Sana Malik, PKR 75,000 together. Quartile 4 is Ali Nawaz at PKR
18,100, plus the two never-ordered customers at PKR 0.

`PERCENT_RANK` gives each customer a position from 0 to 1. Ayesha Khan is 0.00, the top. The two
zero-spenders tie at 0.91, not 1.00. That is how `PERCENT_RANK` treats ties: tied rows share the
rank of the first of them. The runner asserts both ends of that scale.

The runner also cross-checks the median spend of the 10 buyers: PKR 34,450. It falls between
quartiles 2 and 3, and it agrees with Mini #10 query 09.

One honest detail: the quartile boundary is a count boundary, not a money boundary. NTILE splits
people into equal groups. It does not promise that quartile 1 spent four times quartile 4, or any
such ratio.

### Query 06 — Category pivot with conditional aggregation

SQLite has no `PIVOT` keyword. So each column is built by hand. The pattern is `SUM(CASE WHEN
category = 'X' THEN revenue END)`. The `CASE` filters inside the aggregation. The `SUM` adds only
the matching rows. `COALESCE` turns a missing combination into an honest 0.

The result is one row per month, January to June, with a column per category: Electronics,
Furniture, Stationery, Kitchen. There is also an `other_categories_pkr` column. It catches any
category that is not one of the four named ones. On the real seed it is 0 in every month. The
variant check adds a new category and proves its revenue lands in that column, and that the row
total still reconciles. A new category can never silently vanish from the pivot.

The honest zeros are visible. January sold no Furniture. February sold no Stationery. Row totals are
the monthly revenue. Column totals are the category totals: Electronics PKR 104,000, Furniture PKR
105,600, Stationery PKR 31,200, Kitchen PKR 106,000.

This query also runs on a month spine, like query 03. A month with no sales at all would still
appear, as a row of zeros.

### Query 07 — Quarter sets with UNION, EXCEPT, INTERSECT

Set operators compare whole result sets. `EXCEPT` returns rows in the first set but not the second.
`INTERSECT` returns rows in both. `UNION` returns rows in either, with duplicates removed.

The data covers January to June 2026 only. So the quarters are Q1, January to March, and Q2, April
to June. There is no second half to compare against. The query says so in its comment instead of
pretending otherwise.

The output has 15 rows in three labelled groups:

- `bought_in_Q2_not_Q1`, 1 row. Only Ali Nawaz first bought in Q2. Every other buyer also bought in
  Q1.
- `sold_in_both_quarters`, 7 rows. Seven of the 8 sold products sold in both quarters. The exception
  is the Office Chair. It is a Q2-only product.
- `sold_in_Jan_or_Jun`, 7 rows. Seven products sold in January or June or both. The Mechanical
  Keyboard is not among them. It sold in neither January nor June.

The three groups are stacked with `UNION ALL`, each with a label column, so one output file holds
all three answers.

One more check sits behind this query. An `INTERSECT` across all six months is empty. No product
sold in every single month. The best products, Wireless Mouse and Notebook Set, each sold in 5 of
the 6 months. The empty result is asserted in the runner. It is not hidden.

A small design note: the set operations run on names. In this seed, customer names and product names
are unique, so the answers are correct. On real data with two customers sharing a name, I would run
the sets on IDs and join names back after.

### Query 08 — Products bought together, self-join

A self-join joins a table to itself. Here, order lines are joined to order lines on the same order.
The condition `product_id > product_id` keeps each pair once. A product is never paired with itself.
The same pair never appears twice in reverse.

Before the join, lines are grouped by order and product. That step matters if one order ever holds
the same product on two lines. The pair revenue is then the two products' line revenue added
together, across the orders where they appear side by side. The variant check adds a duplicate line
and proves the grouping holds.

The result is 14 pairs. Pair appearances sum to 22. That matches the order shapes: 16 two-line
orders give 16 pairs, and 2 three-line orders give 3 pairs each, 6 more. Sixteen plus six is 22.

The top pair is Mechanical Keyboard and Ceramic Mug Set. They appear together in 4 orders, with pair
revenue of PKR 53,200. Next is Desk Lamp and Ceramic Mug Set, together in 3 orders, PKR 26,400.
Three pairs appear twice: Office Chair with Notebook Set, Wireless Mouse with Ceramic Mug Set, and
Wireless Mouse with Laptop Stand. The other 9 pairs appear together only once.

The Ceramic Mug Set is the shop's companion product. It sits in the top two pairs. A bundle or a
checkout suggestion would start there. With only 32 orders, I treat that as a hint, not a proof.
Section 12 says more about that.

### Query 09 — Category subtotals with UNION ALL

SQLite has no `ROLLUP` and no `GROUPING SETS`. So subtotals are built by hand. One grouped query
gives the category rows. `UNION ALL` stacks one ungrouped query under it for the grand total.

The category query starts from products and left-joins order lines. So a category whose products
never sold would still appear, with PKR 0. The variant check proves this with a new unsold category.
The grand total is the sum of the category rows, so the two levels always agree.

Each row also carries its share of the grand total. The result: Kitchen PKR 106,000 at 30.57%,
Furniture PKR 105,600 at 30.45%, Electronics PKR 104,000 at 29.99%, Stationery PKR 31,200 at 9.00%,
and the grand total PKR 346,800 at 100.0%.

A `sort_key` column puts the grand total last. It is 0 for category rows and 1 for the total row. It
exists only for ordering. It is not part of the answer, and the file comment says so.

The same `UNION ALL` shape gives subtotals at any level: month, city, or customer. No special syntax
is needed.

### Query 10 — Cumulative share, Pareto

Customers are ordered by spend, highest first. A window `SUM` runs over that order, giving
cumulative spend. Cumulative spend divided by the grand total is the cumulative share.

The "top 80%" group needs one careful rule. A customer belongs to the group while the cumulative
share before them is still under 80%. The query uses `LAG` on the cumulative spend to test that. The
first customer has no "before", so they are always in. This gives the smallest group that reaches
80%.

Only the 10 buyers are in this query. The 2 customers who never ordered add nothing to revenue, so
they do not belong in a revenue-share ranking. Query 05 includes them, because that query ranks the
whole customer base. The difference is deliberate, and each file says which population it uses.

The result: Ayesha Khan alone is 16.35% of revenue. The top 3 reach 42.50%. The top 6 reach 73.15%.
Hassan Raza, the 7th buyer, crosses the line at 80.65%. So it takes 7 of 10 buyers to reach 80% of
revenue.

This shop is not a sharp 80-20. Revenue is spread unusually evenly across its buyers. Losing one top
customer would hurt, but no single customer carries the shop.

Ties in spend would be ordered by customer ID, so the output is stable from run to run. There are no
tied spends among the 10 buyers in this seed.

## 8. Outputs

All outputs are in `outputs/`. They are regenerated on every run of `run_queries.py`. I do not edit
them by hand.

| Output file | Rows | Contents |
|---|---|---|
| `01_month_spine_recursive_cte.txt` | 8 | Month, orders, revenue, Jan to Aug 2026 |
| `02_ordering_streaks_gaps_and_islands.txt` | 23 | One row per ordering streak |
| `03_running_total_moving_average.txt` | 6 | Monthly revenue, running total, 3-month average |
| `04_days_between_orders_lag.txt` | 32 | One row per order, with gap to previous order |
| `05_spend_quartiles_ntile.txt` | 12 | Every customer, spend, quartile, percent rank |
| `06_category_pivot_by_month.txt` | 6 | Month by category revenue pivot |
| `07_quarter_sets_union_except_intersect.txt` | 15 | Three labelled set-operation groups |
| `08_products_bought_together_self_join.txt` | 14 | Product pairs, orders together, pair revenue |
| `09_category_subtotals_union_all.txt` | 5 | Four categories plus grand total |
| `10_cumulative_share_pareto.txt` | 10 | Buyers by spend, cumulative share, top-80% flag |
| `SUMMARY.md` | — | Ten headline answers plus reconciliation |

The text files are pipe-separated with a header row. NULL values print as `None`, because the runner
writes Python values directly. That shows in query 04, where first orders have `None` gap columns.
The meaning is NULL: no previous order. I note it here so nobody reads `None` as a name or a zero.

`SUMMARY.md` is generated from the run's own results. Its headline numbers come from the query rows,
not from typing. If the data changed, the summary would change with it, and the checks would fail
loudly where the expected values no longer hold.

## 9. Data-quality checks

Verification lives inside `run_queries.py`. There is no separate test file. Running the pack and
checking the pack are the same command. The suite has 66 checks. All 66 pass.

The checks fall into groups:

- Base data: 12 customers, 9 products, 32 orders, 52 lines.
- Every query returns at least 1 row. Row counts per query are asserted in the per-query checks.
- Query 01: 8 spine months, revenue sums to 346,800, July and August are exact zero rows, January
  and June match, orders across the spine sum to 32.
- Query 02: 23 streaks, streak months sum to 31 distinct customer-months, Hassan Raza's double March
  is verified in the data, longest streak is 2, 7 customers reached it, and Ayesha Khan's 2-month
  streak is January to February.
- Query 03: running totals and moving averages match hand calculations, month by month. Final
  running total is 346,800.
- Query 04: 32 rows, 22 gaps, 10 NULL first orders, minimum gap 22, maximum 102, average 53.64. The
  longest gap is Zainab Ali. The month-over-month `LAG` check agrees with Mini #10: June +29.22%.
- Query 05: 12 customers, quartile sizes 3/3/3/3, top quartile names in order, top- quartile spend
  147,400, percent ranks 0.0 at the top and 0.91 for the tied zero- spenders, median cross-check
  34,450.
- Query 06: row totals equal monthly revenue, column totals equal category totals, grand total
  346,800, and the two honest zeros are exact.
- Query 07: 15 rows split 1/7/7 across the three groups, the EXCEPT row is Ali Nawaz, the INTERSECT
  group has 7 products without the Office Chair, the UNION group has 7 products with the Office
  Chair and without the Mechanical Keyboard, the all-6-months INTERSECT is empty, and the best
  products sold in 5 of 6 months.
- Query 08: 14 pairs, top pair exact, pair appearances sum to 22, every pair revenue is above zero,
  and the pair-size distribution is 4, 3, 2, 2, 2, then nine 1s.
- Query 09: 5 rows, grand total row exact, category revenues and shares exact, category rows sum to
  the grand total.
- Query 10: 10 buyers, top-80% group has 7 customers spending PKR 279,700, the 7th customer is
  Hassan Raza crossing at 80.65%, final cumulative is 346,800 at 100.0%, and shares strictly
  increase.
- Reconciliation: query 01 total equals the order_items total equals 346,800. Query 06 grand total
  equals query 09 grand total equals query 10 final cumulative. Query 05 top-3 spend equals query 10
  cumulative spend at row 3.
- Variant checks: on an in-memory copy with a new product, a new category, an August order, and a
  duplicate line, query 03 keeps a zero-sales July, query 06 puts the new category in
  `other_categories_pkr` and still reconciles, and query 09 includes the new category.
- Housekeeping checks: `.gitignore` ignores the built database and has no negation lines. The data
  file headers name Mini #15, not Mini #10. A floor check asserts at least 65 checks ran, so checks
  can never silently go missing.

There is no file-inventory or file-count check in this suite. Adding this DOCUMENTATION.md does not
break any check. I ran the full suite with this file present, and all 66 checks still pass.

What the checks do not do: they do not test the SQL on any engine except SQLite. They do not test
performance. They do not prove the business reading of the numbers. They prove the numbers
themselves, from the seed data up.

## 10. How to run / reproduce

You need Python 3 with its standard `sqlite3` module, which means SQLite 3.25 or newer. Nothing
else. No packages to install.

1. Clone the repo and enter it: `git clone https://github.com/mhkh-stock/mini15-sql- advanced-
   patterns` then `cd mini15-sql-advanced-patterns`.
2. Run `python3 run_queries.py`. It builds `data/demo.db`, runs all 10 queries, writes
   `outputs/*.txt` and `outputs/SUMMARY.md`, and prints every check.
3. Confirm the last line says `all checks passed` and the exit code is 0.
4. Optional: run one query by hand, for example `sqlite3 -header -column data/demo.db <
   sql/08_products_bought_together_self_join.sql`. This needs the `sqlite3` command-line tool. The
   pack itself does not.

The built `data/demo.db` is not in the repo. Step 2 creates it. Deleting it and re- running gives
the same outputs, byte for byte. I verified that from a clean copy of the project.

## 11. Results

These are the findings, stated plainly. All of them come from the verified outputs. The data is
SAMPLE data, so the findings describe the fictional shop. The methods are the real product.

### Revenue grows, and the growth is broad

Monthly revenue goes PKR 37,100, 50,000, 30,500, 62,100, 72,900, and 94,200. March dips. After
March, every month is higher than the month before. June is the best month, and the 3-month moving
average peaks in June too, at PKR 76,400. So June is not a fluke. The trend under it is rising.

June alone is PKR 94,200 of the PKR 346,800 total. That is about 27% of six months of revenue in one
month. June also has the most orders, 7.

### Nobody is a monthly regular

The longest ordering streak is 2 months. Seven of the 10 buyers managed that. Nobody ordered in 3
months running. The average wait between orders is 53.64 days, close to two months. The longest wait
is 102 days.

For a real shop, this is the retention story. Customers come back, but slowly. A reminder or an
offer around day 40 to 50 after an order would land before the typical next order, not after it.
That is a suggestion from the pattern, not a tested result.

### Revenue is spread evenly, not concentrated

The top quartile, 3 customers, spent PKR 147,400. That is 42.50% of revenue. It takes 7 of 10 buyers
to reach 80%. There is no sharp 80-20 in this shop.

The median buyer spent PKR 34,450. The top buyer, Ayesha Khan, spent PKR 56,700. The smallest buyer,
Ali Nawaz, spent PKR 18,100. The spread from top to bottom is about three to one. No single customer
can break this shop by leaving.

### Three categories are level, one lags

Kitchen earned PKR 106,000. Furniture earned PKR 105,600. Electronics earned PKR 104,000. The top
three are within PKR 2,000 of each other. Stationery earned PKR 31,200, about 9% of revenue.

The pivot shows how the categories move. Furniture earned nothing in January, then PKR 36,000 in
April and PKR 30,600 in June. Kitchen earned PKR 43,500 in June alone, its best month. Electronics
peaked in May at PKR 36,500. Stationery never passed PKR 4,800 in a month.

### The quarter line was quiet

Only Ali Nawaz first bought in Q2. The other 9 buyers all bought in Q1 as well. Seven of the 8 sold
products sold in both quarters. Only the Office Chair is Q2-only. It never sold in Q1 at all, then
sold in April, May, and June.

No product sold in every month. Wireless Mouse and Notebook Set came closest, at 5 of 6 months. Even
the steadiest products have a missing month. That is normal at this size, and the set operators make
it visible in one query.

### The mug set travels with other products

Mechanical Keyboard and Ceramic Mug Set were bought together in 4 orders. Desk Lamp and Ceramic Mug
Set, in 3 orders. The Ceramic Mug Set appears in the top two pairs, and in 4 of the 14 pairs
overall. If this were a real shop, the mug set is where I would test a bundle first.

I keep that claim small. Four orders is a hint. It is not statistical proof of a buying habit.

### Two customers and one product never moved

Hira Shah and Danish Iqbal signed up in May and never ordered. The Bluetooth Speaker never sold. The
queries keep all three visible instead of dropping them. A report that hides zero rows hides exactly
the rows a manager should ask about.

## 12. Limitations & honest notes

- SAMPLE / DEMO data only. Fictional shop, January to June 2026, 32 orders. Findings describe the
  fictional shop. At this size, one order can move a percentage. I do not present any finding as a
  market fact.
- SQLite only. The SQL uses SQLite functions: `strftime` and `julianday`. Other engines spell those
  differently. The patterns transfer. The exact text does not.
- SQLite has no `PIVOT`, no `ROLLUP`, and no `GROUPING SETS`. Queries 06 and 09 build those shapes
  by hand, and say so in their comments. On PostgreSQL or SQL Server, shorter syntax exists for the
  same answers.
- Query 01's spine runs two months past the latest order, to August 2026, on purpose. The zero rows
  are a teaching choice, so the spine's value is visible. On real data I would end the spine at the
  reporting month, not past it.
- Query 01 does not guard against an empty orders table. Its bounds would be NULL and the spine
  would start from a NULL month. Queries 03 and 06 do guard with `IS NOT NULL`. On this seed the
  case never occurs. I note it as a small inconsistency to fix in a review pass.
- Query 02 counts distinct customer-months. Ordering twice in one month still counts as one streak
  month. That is the right definition for a monthly streak, but it is a choice, and the file states
  it.
- Query 04's first order per customer has NULL gap columns, not zero. The saved output prints those
  NULLs as `None`. A reader who loads the text file into a spreadsheet should treat `None` as empty.
- Query 05's quartiles include the 2 never-ordered customers. Query 10's Pareto ranking excludes
  them. Both choices are stated in their files. A reader comparing the two must know the populations
  differ: 12 customers in query 05, 10 buyers in query 10.
- Query 05's file comment says the top quartile is "3 of 10 buyers". The quartile itself is cut over
  all 12 customers. The spend and the 42.50% share are correct either way. The wording could be
  tighter.
- Query 07 compares Q1 with Q2 because the data ends in June. There is no Q3 or Q4. The set
  operations run on names, which are unique in this seed. On real data I would run them on IDs.
- Query 08's pair revenue counts both products' full line revenue in shared orders. It is not extra
  revenue caused by the pairing. With 32 orders, pair counts of 4, 3, and 2 are hints, not proof. No
  support, confidence, or lift is computed. A real basket analysis would add those.
- Query 09 exposes the `sort_key` helper column in its output. It is labelled as an ordering aid in
  the comment. A production report would hide it.
- Sale price equals list price on all 52 lines in this seed. The schema allows a different charged
  price, and the queries use the charged price. But no discount case is exercised by the data.
- There are no returns, refunds, cancellations, costs, or taxes in this dataset. Revenue here is
  gross order value. Nothing in this pack speaks about profit.
- The checks assert expected values for this seed. They are regression checks. If the seed changes
  on purpose, the expected values must change with it, in the open.

## 13. File structure

```text
mini15-sql-advanced-patterns/
├── README.md                 Project overview and query table
├── DOCUMENTATION.md          This full documentation
├── LICENSE                   Proprietary licence
├── .gitignore                Keeps data/demo.db out of the repo
├── run_queries.py            Builds the DB, runs queries, 66 checks
├── data/
│   ├── README.md             Data dictionary
│   ├── schema.sql            Four table definitions
│   ├── seed.sql              SAMPLE rows: 12/9/32/52
│   └── demo.db               Built locally, not in the repo
├── sql/
│   ├── 01_month_spine_recursive_cte.sql
│   ├── 02_ordering_streaks_gaps_and_islands.sql
│   ├── 03_running_total_moving_average.sql
│   ├── 04_days_between_orders_lag.sql
│   ├── 05_spend_quartiles_ntile.sql
│   ├── 06_category_pivot_by_month.sql
│   ├── 07_quarter_sets_union_except_intersect.sql
│   ├── 08_products_bought_together_self_join.sql
│   ├── 09_category_subtotals_union_all.sql
│   └── 10_cumulative_share_pareto.sql
└── outputs/
    ├── 01_month_spine_recursive_cte.txt
    ├── 02_ordering_streaks_gaps_and_islands.txt
    ├── 03_running_total_moving_average.txt
    ├── 04_days_between_orders_lag.txt
    ├── 05_spend_quartiles_ntile.txt
    ├── 06_category_pivot_by_month.txt
    ├── 07_quarter_sets_union_except_intersect.txt
    ├── 08_products_bought_together_self_join.txt
    ├── 09_category_subtotals_union_all.txt
    ├── 10_cumulative_share_pareto.txt
    └── SUMMARY.md            Headline answers and reconciliation
```

Every file listed above exists in the project, except `data/demo.db`, which is built locally by
`run_queries.py` and intentionally not uploaded.

I am Muhammad Hashir. This pack is part of my Data Analyst portfolio. The shop is fictional. The SQL
patterns, the checks, and the reconciliation are the work I stand behind.