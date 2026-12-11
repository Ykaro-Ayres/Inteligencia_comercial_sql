BEGIN;
SELECT setseed(0.42);
INSERT INTO customers SELECT i, (ARRAY['Sudeste','Sul','Nordeste','Norte','Centro-Oeste'])[1+(i%5)], DATE '2023-01-01'+(i%365) FROM generate_series(1,2000) i;
INSERT INTO products SELECT i,(ARRAY['Eletronicos','Casa','Moda','Esporte','Beleza'])[1+(i%5)], 'Produto '||i, 10+i*2, round((10+i*2)*1.6,2) FROM generate_series(1,100) i;
INSERT INTO orders SELECT i, 1+floor(random()*2000)::int, DATE '2024-01-01'+floor(random()*731)::int, CASE WHEN i%17=0 THEN 'returned' WHEN i%11=0 THEN 'cancelled' ELSE 'completed' END FROM generate_series(1,12000) i;
INSERT INTO order_items SELECT o.order_id,p.product_id,1+floor(random()*4)::int,p.list_price,p.unit_cost FROM orders o CROSS JOIN generate_series(0,2) n JOIN products p ON p.product_id=1+((o.order_id*7+n*31)%100);
COMMIT;
