SELECT
  pt.id AS product_id,
  pt.title,

  -- scalar subquery: pick the manufacturer_id that has the greatest total qty sold for this title
  -- if none sold, returns NULL
  (
    SELECT MIN(t.manufacturer_id)
    FROM (
      SELECT p2.manufacturer_id AS manufacturer_id, SUM(COALESCE(od2.product_amount,0)) AS qty
      FROM product p2
      LEFT JOIN order_details od2 ON od2.product_id = p2.id
      WHERE p2.product_title_id = pt.id
      GROUP BY p2.manufacturer_id
    ) AS t
    WHERE t.qty = (
      SELECT MAX(t2.qty)
      FROM (
        SELECT SUM(COALESCE(od3.product_amount,0)) AS qty
        FROM product p3
        LEFT JOIN order_details od3 ON od3.product_id = p3.id
        WHERE p3.product_title_id = pt.id
        GROUP BY p3.manufacturer_id
      ) AS t2
    )
  ) AS manufacturer_id,

  -- manufacturer name by id (NULL if no manufacturer)
  (
    SELECT m.name
    FROM manufacturer m
    WHERE m.id = (
      SELECT MIN(t3.manufacturer_id)
      FROM (
        SELECT p4.manufacturer_id AS manufacturer_id, SUM(COALESCE(od4.product_amount,0)) AS qty
        FROM product p4
        LEFT JOIN order_details od4 ON od4.product_id = p4.id
        WHERE p4.product_title_id = pt.id
        GROUP BY p4.manufacturer_id
      ) AS t3
      WHERE t3.qty = (
        SELECT MAX(t4.qty)
        FROM (
          SELECT SUM(COALESCE(od5.product_amount,0)) AS qty
          FROM product p5
          LEFT JOIN order_details od5 ON od5.product_id = p5.id
          WHERE p5.product_title_id = pt.id
          GROUP BY p5.manufacturer_id
        ) AS t4
      )
    )
  ) AS manufacturer

FROM product_title pt
ORDER BY pt.id ASC;
