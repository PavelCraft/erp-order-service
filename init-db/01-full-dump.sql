--
-- PostgreSQL database dump
--

\restrict FuNaB0tqbhXDxM4YB1oVCrBqRBhdlQ6lz6oz6zDyWtTUBQSR2gxAdnArTfwDTzD

-- Dumped from database version 16.13 (Ubuntu 16.13-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.13 (Ubuntu 16.13-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_category_id_fkey;
ALTER TABLE IF EXISTS ONLY public.orders DROP CONSTRAINT IF EXISTS orders_client_id_fkey;
ALTER TABLE IF EXISTS ONLY public.order_items DROP CONSTRAINT IF EXISTS order_items_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.order_items DROP CONSTRAINT IF EXISTS order_items_order_id_fkey;
ALTER TABLE IF EXISTS ONLY public.categories DROP CONSTRAINT IF EXISTS categories_parent_id_fkey;
DROP INDEX IF EXISTS public.idx_products_category;
DROP INDEX IF EXISTS public.idx_orders_created_at;
DROP INDEX IF EXISTS public.idx_orders_client;
DROP INDEX IF EXISTS public.idx_order_items_product;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_pkey;
ALTER TABLE IF EXISTS ONLY public.orders DROP CONSTRAINT IF EXISTS orders_pkey;
ALTER TABLE IF EXISTS ONLY public.order_items DROP CONSTRAINT IF EXISTS order_items_pkey;
ALTER TABLE IF EXISTS ONLY public.clients DROP CONSTRAINT IF EXISTS clients_pkey;
ALTER TABLE IF EXISTS ONLY public.categories DROP CONSTRAINT IF EXISTS categories_pkey;
ALTER TABLE IF EXISTS public.products ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.orders ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.clients ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.categories ALTER COLUMN id DROP DEFAULT;
DROP SEQUENCE IF EXISTS public.products_id_seq;
DROP TABLE IF EXISTS public.products;
DROP SEQUENCE IF EXISTS public.orders_id_seq;
DROP TABLE IF EXISTS public.orders;
DROP TABLE IF EXISTS public.order_items;
DROP SEQUENCE IF EXISTS public.clients_id_seq;
DROP TABLE IF EXISTS public.clients;
DROP SEQUENCE IF EXISTS public.categories_id_seq;
DROP TABLE IF EXISTS public.categories;
-- *not* dropping schema, since initdb creates it
--
-- Name: public; Type: SCHEMA; Schema: -; Owner: erpuser
--

-- *not* creating schema, since initdb creates it


ALTER SCHEMA public OWNER TO erpuser;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: categories; Type: TABLE; Schema: public; Owner: erpuser
--

CREATE TABLE public.categories (
    id integer NOT NULL,
    name text NOT NULL,
    parent_id integer
);


ALTER TABLE public.categories OWNER TO erpuser;

--
-- Name: categories_id_seq; Type: SEQUENCE; Schema: public; Owner: erpuser
--

CREATE SEQUENCE public.categories_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.categories_id_seq OWNER TO erpuser;

--
-- Name: categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: erpuser
--

ALTER SEQUENCE public.categories_id_seq OWNED BY public.categories.id;


--
-- Name: clients; Type: TABLE; Schema: public; Owner: erpuser
--

CREATE TABLE public.clients (
    id integer NOT NULL,
    name text NOT NULL,
    address text
);


ALTER TABLE public.clients OWNER TO erpuser;

--
-- Name: clients_id_seq; Type: SEQUENCE; Schema: public; Owner: erpuser
--

CREATE SEQUENCE public.clients_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.clients_id_seq OWNER TO erpuser;

--
-- Name: clients_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: erpuser
--

ALTER SEQUENCE public.clients_id_seq OWNED BY public.clients.id;


--
-- Name: order_items; Type: TABLE; Schema: public; Owner: erpuser
--

CREATE TABLE public.order_items (
    order_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity integer NOT NULL,
    price_at_moment numeric(10,2) NOT NULL,
    CONSTRAINT order_items_price_at_moment_check CHECK ((price_at_moment >= (0)::numeric)),
    CONSTRAINT order_items_quantity_check CHECK ((quantity > 0))
);


ALTER TABLE public.order_items OWNER TO erpuser;

--
-- Name: orders; Type: TABLE; Schema: public; Owner: erpuser
--

CREATE TABLE public.orders (
    id integer NOT NULL,
    client_id integer NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.orders OWNER TO erpuser;

--
-- Name: orders_id_seq; Type: SEQUENCE; Schema: public; Owner: erpuser
--

CREATE SEQUENCE public.orders_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.orders_id_seq OWNER TO erpuser;

--
-- Name: orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: erpuser
--

ALTER SEQUENCE public.orders_id_seq OWNED BY public.orders.id;


--
-- Name: products; Type: TABLE; Schema: public; Owner: erpuser
--

CREATE TABLE public.products (
    id integer NOT NULL,
    name text NOT NULL,
    price numeric(10,2) NOT NULL,
    stock integer NOT NULL,
    category_id integer,
    CONSTRAINT products_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT products_stock_check CHECK ((stock >= 0))
);


ALTER TABLE public.products OWNER TO erpuser;

--
-- Name: products_id_seq; Type: SEQUENCE; Schema: public; Owner: erpuser
--

CREATE SEQUENCE public.products_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.products_id_seq OWNER TO erpuser;

--
-- Name: products_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: erpuser
--

ALTER SEQUENCE public.products_id_seq OWNED BY public.products.id;


--
-- Name: categories id; Type: DEFAULT; Schema: public; Owner: erpuser
--

ALTER TABLE ONLY public.categories ALTER COLUMN id SET DEFAULT nextval('public.categories_id_seq'::regclass);


--
-- Name: clients id; Type: DEFAULT; Schema: public; Owner: erpuser
--

ALTER TABLE ONLY public.clients ALTER COLUMN id SET DEFAULT nextval('public.clients_id_seq'::regclass);


--
-- Name: orders id; Type: DEFAULT; Schema: public; Owner: erpuser
--

ALTER TABLE ONLY public.orders ALTER COLUMN id SET DEFAULT nextval('public.orders_id_seq'::regclass);


--
-- Name: products id; Type: DEFAULT; Schema: public; Owner: erpuser
--

ALTER TABLE ONLY public.products ALTER COLUMN id SET DEFAULT nextval('public.products_id_seq'::regclass);


--
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: erpuser
--

INSERT INTO public.categories (id, name, parent_id) VALUES (1, 'Electronics', NULL);
INSERT INTO public.categories (id, name, parent_id) VALUES (2, 'Phones', 1);
INSERT INTO public.categories (id, name, parent_id) VALUES (3, 'Laptops', 1);
INSERT INTO public.categories (id, name, parent_id) VALUES (4, 'Clothing', NULL);
INSERT INTO public.categories (id, name, parent_id) VALUES (5, 'Men', 4);
INSERT INTO public.categories (id, name, parent_id) VALUES (6, 'Women', 4);
INSERT INTO public.categories (id, name, parent_id) VALUES (7, 'Smartphones', 1);
INSERT INTO public.categories (id, name, parent_id) VALUES (8, 'Android', 7);
INSERT INTO public.categories (id, name, parent_id) VALUES (9, 'iOS', 7);
INSERT INTO public.categories (id, name, parent_id) VALUES (10, 'Accessories', 1);
INSERT INTO public.categories (id, name, parent_id) VALUES (11, 'Phone Cases', 10);
INSERT INTO public.categories (id, name, parent_id) VALUES (12, 'Screen Protectors', 10);
INSERT INTO public.categories (id, name, parent_id) VALUES (13, 'Tablets', 1);
INSERT INTO public.categories (id, name, parent_id) VALUES (14, 'iPad', 13);
INSERT INTO public.categories (id, name, parent_id) VALUES (15, 'Android Tablets', 13);
INSERT INTO public.categories (id, name, parent_id) VALUES (16, 'Casual', 5);
INSERT INTO public.categories (id, name, parent_id) VALUES (17, 'Formal', 5);
INSERT INTO public.categories (id, name, parent_id) VALUES (18, 'Sport', 5);
INSERT INTO public.categories (id, name, parent_id) VALUES (19, 'Casual', 6);
INSERT INTO public.categories (id, name, parent_id) VALUES (20, 'Formal', 6);


--
-- Data for Name: clients; Type: TABLE DATA; Schema: public; Owner: erpuser
--

INSERT INTO public.clients (id, name, address) VALUES (1, 'Alice', 'New York');
INSERT INTO public.clients (id, name, address) VALUES (2, 'Bob', 'Los Angeles');
INSERT INTO public.clients (id, name, address) VALUES (3, 'Charlie', 'Chicago');
INSERT INTO public.clients (id, name, address) VALUES (4, 'Diana', 'Houston');
INSERT INTO public.clients (id, name, address) VALUES (5, 'Eve', 'Phoenix');
INSERT INTO public.clients (id, name, address) VALUES (6, 'Frank', 'Philadelphia');
INSERT INTO public.clients (id, name, address) VALUES (7, 'Grace', 'San Antonio');


--
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: erpuser
--

INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (1, 1, 1, 1000.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (1, 4, 2, 20.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (2, 2, 1, 900.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (2, 4, 3, 20.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (3, 1, 2, 1000.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (3, 5, 1, 50.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (6, 13, 2, 15.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (6, 16, 1, 120.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (6, 15, 1, 300.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (4, 6, 1, 900.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (4, 12, 2, 30.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (4, 17, 1, 70.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (5, 3, 1, 2500.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (5, 14, 3, 45.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (5, 19, 2, 55.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (7, 1, 2, 1000.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (7, 4, 5, 20.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (7, 18, 1, 150.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (8, 2, 1, 900.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (8, 19, 1, 55.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (9, 1, 3, 1000.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (9, 12, 3, 30.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (9, 4, 2, 20.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (10, 6, 2, 1200.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (10, 7, 1, 1400.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (10, 8, 1, 1300.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (10, 13, 3, 15.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (13, 13, 10, 15.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (14, 1, 2, 1000.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (14, 2, 1, 900.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (14, 4, 10, 20.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (14, 6, 1, 1200.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (15, 12, 5, 30.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (15, 13, 8, 15.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (15, 14, 2, 45.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (16, 6, 2, 1200.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (16, 7, 1, 1400.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (16, 8, 1, 1300.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (17, 19, 5, 55.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (17, 18, 3, 150.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (17, 17, 6, 70.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (17, 4, 8, 20.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (18, 3, 2, 2500.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (18, 10, 1, 1000.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (18, 11, 1, 900.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (19, 1, 4, 1000.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (19, 2, 3, 900.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (19, 4, 6, 20.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (20, 6, 1, 1200.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (20, 13, 4, 15.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (20, 19, 5, 55.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (21, 1, 3, 1000.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (21, 2, 2, 900.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (21, 13, 5, 15.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (22, 10, 1, 1000.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (22, 11, 2, 900.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (22, 12, 4, 30.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (23, 4, 12, 20.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (23, 17, 4, 70.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (23, 19, 6, 55.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (24, 3, 1, 2500.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (24, 6, 2, 1200.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (24, 8, 1, 1300.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (25, 13, 20, 15.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (25, 4, 15, 20.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (25, 12, 10, 30.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (26, 7, 2, 1400.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (26, 9, 1, 800.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (26, 15, 1, 300.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (27, 16, 3, 120.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (27, 19, 4, 55.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (27, 14, 2, 45.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (28, 1, 2, 1000.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (28, 4, 8, 20.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (28, 13, 6, 15.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (28, 18, 1, 150.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (22, 18, 3, 150.00);
INSERT INTO public.order_items (order_id, product_id, quantity, price_at_moment) VALUES (8, 10, 1, 1000.00);


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: erpuser
--

INSERT INTO public.orders (id, client_id, created_at) VALUES (1, 1, '2026-03-21 03:43:16.911514');
INSERT INTO public.orders (id, client_id, created_at) VALUES (2, 1, '2026-03-29 03:43:16.911514');
INSERT INTO public.orders (id, client_id, created_at) VALUES (3, 2, '2026-03-26 03:43:16.911514');
INSERT INTO public.orders (id, client_id, created_at) VALUES (4, 1, '2026-01-05 14:30:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (5, 2, '2026-01-10 11:15:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (6, 3, '2026-01-15 09:45:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (7, 1, '2026-01-20 16:20:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (8, 4, '2026-01-25 13:10:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (9, 3, '2026-02-03 10:00:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (10, 5, '2026-02-08 15:30:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (11, 6, '2026-02-12 12:45:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (12, 2, '2026-02-18 09:15:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (13, 4, '2026-02-22 17:00:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (14, 1, '2026-02-25 14:20:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (15, 2, '2026-03-01 11:00:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (16, 4, '2026-03-05 16:30:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (17, 6, '2026-03-10 10:15:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (18, 3, '2026-03-15 14:45:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (19, 5, '2026-03-20 09:30:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (20, 1, '2026-03-25 13:00:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (21, 3, '2026-04-01 10:30:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (22, 4, '2026-04-03 14:15:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (23, 5, '2026-04-05 09:45:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (24, 6, '2026-04-08 11:20:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (25, 7, '2026-04-10 16:00:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (26, 1, '2026-04-12 13:30:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (27, 2, '2026-04-15 10:00:00');
INSERT INTO public.orders (id, client_id, created_at) VALUES (28, 3, '2026-04-18 15:45:00');


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: erpuser
--

INSERT INTO public.products (id, name, price, stock, category_id) VALUES (1, 'iPhone 15', 1000.00, 10, 2);
INSERT INTO public.products (id, name, price, stock, category_id) VALUES (2, 'Samsung Galaxy S23', 900.00, 15, 2);
INSERT INTO public.products (id, name, price, stock, category_id) VALUES (3, 'MacBook Pro', 2500.00, 5, 3);
INSERT INTO public.products (id, name, price, stock, category_id) VALUES (4, 'T-shirt', 20.00, 100, 5);
INSERT INTO public.products (id, name, price, stock, category_id) VALUES (5, 'Dress', 50.00, 50, 6);
INSERT INTO public.products (id, name, price, stock, category_id) VALUES (6, 'iPhone 15 Pro', 1200.00, 8, 9);
INSERT INTO public.products (id, name, price, stock, category_id) VALUES (7, 'iPhone 15 Pro Max', 1400.00, 5, 9);
INSERT INTO public.products (id, name, price, stock, category_id) VALUES (8, 'Samsung Galaxy S24 Ultra', 1300.00, 7, 8);
INSERT INTO public.products (id, name, price, stock, category_id) VALUES (9, 'Google Pixel 9', 800.00, 12, 8);
INSERT INTO public.products (id, name, price, stock, category_id) VALUES (11, 'Samsung Tab S9', 900.00, 6, 15);
INSERT INTO public.products (id, name, price, stock, category_id) VALUES (12, 'Leather Phone Case', 30.00, 50, 11);
INSERT INTO public.products (id, name, price, stock, category_id) VALUES (13, 'Tempered Glass Protector', 15.00, 200, 12);
INSERT INTO public.products (id, name, price, stock, category_id) VALUES (14, 'Men Casual Shirt', 45.00, 80, 16);
INSERT INTO public.products (id, name, price, stock, category_id) VALUES (15, 'Men Formal Suit', 300.00, 15, 17);
INSERT INTO public.products (id, name, price, stock, category_id) VALUES (16, 'Men Running Shoes', 120.00, 25, 18);
INSERT INTO public.products (id, name, price, stock, category_id) VALUES (17, 'Women Summer Dress', 70.00, 60, 19);
INSERT INTO public.products (id, name, price, stock, category_id) VALUES (19, 'Women Yoga Pants', 55.00, 45, 18);
INSERT INTO public.products (id, name, price, stock, category_id) VALUES (18, 'Women Blazer', 150.00, 27, 20);
INSERT INTO public.products (id, name, price, stock, category_id) VALUES (10, 'iPad Pro 11"', 1000.00, 4, 14);


--
-- Name: categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: erpuser
--

SELECT pg_catalog.setval('public.categories_id_seq', 1, false);


--
-- Name: clients_id_seq; Type: SEQUENCE SET; Schema: public; Owner: erpuser
--

SELECT pg_catalog.setval('public.clients_id_seq', 7, true);


--
-- Name: orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: erpuser
--

SELECT pg_catalog.setval('public.orders_id_seq', 20, true);


--
-- Name: products_id_seq; Type: SEQUENCE SET; Schema: public; Owner: erpuser
--

SELECT pg_catalog.setval('public.products_id_seq', 19, true);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: erpuser
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: clients clients_pkey; Type: CONSTRAINT; Schema: public; Owner: erpuser
--

ALTER TABLE ONLY public.clients
    ADD CONSTRAINT clients_pkey PRIMARY KEY (id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: erpuser
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (order_id, product_id);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: erpuser
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: erpuser
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: idx_order_items_product; Type: INDEX; Schema: public; Owner: erpuser
--

CREATE INDEX idx_order_items_product ON public.order_items USING btree (product_id);


--
-- Name: idx_orders_client; Type: INDEX; Schema: public; Owner: erpuser
--

CREATE INDEX idx_orders_client ON public.orders USING btree (client_id);


--
-- Name: idx_orders_created_at; Type: INDEX; Schema: public; Owner: erpuser
--

CREATE INDEX idx_orders_created_at ON public.orders USING btree (created_at);


--
-- Name: idx_products_category; Type: INDEX; Schema: public; Owner: erpuser
--

CREATE INDEX idx_products_category ON public.products USING btree (category_id);


--
-- Name: categories categories_parent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: erpuser
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES public.categories(id) ON DELETE SET NULL;


--
-- Name: order_items order_items_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: erpuser
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: order_items order_items_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: erpuser
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: orders orders_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: erpuser
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(id);


--
-- Name: products products_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: erpuser
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id);


--
-- PostgreSQL database dump complete
--

\unrestrict FuNaB0tqbhXDxM4YB1oVCrBqRBhdlQ6lz6oz6zDyWtTUBQSR2gxAdnArTfwDTzD

