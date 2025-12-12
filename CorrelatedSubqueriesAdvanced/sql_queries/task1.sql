-- Query 1: customers (including anonymous) whose avg purchase per order > 70
WITH distinct_customers AS (
  SELECT DISTINCT customer_id
  FROM customer_order
)
SELECT
  p.name,
  p.surname,
  ROUND(
    (
      -- correlated subquery: average order sum for this customer_id (NULL allowed)
      SELECT AVG(order_sum)
      FROM (
        SELECT SUM(COALESCE(od.price_with_discount, od.price) * COALESCE(od.product_amount,0)) AS order_sum
        FROM customer_order co
        JOIN order_details od ON od.customer_order_id = co.id
        WHERE (co.customer_id = dc.customer_id OR (co.customer_id IS NULL AND dc.customer_id IS NULL))
        GROUP BY co.id
      ) AS orders
    ), 2
  ) AS avg_purchase,
  ROUND(
    COALESCE(
      (
        -- correlated subquery: total sum for this customer_id
        SELECT SUM(COALESCE(od2.price_with_discount, od2.price) * COALESCE(od2.product_amount,0))
        FROM customer_order co2
        JOIN order_details od2 ON od2.customer_order_id = co2.id
        WHERE (co2.customer_id = dc.customer_id OR (co2.customer_id IS NULL AND dc.customer_id IS NULL))
      ), 0
    ), 2
  ) AS sum_purchase
FROM distinct_customers dc
LEFT JOIN customer c ON c.person_id = dc.customer_id
LEFT JOIN person p ON p.id = c.person_id
-- required WHERE: filter by correlated avg_purchase > 70 (keeps anonymous row if it meets criteria)
WHERE (
  SELECT AVG(order_sum)
  FROM (
    SELECT SUM(COALESCE(od3.price_with_discount, od3.price) * COALESCE(od3.product_amount,0)) AS order_sum
    FROM customer_order co3
    JOIN order_details od3 ON od3.customer_order_id = co3.id
    WHERE (co3.customer_id = dc.customer_id OR (co3.customer_id IS NULL AND dc.customer_id IS NULL))
    GROUP BY co3.id
  ) AS orders2
) > 70
ORDER BY sum_purchase ASC, p.surname ASC;
