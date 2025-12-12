SELECT
  p.id,
  pt.title,
  COALESCE(
    (
      SELECT SUM(COALESCE(od1.product_amount,0))
      FROM order_details od1
      WHERE od1.product_id = p.id
        AND COALESCE(od1.price,0) > 0
        AND ((COALESCE(od1.price,0) - COALESCE(od1.price_with_discount, od1.price)) / COALESCE(od1.price,0)) > 0.05
    ), 0
  ) AS count_with_discount_5,
  COALESCE(
    (
      SELECT SUM(COALESCE(od2.product_amount,0))
      FROM order_details od2
      WHERE od2.product_id = p.id
        AND (
          COALESCE(od2.price,0) = 0
          OR ((COALESCE(od2.price,0) - COALESCE(od2.price_with_discount, od2.price)) / NULLIF(COALESCE(od2.price,0),0)) <= 0.05
        )
    ), 0
  ) AS count_without_discount_5,
  -- percentage difference = (with - without) / (with + without) * 100, 0 when denom = 0
  ROUND(
    (
      (COALESCE(
         (SELECT SUM(COALESCE(od3.product_amount,0)) FROM order_details od3
          WHERE od3.product_id = p.id
            AND COALESCE(od3.price,0) > 0
            AND ((COALESCE(od3.price,0) - COALESCE(od3.price_with_discount, od3.price)) / COALESCE(od3.price,0)) > 0.05
         ), 0)
       -
       COALESCE(
         (SELECT SUM(COALESCE(od4.product_amount,0)) FROM order_details od4
          WHERE od4.product_id = p.id
            AND (
              COALESCE(od4.price,0) = 0
              OR ((COALESCE(od4.price,0) - COALESCE(od4.price_with_discount, od4.price)) / NULLIF(COALESCE(od4.price,0),0)) <= 0.05
            )
         ), 0)
      ) * 100.0
    ) /
    NULLIF(
      COALESCE(
        (SELECT SUM(COALESCE(od5.product_amount,0)) FROM order_details od5
         WHERE od5.product_id = p.id
           AND COALESCE(od5.price,0) > 0
           AND ((COALESCE(od5.price,0) - COALESCE(od5.price_with_discount, od5.price)) / COALESCE(od5.price,0)) > 0.05
        ), 0)
      +
      COALESCE(
        (SELECT SUM(COALESCE(od6.product_amount,0)) FROM order_details od6
         WHERE od6.product_id = p.id
           AND (
             COALESCE(od6.price,0) = 0
             OR ((COALESCE(od6.price,0) - COALESCE(od6.price_with_discount, od6.price)) / NULLIF(COALESCE(od6.price,0),0)) <= 0.05
           )
        ), 0)
    , 0)
  , 2) AS difference
FROM product p
LEFT JOIN product_title pt ON pt.id = p.product_title_id
WHERE p.id IS NOT NULL
ORDER BY p.id ASC;
