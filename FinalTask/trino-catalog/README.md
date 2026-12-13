# DDS Data Vault (TPC-H tiny) - Инструкция по запуску

Данный репозиторий содержит решение итогового задания по построению слоя DDS (Data Vault) с использованием Trino и PostgreSQL.

## Состав файлов
1. `01_ddl_create_dds.sql` - создание схемы `dds` и таблиц (хабы, линки, сателлиты);
2. `02_initial_load.sql` - первоначальная загрузка всех данных из `tpch.tiny`;
3. `03_incremental_load.sql` - инкрементальная загрузка данных за конкретный день с параметром;
4. `postgresql.properties` - связь с БД;
5. `tpch.properties` - доступ к тестовым данным;
6. `data_model_diagram.png` - логическая модель данных DDS (Data Vault);
7. `README.md`

## Требования
* Docker и Docker Compose / Docker Desktop.
* Клиент для работы с SQL - DBeaver.
* Скачанные образы: `trinodb/trino:latest` и `postgres:16`.

## Разворачивание инфраструктуры

### 1. Создание общей сети Docker
Создание сети для того, чтобы Trino мог обращаться к PostgreSQL по имени контейнера:
```bash
docker network create trino-net
```

### 2. Запуск PostgreSQL
```bash
docker run -d --name postgres --network trino-net -e POSTGRES_PASSWORD=postgres -e POSTGRES_USER=postgres -e POSTGRES_DB=dds_db -p 5432:5432 postgres:16
```

### 3. Запуск Trino
Для монтирования папки с настройками необходимо заменить путь (PATH):
```bash
docker run -d --name trino --network trino-net -p 8080:8080 -v "C:\PATH\trino-catalog:/etc/trino/catalog" trinodb/trino:latest
```

## Выполнение скриптов

### 1. Подключение к Trino через DBeaver 
Host: localhost
Port: 8080
User: admin

### 2. Создание схемы и таблиц 
Выполнение скрипта 01_ddl.sql

### 3. Полная загрузка данных
Выполнение скрипта 02_initial_load.sql

### 4. Инкрементальная загрузка за выбранный день
Выполнение скрипта 03_incremental_load.sql с указанием нужной даты в формате 'yyyy-mm-dd' (например, '1995-08-01')