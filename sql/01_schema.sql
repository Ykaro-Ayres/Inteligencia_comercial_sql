BEGIN;
CREATE TABLE customers (customer_id integer PRIMARY KEY, region text NOT NULL, signup_date date NOT NULL);
CREATE TABLE products (product_id integer PRIMARY KEY, category text NOT NULL, product_name text NOT NULL, unit_cost numeric(12,2) NOT NULL CHECK(unit_cost>=0), list_price numeric(12,2) NOT NULL CHECK(list_price>=0));
CREATE TABLE orders (order_id integer PRIMARY KEY, customer_id integer NOT NULL REFERENCES customers, order_date date NOT NULL, status text NOT NULL CHECK(status IN ('completed','cancelled','returned')));
CREATE TABLE order_items (order_id integer REFERENCES orders, product_id integer REFERENCES products, quantity integer NOT NULL CHECK(quantity>0), unit_price numeric(12,2) NOT NULL CHECK(unit_price>=0), unit_cost numeric(12,2) NOT NULL CHECK(unit_cost>=0), PRIMARY KEY(order_id,product_id));
COMMIT;
