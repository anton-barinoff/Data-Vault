------------------------------------------------------------------------------------------
-- Скрипт 2: Первоначальная загрузка данных (Initial Load);
-- Описание: Выполняет полную загрузку данных из tpch.tiny в таблицы схемы dds;
-- Примечание: Запускается один раз. Защита от дублей обеспечивается проверкой NOT EXISTS.
------------------------------------------------------------------------------------------

-- 1. Загрузка Хабов
-- Хаб customer - клиенты
INSERT INTO postgresql.dds.hub_customer
SELECT md5(to_utf8(CAST(custkey AS VARCHAR))), custkey, CURRENT_TIMESTAMP, 'tpch.tiny.customer'
FROM tpch.tiny.customer
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.hub_customer h WHERE h.customer_hk = md5(to_utf8(CAST(custkey AS VARCHAR)))
);

-- Хаб order - заказы за день
INSERT INTO postgresql.dds.hub_order
SELECT md5(to_utf8(CAST(orderkey AS VARCHAR))), orderkey, CURRENT_TIMESTAMP, 'tpch.tiny.orders'
FROM tpch.tiny.orders
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.hub_order h WHERE h.order_hk = md5(to_utf8(CAST(orderkey AS VARCHAR)))
);

-- Хаб lineitem - позиции заказов
INSERT INTO postgresql.dds.hub_lineitem
SELECT md5(to_utf8(CAST(orderkey AS VARCHAR) || '-' || CAST(linenumber AS VARCHAR))), orderkey, linenumber, CURRENT_TIMESTAMP, 'tpch.tiny.lineitem'
FROM tpch.tiny.lineitem
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.hub_lineitem h WHERE h.lineitem_hk = md5(to_utf8(CAST(orderkey AS VARCHAR) || '-' || CAST(linenumber AS VARCHAR)))
);

-- 2. Загрузка Линков
-- Линк order -> customer
INSERT INTO postgresql.dds.link_order_customer
SELECT md5(to_utf8(CAST(orderkey AS VARCHAR) || '-' || CAST(custkey AS VARCHAR))), md5(to_utf8(CAST(orderkey AS VARCHAR))), md5(to_utf8(CAST(custkey AS VARCHAR))), CURRENT_TIMESTAMP, 'tpch.tiny.orders'
FROM tpch.tiny.orders
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.link_order_customer l WHERE l.link_order_customer_hk = md5(to_utf8(CAST(orderkey AS VARCHAR) || '-' || CAST(custkey AS VARCHAR)))
);

-- Линк lineitem -> order
INSERT INTO postgresql.dds.link_lineitem_order
SELECT md5(to_utf8(CAST(orderkey AS VARCHAR) || '-' || CAST(linenumber AS VARCHAR))), md5(to_utf8(CAST(orderkey AS VARCHAR) || '-' || CAST(linenumber AS VARCHAR))), md5(to_utf8(CAST(orderkey AS VARCHAR))), CURRENT_TIMESTAMP, 'tpch.tiny.lineitem'
FROM tpch.tiny.lineitem
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.link_lineitem_order lo WHERE lo.link_lineitem_order_hk = md5(to_utf8(CAST(orderkey AS VARCHAR) || '-' || CAST(linenumber AS VARCHAR)))
);

-- 3. Загрузка Саттелитов
-- Сателлит customer - версии клиентов
INSERT INTO postgresql.dds.sat_customer
SELECT 
    md5(to_utf8(CAST(custkey AS VARCHAR))), CURRENT_TIMESTAMP,
    md5(to_utf8(COALESCE(name,'') || COALESCE(address,'') || COALESCE(CAST(nationkey AS VARCHAR),'') || COALESCE(phone,'') || COALESCE(CAST(acctbal AS VARCHAR),'') || COALESCE(mktsegment,''))),
    name, address, nationkey, phone, acctbal, mktsegment, 'tpch.tiny.customer'
FROM tpch.tiny.customer
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.sat_customer s WHERE s.customer_hk = md5(to_utf8(CAST(custkey AS VARCHAR)))
);

-- Сателлит order - заказы
INSERT INTO postgresql.dds.sat_order
SELECT 
    md5(to_utf8(CAST(orderkey AS VARCHAR))), CURRENT_TIMESTAMP,
    md5(to_utf8(COALESCE(CAST(custkey AS VARCHAR),'') || COALESCE(orderstatus,'') || COALESCE(CAST(totalprice AS VARCHAR),'') || COALESCE(CAST(orderdate AS VARCHAR),'') || COALESCE(orderpriority,'') || COALESCE(clerk,'') || COALESCE(CAST(shippriority AS VARCHAR),'') || COALESCE(comment,''))),
    custkey, orderstatus, totalprice, orderdate, orderpriority, clerk, shippriority, comment, 'tpch.tiny.orders'
FROM tpch.tiny.orders
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.sat_order s WHERE s.order_hk = md5(to_utf8(CAST(orderkey AS VARCHAR)))
);

-- Сателлит lineitem - позиции заказов
INSERT INTO postgresql.dds.sat_lineitem
SELECT 
    md5(to_utf8(CAST(orderkey AS VARCHAR) || '-' || CAST(linenumber AS VARCHAR))), CURRENT_TIMESTAMP,
    md5(to_utf8(COALESCE(CAST(partkey AS VARCHAR),'') || COALESCE(CAST(suppkey AS VARCHAR),'') || COALESCE(CAST(quantity AS VARCHAR),'') || COALESCE(CAST(extendedprice AS VARCHAR),'') || COALESCE(CAST(discount AS VARCHAR),'') || COALESCE(CAST(tax AS VARCHAR),'') || COALESCE(linestatus,'') || COALESCE(CAST(shipdate AS VARCHAR),'') || COALESCE(CAST(commitdate AS VARCHAR),'') || COALESCE(CAST(receiptdate AS VARCHAR),''))),
    orderkey, partkey, suppkey, quantity, extendedprice, discount, tax, linestatus, shipdate, commitdate, receiptdate, 'tpch.tiny.lineitem'
FROM tpch.tiny.lineitem
WHERE NOT EXISTS (
    SELECT 1 FROM postgresql.dds.sat_lineitem s WHERE s.lineitem_hk = md5(to_utf8(CAST(orderkey AS VARCHAR) || '-' || CAST(linenumber AS VARCHAR)))
);