# ERP Order Service

Тестовое задание для позиции Python Backend Developer.

## О проекте

Сервис является частью ERP-системы для автоматизации торговли и логистики. Реализует базовую логику управления заказами, номенклатурой и складскими остатками.

### Функциональность

- REST API для управления заказами и товарами
- Добавление товаров в заказ с контролем остатков
- Просмотр информации о заказах и товарах
- SQL-запросы для аналитики

### Технологии

- **FastAPI** — веб-фреймворк
- **SQLAlchemy 2.0** — ORM (асинхронный)
- **asyncpg** — драйвер PostgreSQL
- **PostgreSQL 15** — база данных
- **Docker** — контейнеризация

## Структура проекта

```
erp-order-service/
├── app/
│   ├── api/               # Эндпоинты API
│   │   ├── orders.py      # Работа с заказами
│   │   └── products.py    # Работа с товарами
│   ├── models.py          # Модели SQLAlchemy
│   ├── schemas.py         # Pydantic схемы
│   ├── db.py              # Подключение к БД
│   └── main.py            # Точка входа
├── init-db/
│   └── 01-full-dump.sql   # Дамп БД (структура + данные)
├── Dockerfile
├── docker-compose.yml
├── requirements.txt
└── README.md
```

## Установка и запуск

### Требования

- Docker (версия 20.10+)
- Docker Compose (или плагин docker compose)

### Клонирование репозитория

```bash
git clone git@github.com:PavelCraft/erp-order-service.git
cd erp-order-service
```

### Запуск одной командой

```bash
docker compose up --build
```

После запуска:
- API доступен: [http://localhost:8000](http://localhost:8000)
- Swagger документация: [http://localhost:8000/docs](http://localhost:8000/docs)

### Остановка

```bash
docker compose down
```

### Полная очистка (удалить все данные)

```bash
docker compose down -v
```

## API Эндпоинты

### Товары

| Метод | Эндпоинт | Описание |
|-------|----------|----------|
| GET | `/products` | Список всех товаров с остатками |
| GET | `/products/{id}` | Информация о конкретном товаре |

### Заказы

| Метод | Эндпоинт | Описание |
|-------|----------|----------|
| POST | `/orders/{id}/items` | Добавить товар в заказ |
| GET | `/orders/{id}` | Получить информацию о заказе |

### Пример запроса

**Добавление товара в заказ:**
```bash
curl -X POST "http://localhost:8000/orders/1/items" \
  -H "Content-Type: application/json" \
  -d '{"product_id": 1, "quantity": 2}'
```

**Ответ:**
```json
{
  "status": "ok",
  "order_id": 1,
  "product_id": 1,
  "quantity": 2,
  "new_stock": 8
}
```

## Схема базы данных

<img src="https://raw.githubusercontent.com/PavelCraft/erp-order-service/dbe878d/images/MyFirstBoard.jpg" width="1200" alt="Схема БД">

### Сущности

| Таблица | Описание |
|---------|----------|
| `categories` | Категории товаров (иерархическая структура) |
| `products` | Товары (номенклатура) |
| `clients` | Клиенты |
| `orders` | Заказы |
| `order_items` | Позиции заказа |

### Связи

- `products` → `categories`: многие к одному
- `orders` → `clients`: многие к одному
- `order_items` → `orders`: многие к одному
- `order_items` → `products`: многие к одному
- `categories` → `categories` (self-reference): один ко многим (parent_id)

## SQL-запросы (пункт 2 задания)

### 2.1. Сумма заказов по клиентам

```sql
SELECT 
    c.name AS client_name,
    SUM(oi.quantity * oi.price_at_moment) AS total_amount
FROM clients AS c
JOIN orders AS o ON o.client_id = c.id
JOIN order_items AS oi ON oi.order_id = o.id
GROUP BY c.id, c.name
ORDER BY total_amount DESC;
```

### 2.2. Количество дочерних категорий 1-го уровня

```sql
SELECT 
    parent.id AS category_id,
    parent.name AS category_name,
    COUNT(child.id) AS children_count
FROM categories AS parent
LEFT JOIN categories AS child 
    ON child.parent_id = parent.id
GROUP BY parent.id, parent.name
ORDER BY parent.id;
```

### 2.3.1. Топ-5 товаров за последний месяц

```sql
WITH RECURSIVE category_tree AS (
    SELECT 
        id,
        name,
        id AS root_category_id,
        name AS root_category_name
    FROM categories
    WHERE parent_id IS NULL
    
    UNION ALL
    
    SELECT 
        c.id,
        c.name,
        ct.root_category_id,
        ct.root_category_name
    FROM categories AS c
    INNER JOIN category_tree AS ct ON c.parent_id = ct.id
),
filtered_orders AS (
    SELECT id
    FROM orders
    WHERE created_at >= DATE_TRUNC('month', CURRENT_DATE)
      AND created_at < DATE_TRUNC('month', CURRENT_DATE) + INTERVAL '1 month'
),
month_orders AS (
    SELECT 
        oi.product_id,
        oi.quantity
    FROM order_items AS oi
    INNER JOIN filtered_orders AS fo ON fo.id = oi.order_id
)
SELECT 
    p.name AS product_name,
    ct.root_category_name AS category_level_1,
    SUM(mo.quantity) AS total_quantity
FROM month_orders AS mo
INNER JOIN products AS p ON p.id = mo.product_id
INNER JOIN category_tree AS ct ON ct.id = p.category_id
GROUP BY p.id, p.name, ct.root_category_name
ORDER BY total_quantity DESC
LIMIT 5;
```

### 2.3.2. Оптимизация запроса

При росте данных (тысячи заказов в день) запрос может столкнуться с проблемами производительности. Возможные оптимизации:

#### Индексы

```sql
CREATE INDEX idx_orders_created_at ON orders(created_at);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_product_id ON order_items(product_id);
CREATE INDEX idx_products_category_id ON products(category_id);
CREATE INDEX idx_categories_parent_id ON categories(parent_id);
```

#### Устранение рекурсивного CTE

Рекурсивный CTE `category_tree` выполняется при каждом запросе, хотя категории меняются редко. Варианты решения:
- **Денормализация:** добавить поле `root_category_id` в таблицу `products`
- **Materialized View:** создать материализованное представление с периодическим обновлением

#### Предагрегация

Создать таблицу `product_sales_daily` с полями `(product_id, sale_date, total_quantity)` и обновлять её при создании заказа. Тогда запрос упростится:

```sql
SELECT ...
FROM product_sales_daily
WHERE sale_date >= DATE_TRUNC('month', CURRENT_DATE)
GROUP BY ...
```

#### Партиционирование

Разбить таблицу `orders` на партиции по дате (например, помесячно). Это позволит:
- Читать только нужные партиции
- Упростить архивацию старых данных
- Уменьшить размер индексов

#### Подход к оптимизации

В текущем тестовом задании данные невелики (единицы заказов), поэтому внедрение указанных оптимизаций избыточно. При реальной эксплуатации с тысячами заказов в день оптимизации следует внедрять по мере роста нагрузки, используя `EXPLAIN ANALYZE` для выявления узких мест и выбора наиболее эффективных решений.


## Контакты

- tg https://t.me/PavelCodeMaster
- email pavelborisov@list.ru
