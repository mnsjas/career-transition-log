CREATE OR REPLACE TABLE `ga4-funnel-portfolio-516313.ga4_portfolio.funnel_by_segment` AS
WITH u AS(
  SELECT user_pseudo_id,
    ANY_VALUE(device.category) AS device_category,
    ANY_VALUE(traffic_source.medium) AS medium,
    MAX(IF(event_name = 'view_item', 1, 0)) AS viewed,
    MAX(IF(event_name = 'add_to_cart', 1, 0)) AS carted,
    MAX(IF(event_name = 'begin_checkout', 1, 0)) AS checkout,
    MAX(IF(event_name = 'purchase', 1, 0)) AS purchased
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  GROUP BY user_pseudo_id
)
SELECT u.device_category, u.medium, 1 AS step_no, '1_商品閲覧' AS step, sum(u.viewed) AS users FROM u GROUP BY 1, 2
UNION ALL
SELECT u.device_category, u.medium, 2 AS step_no, '2_カート追加' AS step, sum(u.carted) AS users FROM u GROUP BY 1, 2
UNION ALL
SELECT u.device_category, u.medium, 3 AS step_no, '3_購入手続き' AS step, sum(u.checkout) AS users FROM u GROUP BY 1, 2
UNION ALL
SELECT u.device_category, u.medium, 4 AS step_no, '4_購入' AS step, sum(u.purchased) AS users FROM u GROUP BY 1, 2;
