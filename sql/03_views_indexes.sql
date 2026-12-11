CREATE INDEX idx_orders_customer_date ON orders(customer_id,order_date);
CREATE INDEX idx_orders_status_date ON orders(status,order_date);
CREATE INDEX idx_items_product ON order_items(product_id);
CREATE VIEW vw_sales AS SELECT o.order_id,o.customer_id,o.order_date,c.region,p.category,p.product_id,p.product_name,i.quantity,i.quantity*i.unit_price AS revenue,i.quantity*i.unit_cost AS cost FROM orders o JOIN customers c USING(customer_id) JOIN order_items i USING(order_id) JOIN products p USING(product_id) WHERE o.status='completed';
ANALYZE;
