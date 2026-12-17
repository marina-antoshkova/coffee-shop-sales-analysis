CREATE TABLE IF NOT EXISTS sales (
    order_id       INT PRIMARY KEY,
    order_date     DATE,
    order_time     TIME,
    product        VARCHAR(50),
    category       VARCHAR(50),
    quantity       INT,
    unit_price     NUMERIC(10,2),
    total_price    NUMERIC(10,2),
    payment_method VARCHAR(20)
);