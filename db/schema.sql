-- Кросс-платформенная складская система: схема базы данных (SQLite)
-- Запуск: sqlite3 diploma.db < db/schema.sql
PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS chat_messages;
DROP TABLE IF EXISTS chat_sessions;
DROP TABLE IF EXISTS stock_movements;
DROP TABLE IF EXISTS stock;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS suppliers;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS warehouses;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS roles;

CREATE TABLE roles (
    id   INTEGER PRIMARY KEY,
    name VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE users (
    id            INTEGER PRIMARY KEY,
    username      VARCHAR(50)  NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name     VARCHAR(100) NOT NULL,
    role_id       INTEGER      NOT NULL,
    created_at    DATE         NOT NULL DEFAULT (date('now')),
    FOREIGN KEY (role_id) REFERENCES roles(id)
);

CREATE TABLE warehouses (
    id      INTEGER PRIMARY KEY,
    name    VARCHAR(100) NOT NULL,
    address VARCHAR(200),
    type    VARCHAR(20)  NOT NULL CHECK (type IN ('warehouse', 'shop'))
);

CREATE TABLE categories (
    id   INTEGER PRIMARY KEY,
    name VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE suppliers (
    id    INTEGER PRIMARY KEY,
    name  VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100)
);

CREATE TABLE products (
    id          INTEGER PRIMARY KEY,
    sku         VARCHAR(20)   NOT NULL UNIQUE,
    name        VARCHAR(100)  NOT NULL,
    category_id INTEGER       NOT NULL,
    supplier_id INTEGER       NOT NULL,
    unit        VARCHAR(10)   NOT NULL,
    price       DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    min_stock   INTEGER       NOT NULL DEFAULT 0 CHECK (min_stock >= 0),
    created_at  DATE          NOT NULL DEFAULT (date('now')),
    FOREIGN KEY (category_id) REFERENCES categories(id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers(id)
);

-- Связь многие-ко-многим: товар хранится на многих складах, на складе много товаров
CREATE TABLE stock (
    id           INTEGER PRIMARY KEY,
    product_id   INTEGER NOT NULL,
    warehouse_id INTEGER NOT NULL,
    quantity     INTEGER NOT NULL DEFAULT 0 CHECK (quantity >= 0),
    UNIQUE (product_id, warehouse_id),
    FOREIGN KEY (product_id)   REFERENCES products(id),
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(id)
);

CREATE TABLE stock_movements (
    id           INTEGER PRIMARY KEY,
    product_id   INTEGER NOT NULL,
    warehouse_id INTEGER NOT NULL,
    user_id      INTEGER NOT NULL,
    type         VARCHAR(3) NOT NULL CHECK (type IN ('IN', 'OUT')),
    quantity     INTEGER NOT NULL CHECK (quantity > 0),
    created_at   DATE    NOT NULL DEFAULT (date('now')),
    comment      VARCHAR(200),
    FOREIGN KEY (product_id)   REFERENCES products(id),
    FOREIGN KEY (warehouse_id) REFERENCES warehouses(id),
    FOREIGN KEY (user_id)      REFERENCES users(id)
);

CREATE TABLE chat_sessions (
    id         INTEGER PRIMARY KEY,
    user_id    INTEGER NOT NULL,
    started_at DATE    NOT NULL DEFAULT (date('now')),
    FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE chat_messages (
    id         INTEGER PRIMARY KEY,
    session_id INTEGER NOT NULL,
    sender     VARCHAR(10) NOT NULL CHECK (sender IN ('user', 'assistant')),
    content    TEXT        NOT NULL,
    created_at DATE        NOT NULL DEFAULT (date('now')),
    FOREIGN KEY (session_id) REFERENCES chat_sessions(id)
);

-- ---------- Тестовые данные ----------
INSERT INTO roles (id, name) VALUES
 (1, 'admin'), (2, 'manager'), (3, 'storekeeper'), (4, 'auditor'), (5, 'viewer');

INSERT INTO users (id, username, password_hash, full_name, role_id, created_at) VALUES
 (1, 'admin',   'hash_admin_demo',   'Администратор Системы', 1, '2026-09-01'),
 (2, 'manager', 'hash_manager_demo', 'Айгерим Серикова',     2, '2026-09-02'),
 (3, 'store1',  'hash_store1_demo',  'Данияр Ахметов',       3, '2026-09-03'),
 (4, 'store2',  'hash_store2_demo',  'Мадина Касымова',      3, '2026-09-03'),
 (5, 'audit',   'hash_audit_demo',   'Ерлан Нурланов',       4, '2026-09-05');

INSERT INTO warehouses (id, name, address, type) VALUES
 (1, 'Центральный склад', 'Алматы, ул. Складская 1', 'warehouse'),
 (2, 'Склад №2',          'Алматы, ул. Складская 15', 'warehouse'),
 (3, 'Магазин «Центр»',   'Алматы, пр. Абая 10',     'shop'),
 (4, 'Магазин «Юг»',      'Алматы, ул. Тимирязева 5', 'shop'),
 (5, 'Склад хранения',    'Алматы, ул. Рабочая 3',   'warehouse');

INSERT INTO categories (id, name) VALUES
 (1, 'Молочные продукты'), (2, 'Бакалея'), (3, 'Напитки'), (4, 'Хлебобулочные'), (5, 'Масла и соусы');

INSERT INTO suppliers (id, name, phone, email) VALUES
 (1, 'ТОО «Молочный дом»', '+7 727 111 11 11', 'info@milkhouse.kz'),
 (2, 'ТОО «Зерно-Опт»',    '+7 727 222 22 22', 'sales@zernoopt.kz'),
 (3, 'ТОО «АкваПро»',      '+7 727 333 33 33', 'order@aquapro.kz'),
 (4, 'ТОО «Пекарь»',       '+7 727 444 44 44', 'bake@pekar.kz'),
 (5, 'ТОО «Агро-Масло»',   '+7 727 555 55 55', 'oil@agromaslo.kz');

INSERT INTO products (id, sku, name, category_id, supplier_id, unit, price, min_stock, created_at) VALUES
 (1, 'MLK-001', 'Молоко 1 л',             1, 1, 'шт', 450.00, 100, '2026-09-10'),
 (2, 'BRD-001', 'Хлеб пшеничный',         4, 4, 'шт', 180.00,  80, '2026-09-10'),
 (3, 'SGR-001', 'Сахар 1 кг',             2, 2, 'шт', 520.00,  60, '2026-09-11'),
 (4, 'OIL-001', 'Масло подсолнечное 1 л', 5, 5, 'шт', 950.00,  50, '2026-09-11'),
 (5, 'RIC-001', 'Рис 1 кг',               2, 2, 'шт', 780.00,  40, '2026-09-12'),
 (6, 'WTR-001', 'Вода 5 л',               3, 3, 'шт', 600.00,  70, '2026-09-12'),
 (7, 'PST-001', 'Макароны 400 г',         2, 2, 'шт', 350.00,  60, '2026-09-13'),
 (8, 'KEF-001', 'Кефир 1 л',              1, 1, 'шт', 480.00,  60, '2026-09-13');

INSERT INTO stock (id, product_id, warehouse_id, quantity) VALUES
 (1, 1, 1, 120), (2, 2, 1, 200), (3, 3, 1, 45),  (4, 4, 1, 90),  (5, 5, 1, 300),
 (6, 6, 2, 150), (7, 7, 2, 30),  (8, 8, 1, 70),  (9, 1, 3, 40),  (10, 2, 3, 60);

INSERT INTO stock_movements (id, product_id, warehouse_id, user_id, type, quantity, created_at, comment) VALUES
 (1,  1, 1, 3, 'IN',  300, '2026-11-02', 'Поставка от поставщика'),
 (2,  1, 1, 3, 'OUT',  80, '2026-11-05', 'Отгрузка в магазин'),
 (3,  2, 1, 4, 'IN',  400, '2026-11-03', 'Поставка'),
 (4,  2, 1, 4, 'OUT', 150, '2026-11-06', 'Отгрузка в магазин'),
 (5,  3, 1, 3, 'IN',  100, '2026-11-04', 'Поставка'),
 (6,  3, 1, 3, 'OUT',  55, '2026-11-10', 'Отгрузка'),
 (7,  4, 1, 4, 'IN',  150, '2026-11-04', 'Поставка'),
 (8,  4, 1, 4, 'OUT',  60, '2026-11-12', 'Отгрузка'),
 (9,  6, 2, 3, 'IN',  250, '2026-11-08', 'Поставка'),
 (10, 6, 2, 3, 'OUT', 100, '2026-11-14', 'Отгрузка'),
 (11, 7, 2, 4, 'IN',   80, '2026-11-09', 'Поставка'),
 (12, 7, 2, 4, 'OUT',  50, '2026-11-15', 'Отгрузка'),
 (13, 1, 1, 3, 'OUT',  60, '2026-11-18', 'Отгрузка в магазин'),
 (14, 5, 1, 4, 'IN',  400, '2026-11-20', 'Поставка'),
 (15, 5, 1, 4, 'OUT', 100, '2026-11-22', 'Отгрузка');

INSERT INTO chat_sessions (id, user_id, started_at) VALUES
 (1, 2, '2026-11-20'), (2, 3, '2026-11-21'), (3, 2, '2026-11-22'), (4, 4, '2026-11-23'), (5, 5, '2026-11-24');

INSERT INTO chat_messages (id, session_id, sender, content, created_at) VALUES
 (1,  1, 'user',      'Какие товары заканчиваются?',                         '2026-11-20'),
 (2,  1, 'assistant', 'Ниже минимума: Сахар 1 кг и Макароны 400 г.',          '2026-11-20'),
 (3,  2, 'user',      'Сколько молока на центральном складе?',               '2026-11-21'),
 (4,  2, 'assistant', 'На Центральном складе 120 шт молока.',                 '2026-11-21'),
 (5,  3, 'user',      'Что чаще всего отгружали в ноябре?',                  '2026-11-22'),
 (6,  3, 'assistant', 'Чаще всего отгружали хлеб и молоко.',                  '2026-11-22'),
 (7,  4, 'user',      'Когда закончится сахар при таком расходе?',           '2026-11-23'),
 (8,  4, 'assistant', 'По расходу ноября сахара хватит примерно на месяц.',  '2026-11-23'),
 (9,  5, 'user',      'Покажи движение риса за неделю.',                     '2026-11-24'),
 (10, 5, 'assistant', 'Приход 400 шт (20.11), расход 100 шт (22.11).',        '2026-11-24');
