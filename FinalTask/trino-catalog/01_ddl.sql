------------------------------------------------------------------
/*
 * Скрипт 1: Создание слоя DDS (Data Vault) в PostgreSQL;
 * Задание: Построение DDS по методологии Data Vault (TPC-H tiny);
 * Описание: Создает схему dds и таблицы (хабы, линки, сателлиты).
 */
------------------------------------------------------------------

-- 1. Схема dds
CREATE SCHEMA IF NOT EXISTS postgresql.dds;

-- 2. Создание Хабов
-- Хаб customer - клиенты
CREATE TABLE postgresql.dds.hub_customer (
    customer_hk VARBINARY,
    customer_id BIGINT,
    load_date TIMESTAMP,
    record_source VARCHAR
);

-- Хаб order - заказы за день
CREATE TABLE postgresql.dds.hub_order (
    order_hk VARBINARY,
    order_id BIGINT,
    load_date TIMESTAMP,
    record_source VARCHAR
);

-- Хаб lineitem - позиции заказов
CREATE TABLE postgresql.dds.hub_lineitem (
    lineitem_hk VARBINARY,
    order_id BIGINT,
    line_number INTEGER,
    load_date TIMESTAMP,
    record_source VARCHAR
);

-- 3. Создание Линков
-- Линк order -> customer
CREATE TABLE postgresql.dds.link_order_customer (
    link_order_customer_hk VARBINARY,
    order_hk VARBINARY,
    customer_hk VARBINARY,
    load_date TIMESTAMP,
    record_source VARCHAR
);

-- Линк lineitem -> order
CREATE TABLE postgresql.dds.link_lineitem_order (
    link_lineitem_order_hk VARBINARY,
    lineitem_hk VARBINARY,
    order_hk VARBINARY,
    load_date TIMESTAMP,
    record_source VARCHAR
);

-- 4. Создание Сателлитов
-- Сателлит customer - версии клиентов
CREATE TABLE postgresql.dds.sat_customer (
    customer_hk VARBINARY,
    load_date TIMESTAMP,
    hash_diff VARBINARY,
    customer_name VARCHAR,
    customer_address VARCHAR,
    nation_id BIGINT,
    phone VARCHAR,
    account_balance DECIMAL(12,2),
    market_segment VARCHAR,
    record_source VARCHAR
);

-- Сателлит order - заказы
CREATE TABLE postgresql.dds.sat_order (
    order_hk VARBINARY,
    load_date TIMESTAMP,
    hash_diff VARBINARY,
    customer_id BIGINT,
    order_status VARCHAR,
    total_price DECIMAL(12,2),
    order_date DATE,
    order_priority VARCHAR,
    clerk VARCHAR,
    ship_priority INTEGER,
    comment VARCHAR,
    record_source VARCHAR
);

-- Сателлит lineitem - позиции заказов
CREATE TABLE postgresql.dds.sat_lineitem (
    lineitem_hk VARBINARY,
    load_date TIMESTAMP,
    hash_diff VARBINARY,
    order_id BIGINT,
    part_id BIGINT,
    supplier_id BIGINT,
    quantity DECIMAL(12,2),
    extended_price DECIMAL(12,2),
    discount DECIMAL(12,2),
    tax DECIMAL(12,2),
    line_status VARCHAR,
    ship_date DATE,
    commit_date DATE,
    receipt_date DATE,
    record_source VARCHAR
);