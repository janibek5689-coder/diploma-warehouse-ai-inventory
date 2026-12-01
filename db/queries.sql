-- Запросы к базе данных складской системы (SQLite). Запуск после schema.sql:
-- sqlite3 diploma.db < db/queries.sql

-- Прецедент: Просмотреть остатки (по складу)
SELECT p.name AS product, w.name AS warehouse, s.quantity, p.min_stock
FROM stock s
JOIN products p   ON p.id = s.product_id
JOIN warehouses w ON w.id = s.warehouse_id
WHERE w.id = 1
ORDER BY p.name;

-- Прецедент: Просмотреть остатки (товары ниже минимального запаса)
SELECT p.name AS product, w.name AS warehouse, s.quantity, p.min_stock
FROM stock s
JOIN products p   ON p.id = s.product_id
JOIN warehouses w ON w.id = s.warehouse_id
WHERE s.quantity < p.min_stock
ORDER BY s.quantity;

-- Прецедент: Получить отчёт по движению (приход и расход по товарам за ноябрь)
SELECT p.name AS product, m.type, SUM(m.quantity) AS total_qty, COUNT(*) AS operations
FROM stock_movements m
JOIN products p ON p.id = m.product_id
WHERE m.created_at BETWEEN '2026-11-01' AND '2026-11-30'
GROUP BY p.id, m.type
ORDER BY p.name, m.type;

-- Прецедент: Получить отчёт по движению (топ-3 по расходу)
SELECT p.name AS product, SUM(m.quantity) AS total_out
FROM stock_movements m
JOIN products p ON p.id = m.product_id
WHERE m.type = 'OUT'
GROUP BY p.id
ORDER BY total_out DESC
LIMIT 3;

-- Прецедент: Зарегистрировать движение товара (расход 20 шт молока со склада 1, пользователь 3)
BEGIN TRANSACTION;

INSERT INTO stock_movements (product_id, warehouse_id, user_id, type, quantity, created_at, comment)
SELECT 1, 1, 3, 'OUT', 20, '2026-11-25', 'Отгрузка в магазин'
WHERE EXISTS (
    SELECT 1 FROM stock
    WHERE product_id = 1 AND warehouse_id = 1 AND quantity >= 20
);

UPDATE stock
SET quantity = quantity - 20
WHERE product_id = 1 AND warehouse_id = 1 AND quantity >= 20;

COMMIT;

-- Прецедент: Управлять каталогом товаров (товары с категорией и поставщиком)
SELECT p.sku, p.name, c.name AS category, sp.name AS supplier, p.price
FROM products p
JOIN categories c ON c.id = p.category_id
JOIN suppliers sp ON sp.id = p.supplier_id
ORDER BY c.name, p.name;

-- Прецедент: Задать вопрос ИИ-ассистенту (история диалога пользователя 2)
SELECT cs.id AS session_id, cm.sender, cm.content, cm.created_at
FROM chat_sessions cs
JOIN chat_messages cm ON cm.session_id = cs.id
WHERE cs.user_id = 2
ORDER BY cs.id, cm.id;

-- Прецедент: Посмотреть прогноз потребности (расход молока по дням: вход для стратегии прогноза)
SELECT created_at AS day, SUM(quantity) AS qty_out
FROM stock_movements
WHERE product_id = 1 AND type = 'OUT'
GROUP BY created_at
ORDER BY created_at;
