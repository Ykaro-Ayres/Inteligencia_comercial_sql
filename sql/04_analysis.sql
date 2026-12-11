-- 1. Indicadores executivos
SELECT sum(revenue) AS revenue,sum(revenue-cost) AS gross_profit,count(DISTINCT order_id) AS orders,round(sum(revenue)/NULLIF(count(DISTINCT order_id),0),2) AS avg_ticket,round(100*sum(revenue-cost)/NULLIF(sum(revenue),0),2) AS margin_pct FROM vw_sales;
-- 2. Crescimento mensal
WITH monthly AS (SELECT date_trunc('month',order_date)::date AS month,sum(revenue) AS revenue FROM vw_sales GROUP BY 1), previous AS (SELECT *,lag(revenue) OVER(ORDER BY month) AS prior FROM monthly) SELECT *,round(100*(revenue-prior)/NULLIF(prior,0),2) AS growth_pct FROM previous ORDER BY month;
-- 3. Ranking de produtos
WITH totals AS (SELECT category,product_id,product_name,sum(revenue) AS revenue FROM vw_sales GROUP BY 1,2,3), ranked AS (SELECT *,dense_rank() OVER(PARTITION BY category ORDER BY revenue DESC) AS position FROM totals) SELECT * FROM ranked WHERE position<=3 ORDER BY category,position;
-- 4. Desempenho regional
SELECT region,sum(revenue) AS revenue,sum(revenue-cost) AS profit,count(DISTINCT customer_id) AS buyers FROM vw_sales GROUP BY region ORDER BY revenue DESC;
-- 5. Segmentação RFM
WITH rfm AS (SELECT customer_id,DATE '2026-01-01'-max(order_date) AS recency,count(DISTINCT order_id) AS frequency,sum(revenue) AS monetary FROM vw_sales GROUP BY customer_id), scores AS (SELECT *,ntile(5) OVER(ORDER BY recency DESC,customer_id) AS r,ntile(5) OVER(ORDER BY frequency,customer_id) AS f,ntile(5) OVER(ORDER BY monetary,customer_id) AS m FROM rfm) SELECT *,CASE WHEN r>=4 AND f>=4 AND m>=4 THEN 'Champions' WHEN r<=2 AND f>=4 THEN 'At risk' ELSE 'Other' END AS segment FROM scores ORDER BY monetary DESC;
-- 6. Retenção por coorte
WITH activity AS (SELECT DISTINCT customer_id,date_trunc('month',order_date)::date AS month FROM vw_sales), cohorts AS (SELECT customer_id,min(month) AS cohort FROM activity GROUP BY 1), sizes AS (SELECT cohort,count(*) AS size FROM cohorts GROUP BY 1), counts AS (SELECT cohort,month,count(*) AS active FROM activity JOIN cohorts USING(customer_id) GROUP BY 1,2) SELECT cohort,month, (extract(year FROM age(month,cohort))*12+extract(month FROM age(month,cohort)))::int AS month_number,active,round(100.0*active/size,2) AS retention_pct FROM counts JOIN sizes USING(cohort) ORDER BY cohort,month;
-- 7. Cancelamentos e devoluções
SELECT status,count(*) AS orders,round(100.0*count(*)/sum(count(*)) OVER(),2) AS pct FROM orders GROUP BY status ORDER BY orders DESC;
-- 8. Clientes sem compras concluídas
SELECT c.customer_id,c.region FROM customers c WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id=c.customer_id AND o.status='completed');
-- 9. Participação por categoria
SELECT category,sum(revenue) AS revenue,round(100*sum(revenue)/sum(sum(revenue)) OVER(),2) AS share_pct FROM vw_sales GROUP BY category ORDER BY revenue DESC;
-- 10. Plano de execução
EXPLAIN (ANALYZE,BUFFERS) SELECT * FROM orders WHERE customer_id=42 AND order_date>=DATE '2025-01-01';
