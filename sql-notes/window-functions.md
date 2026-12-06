# ウィンドウ関数 — パターンノート

テストデータ: `orders (order_id, user_id, order_date, category, amount)` — 10行、sqliteonline。

```sql
CREATE TABLE orders (
  order_id INT, user_id INT, order_date DATE, category TEXT, amount INT
);
INSERT INTO orders (order_id, user_id, order_date, category, amount) VALUES
(1, 101, '2026-01-05', 'book',     1200),
(2, 101, '2026-01-20', 'food',      800),
(3, 101, '2026-03-02', 'book',     1500),
(4, 102, '2026-01-08', 'food',     3000),
(5, 102, '2026-01-08', 'book',     3000),
(6, 102, '2026-02-14', 'gadget',   9800),
(7, 103, '2026-02-01', 'book',      600),
(8, 103, '2026-02-25', 'food',     1200),
(9, 103, '2026-03-15', 'gadget',   4500),
(10, 104, '2026-03-20', 'food',     700);
```
---

## ROW_NUMBER

**Q:** 各ユーザーの初回注文はいつで、何を買ったか?

```sql
WITH ranked_orders AS (
SELECT *, 
ROW_NUMBER() OVER(
  PARTITION BY user_id
  ORDER BY order_date) AS rn
FROM orders
  )
SELECT * FROM ranked_orders
WHERE rn = 1
```

**Q:** 各ユーザーの最も金額が大きい注文はいつで、何を買ったか?

```sql
WITH ranked_orders AS (
  SELECT *, 
   ROW_NUMBER() OVER (
    PARTITION BY user_id
    ORDER BY amount DESC) AS rn
  FROM orders)
 SELECT * FROM ranked_orders
 WHERE rn = 1
```

**使いどころ:** グループ内でN件目を取得(初回注文、最新の1件、カテゴリごとのTop1)。面接頻出。

---

## RANK / DENSE_RANK

**Q:** 各カテゴリで単価が最も高い取引はどれか?

```sql
WITH ranked_orders AS(
  SELECT *, RANK() OVER (
    PARTITION BY category
    ORDER BY amount DESC) AS rank
  FROM orders
  )
 SELECT * FROM ranked_orders
 WHERE rank = 1
```

**Q:** 全取引のうち金額Top5の取引はどれか?

```sql
WITH top5 AS(
  SELECT *, RANK() OVER (
    ORDER BY amount DESC) AS rank
  FROM orders
  )
SELECT * FROM top5
WHERE rank < 6
```

**使いどころ:** グループ内のN件目、最大値、TopN

---

## LAG

**Q:** 各店舗の売上の前月比を算出する

```sql
with ordered_sales As(
SELECT shop_name, year, month, sales, LAG(sales) OVER(
  PARTITION BY shop_name
  order by year, month) AS sales_lag
FROM sales
  )
SELECT *, ROUND(sales*1.0/sales_lag,2) AS sales_ratio
FROM ordered_sales
```

**使いどころ:** 前月比・前年同月比。

---

## LEAD

**Q:** 全店舗の2025年各月の売上について、前年同月比の伸び率を算出する(この例はあまり良くない)

```sql
with ordered_sales As(
SELECT shop_name, year, month, sales, LEAD(sales) OVER(
  PARTITION BY shop_name, month
  order by year) AS sales_lead
FROM sales
  )
SELECT *, ROUND((sales_lead/(sales*1.0)-1), 2) AS sales_ratio
FROM ordered_sales
```

**Q:** ユーザーが初回購入してから2回目の注文までにどれくらいの期間が空くかを算出する

```SQL
WITH new_order AS (
SELECT *, LEAD(order_date) OVER(
  PARTITION BY user_id
  order BY order_date, order_id) AS next_od,
  RANK() OVER (
    PARTITION BY user_id
    order BY order_date, order_id) AS rank
FROM orders
  )
SELECT user_id, order_date, next_od, julianday(next_od) - julianday(order_date) AS time_span
FROM new_order
WHERE rank = 1
```

**使いどころ:** リピート率、購入間隔、株価の変動

---

## 移動平均

**Q:**　直近3か月の平均売上

```sql
SELECT *,  AVG(sales) OVER(
  PARTITION BY shop_name
  ORDER BY year, month
  ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS avg_sales
FROM sales
```

**Q** 開業から当月までの平均売上

```sql
SELECT *,  AVG(sales) OVER(
  PARTITION BY shop_name
  ORDER BY year, month
  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS avg_sales
FROM sales
```

**使いどころ:** 日次売上の7日移動平均(曜日による変動を平滑化)、1週間の平均気温、数か月間の平均売上
