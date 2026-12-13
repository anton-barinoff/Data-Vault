-------------------------------------------------------------
-- Скрипт 3: Инкрементальная загрузка за день (Daily Load);
-- Описание: Загружает данные из tpch.tiny за указанный день;
-- Параметр: :load_date (например, DATE '1995-08-01').
-------------------------------------------------------------

-- 1. Хаб customer - только клиенты, у которых есть заказы за день
INSERT INTO postgresql.dds.hub_customer
SELECT DISTINCT md5(to_utf8(CAST(c.custkey AS VARCHAR))), c.custkey, CURRENT_TIMESTAMP, 'tpch.tiny.customer'
FROM tpch.tiny.customer c
JOIN tpch.tiny.orders o ON o.custkey = c.custkey
WHERE o.orderdate = DATE :load_date
  AND NOT EXISTS (SELECT 1 FROM postgresql.dds.hub_customer h WHERE h.customer_hk = md5(to_utf8(CAST(c.custkey AS VARCHAR))));

-- 2. Хаб order - заказы за день
INSERT INTO postgresql.dds.hub_order
SELECT md5(to_utf8(CAST(o.orderkey AS VARCHAR))), o.orderkey, CURRENT_TIMESTAMP, 'tpch.tiny.orders'
FROM tpch.tiny.orders o
WHERE o.orderdate = DATE :load_date
  AND NOT EXISTS (SELECT 1 FROM postgresql.dds.hub_order h WHERE h.order_hk = md5(to_utf8(CAST(o.orderkey AS VARCHAR))));

-- 3. Хаб lineitem - позиции заказов за день
INSERT INTO postgresql.dds.hub_lineitem
SELECT md5(to_utf8(CAST(l.orderkey AS VARCHAR) || '-' || CAST(l.linenumber AS VARCHAR))), l.orderkey, l.linenumber, CURRENT_TIMESTAMP, 'tpch.tiny.lineitem'
FROM tpch.tiny.lineitem l
JOIN tpch.tiny.orders o ON o.orderkey = l.orderkey
WHERE o.orderdate = DATE :load_date
  AND NOT EXISTS (SELECT 1 FROM postgresql.dds.hub_lineitem h WHERE h.lineitem_hk = md5(to_utf8(CAST(l.orderkey AS VARCHAR) || '-' || CAST(l.linenumber AS VARCHAR))));

-- 4. Линк order -> customer
INSERT INTO postgresql.dds.link_order_customer
SELECT md5(to_utf8(CAST(o.orderkey AS VARCHAR) || '-' || CAST(o.custkey AS VARCHAR))), md5(to_utf8(CAST(o.orderkey AS VARCHAR))), md5(to_utf8(CAST(o.custkey AS VARCHAR))), CURRENT_TIMESTAMP, 'tpch.tiny.orders'
FROM tpch.tiny.orders o
WHERE o.orderdate = DATE :load_date
  AND NOT EXISTS (SELECT 1 FROM postgresql.dds.link_order_customer l WHERE l.link_order_customer_hk = md5(to_utf8(CAST(o.orderkey AS VARCHAR) || '-' || CAST(o.custkey AS VARCHAR))));

-- 5. Линк lineitem -> order
INSERT INTO postgresql.dds.link_lineitem_order
SELECT md5(to_utf8(CAST(l.orderkey AS VARCHAR) || '-' || CAST(l.linenumber AS VARCHAR))), md5(to_utf8(CAST(l.orderkey AS VARCHAR) || '-' || CAST(l.linenumber AS VARCHAR))), md5(to_utf8(CAST(l.orderkey AS VARCHAR))), CURRENT_TIMESTAMP, 'tpch.tiny.lineitem'
FROM tpch.tiny.lineitem l
JOIN tpch.tiny.orders o ON o.orderkey = l.orderkey
WHERE o.orderdate = DATE :load_date
  AND NOT EXISTS (SELECT 1 FROM postgresql.dds.link_lineitem_order lo WHERE lo.link_lineitem_order_hk = md5(to_utf8(CAST(l.orderkey AS VARCHAR) || '-' || CAST(l.linenumber AS VARCHAR))));

-- 6. Сателлит customer - новые версии клиентов за день
INSERT INTO postgresql.dds.sat_customer
SELECT 
    md5(to_utf8(CAST(c.custkey AS VARCHAR))), CURRENT_TIMESTAMP,
    md5(to_utf8(COALESCE(c.name,'') || COALESCE(c.address,'') || COALESCE(CAST(c.nationkey AS VARCHAR),'') || COALESCE(c.phone,'') || COALESCE(CAST(c.acctbal AS VARCHAR),'') || COALESCE(c.mktsegment,''))),
    c.name, c.address, c.nationkey, c.phone, c.acctbal, c.mktsegment, 'tpch.tiny.customer'
FROM tpch.tiny.customer c
JOIN tpch.tiny.orders o ON o.custkey = c.custkey
WHERE o.orderdate = DATE :load_date
  AND NOT EXISTS (SELECT 1 FROM postgresql.dds.sat_customer s WHERE s.customer_hk = md5(to_utf8(CAST(c.custkey AS VARCHAR))));

-- 7. Сателлит order - заказы за день
INSERT INTO postgresql.dds.sat_order
SELECT 
    md5(to_utf8(CAST(o.orderkey AS VARCHAR))), CURRENT_TIMESTAMP,
    md5(to_utf8(COALESCE(CAST(o.custkey AS VARCHAR),'') || COALESCE(o.orderstatus,'') || COALESCE(CAST(o.totalprice AS VARCHAR),'') || COALESCE(CAST(o.orderdate AS VARCHAR),'') || COALESCE(o.orderpriority,'') || COALESCE(o.clerk,'') || COALESCE(CAST(o.shippriority AS VARCHAR),'') || COALESCE(o.comment,''))),
    o.custkey, o.orderstatus, o.totalprice, o.orderdate, o.orderpriority, o.clerk, o.shippriority, o.comment, 'tpch.tiny.orders'
FROM tpch.tiny.orders o
WHERE o.orderdate = DATE :load_date
  AND NOT EXISTS (SELECT 1 FROM postgresql.dds.sat_order s WHERE s.order_hk = md5(to_utf8(CAST(o.orderkey AS VARCHAR))));

-- 8. Сателлит lineitem - позиции заказов за день
INSERT INTO postgresql.dds.sat_lineitem
SELECT 
    md5(to_utf8(CAST(l.orderkey AS VARCHAR) || '-' || CAST(l.linenumber AS VARCHAR))), CURRENT_TIMESTAMP,
    md5(to_utf8(COALESCE(CAST(l.partkey AS VARCHAR),'') || COALESCE(CAST(l.suppkey AS VARCHAR),'') || COALESCE(CAST(l.quantity AS VARCHAR),'') || COALESCE(CAST(l.extendedprice AS VARCHAR),'') || COALESCE(CAST(l.discount AS VARCHAR),'') || COALESCE(CAST(l.tax AS VARCHAR),'') || COALESCE(l.linestatus,'') || COALESCE(CAST(l.shipdate AS VARCHAR),'') || COALESCE(CAST(l.commitdate AS VARCHAR),'') || COALESCE(CAST(l.receiptdate AS VARCHAR),''))),
    l.orderkey, l.partkey, l.suppkey, l.quantity, l.extendedprice, l.discount, l.tax, l.linestatus, l.shipdate, l.commitdate, l.receiptdate, 'tpch.tiny.lineitem'
FROM tpch.tiny.lineitem l
JOIN tpch.tiny.orders o ON o.orderkey = l.orderkey
WHERE o.orderdate = DATE :load_date
  AND NOT EXISTS (SELECT 1 FROM postgresql.dds.sat_lineitem s WHERE s.lineitem_hk = md5(to_utf8(CAST(l.orderkey AS VARCHAR) || '-' || CAST(l.linenumber AS VARCHAR))));