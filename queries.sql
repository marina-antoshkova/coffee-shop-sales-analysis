-- 1. Сколько всего заказов и какая общая выручка?
SELECT COUNT(*) AS total_orders,
       SUM(total_price) AS total_revenue
FROM sales;

-- 2. Выручка по категориям: что приносит больше денег?
SELECT category,
       SUM(total_price) AS revenue
FROM sales
GROUP BY category
ORDER BY revenue DESC;

-- 3. Топ-5 самых продаваемых товаров
SELECT product,
       SUM(quantity) AS units_sold
FROM sales
GROUP BY product
ORDER BY units_sold DESC
LIMIT 5;

-- 4. Выручка по дням недели: когда кофейня зарабатывает больше?
SELECT EXTRACT(ISODOW FROM order_date) AS day_num,
       TO_CHAR(order_date, 'FMDay')    AS weekday,
       COUNT(*)                        AS orders,
       SUM(total_price)                AS revenue
FROM sales
GROUP BY day_num, weekday
ORDER BY day_num;

-- 5. Средний чек
SELECT ROUND(AVG(total_price), 2) AS avg_check
FROM sales;

-- 6. В какие часы больше всего заказов? (поможет с графиком бариста)
SELECT EXTRACT(HOUR FROM order_time) AS hour,
       COUNT(*) AS orders
FROM sales
GROUP BY hour
ORDER BY orders DESC;

-- 7. Как платят гости? Доля каждого способа оплаты
SELECT payment_method,
       COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS share_pct
FROM sales
GROUP BY payment_method
ORDER BY orders DESC;

-- 8. Заказы с чеком выше среднего (подзапрос)
SELECT order_id, product, total_price
FROM sales
WHERE total_price > (SELECT AVG(total_price) FROM sales)
ORDER BY total_price DESC
LIMIT 10;

-- 9. Ежемесячная выручка: растём ли мы?
SELECT TO_CHAR(order_date, 'YYYY-MM') AS month,
       SUM(total_price) AS revenue
FROM sales
GROUP BY month
ORDER BY month;

-- 10. Топ-3 дня по выручке (простой CTE)
WITH daily_revenue AS (
    SELECT order_date,
           SUM(total_price) AS revenue
    FROM sales
    GROUP BY order_date
)
SELECT order_date, revenue
FROM daily_revenue
ORDER BY revenue DESC
LIMIT 3;

-- 11. Как меняется выручка месяц к месяцу?
WITH monthly AS (
    SELECT TO_CHAR(order_date, 'YYYY-MM')  AS month,
           COUNT(DISTINCT order_date)      AS days,
           SUM(total_price)                AS revenue
    FROM sales
    GROUP BY 1
)
SELECT month,
       revenue,
       ROUND(revenue / days, 0) AS revenue_per_day,
       LAG(revenue) OVER (ORDER BY month) AS prev_month,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS growth_pct
FROM monthly
ORDER BY month;

-- 12. Накопленная выручка с начала периода
WITH daily AS (
    SELECT order_date, SUM(total_price) AS revenue
    FROM sales
    GROUP BY order_date
)
SELECT order_date,
       revenue,
       SUM(revenue) OVER (ORDER BY order_date) AS running_total
FROM daily
ORDER BY order_date;