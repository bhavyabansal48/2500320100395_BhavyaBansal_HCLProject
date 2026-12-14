-- ============================================================================
-- Project No. 1: Sales Performance Dashboard (Superstore Star Schema)
-- Target Database: Oracle SQL (19c / 21c / 23ai / Oracle FreeSQL)
-- File: sql/01_ddl.sql
-- ============================================================================

-- Optional cleanup when re-running on an existing schema:
-- DROP TABLE fact_orders CASCADE CONSTRAINTS;
-- DROP TABLE dim_products CASCADE CONSTRAINTS;
-- DROP TABLE dim_customers CASCADE CONSTRAINTS;

CREATE TABLE dim_customers (
    customer_id   VARCHAR2(20)  PRIMARY KEY,
    customer_name VARCHAR2(100) NOT NULL,
    segment       VARCHAR2(30)  NOT NULL
);

CREATE TABLE dim_products (
    product_id   VARCHAR2(30)  PRIMARY KEY,
    product_name VARCHAR2(255) NOT NULL,
    category     VARCHAR2(50)  NOT NULL,
    sub_category VARCHAR2(50)  NOT NULL
);

CREATE TABLE fact_orders (
    row_id      NUMBER(10)    PRIMARY KEY,
    order_id    VARCHAR2(30)  NOT NULL,
    order_date  DATE          NOT NULL,
    ship_date   DATE          NOT NULL,
    ship_mode   VARCHAR2(30)  NOT NULL,
    customer_id VARCHAR2(20)  NOT NULL,
    product_id  VARCHAR2(30)  NOT NULL,
    region      VARCHAR2(20)  NOT NULL,
    state       VARCHAR2(50)  NOT NULL,
    city        VARCHAR2(50)  NOT NULL,
    sales       NUMBER(12, 4) NOT NULL,
    quantity    NUMBER(10)    NOT NULL,
    discount    NUMBER(5, 4)  NOT NULL,
    profit      NUMBER(12, 4) NOT NULL,
    CONSTRAINT fk_fact_customer FOREIGN KEY (customer_id) REFERENCES dim_customers(customer_id),
    CONSTRAINT fk_fact_product  FOREIGN KEY (product_id)  REFERENCES dim_products(product_id)
);
