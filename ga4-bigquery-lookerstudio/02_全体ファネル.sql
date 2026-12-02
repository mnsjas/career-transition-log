With u AS (
  SELECT user_pseudo_id,
    MAX(IF(event_name = 'view_item',1,0)) AS viewed,
    MAX(IF(event_name = 'add_to_cart',1,0)) AS carted,
    MAX(IF(event_name = 'begin_checkout',1,0)) AS checkout,
    MAX(IF(event_name = 'purchase',1,0)) AS purchased
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  GROUP BY user_pseudo_id)
SELECT 
  SUM(viewed) AS step1_view,
  SUM(viewed * carted) AS step2_cart,
  SUM(viewed * carted * checkout) AS step3_checkout,
  SUM(viewed * carted * checkout * purchased) AS step4_purchase,
  ROUND(SAFE_DIVIDE(SUM(viewed * carted), SUM(viewed)),3) AS view_to_cart,
  ROUND(SAFE_DIVIDE(SUM(viewed * carted * checkout), SUM(viewed * carted)), 3) AS cart_to_checkout,
  ROUND(SAFE_DIVIDE(SUM(viewed * carted * checkout * purchased), SUM(viewed * carted * checkout)), 3) AS checkout_to_purchase
FROM u;



