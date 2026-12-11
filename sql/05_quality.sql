DO $$ BEGIN
 IF (SELECT count(*) FROM customers)<>2000 OR (SELECT count(*) FROM products)<>100 OR (SELECT count(*) FROM orders)<>12000 OR (SELECT count(*) FROM order_items)<>36000 THEN RAISE EXCEPTION 'Unexpected seed counts'; END IF;
 IF EXISTS(SELECT 1 FROM orders JOIN customers USING(customer_id) WHERE order_date<signup_date) THEN RAISE EXCEPTION 'Order before signup'; END IF;
 IF EXISTS(SELECT 1 FROM orders o WHERE NOT EXISTS(SELECT 1 FROM order_items i WHERE i.order_id=o.order_id)) THEN RAISE EXCEPTION 'Empty order'; END IF;
 IF (SELECT sum(revenue) FROM vw_sales) IS DISTINCT FROM (SELECT sum(i.quantity*i.unit_price) FROM order_items i JOIN orders o USING(order_id) WHERE status='completed') THEN RAISE EXCEPTION 'Revenue reconciliation failed'; END IF;
END $$;
SELECT 'Quality checks passed' AS result;
