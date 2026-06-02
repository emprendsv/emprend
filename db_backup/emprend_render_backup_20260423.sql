--
-- PostgreSQL database dump
--

\restrict 8a5oS7aSKxaPA60EBw5JJB2DxfCDt4Nqg6FgJBYbJ6SdW41ZsjVuzMq97n0B0DU

-- Dumped from database version 17.9 (Debian 17.9-1.pgdg12+1)
-- Dumped by pg_dump version 17.9 (Homebrew)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: emprend_db_y01w_user
--

-- *not* creating schema, since initdb creates it


ALTER SCHEMA public OWNER TO emprend_db_y01w_user;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: categories; Type: TABLE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE TABLE public.categories (
    category_id integer NOT NULL,
    name text NOT NULL,
    user_id integer,
    is_active boolean DEFAULT true NOT NULL
);


ALTER TABLE public.categories OWNER TO emprend_db_y01w_user;

--
-- Name: categories_category_id_seq; Type: SEQUENCE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE SEQUENCE public.categories_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.categories_category_id_seq OWNER TO emprend_db_y01w_user;

--
-- Name: categories_category_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: emprend_db_y01w_user
--

ALTER SEQUENCE public.categories_category_id_seq OWNED BY public.categories.category_id;


--
-- Name: channels; Type: TABLE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE TABLE public.channels (
    channel_id integer NOT NULL,
    user_id integer NOT NULL,
    name text NOT NULL,
    commission_percent numeric DEFAULT 0,
    commission_fixed numeric DEFAULT 0,
    is_active boolean DEFAULT true,
    is_physical boolean DEFAULT false
);


ALTER TABLE public.channels OWNER TO emprend_db_y01w_user;

--
-- Name: channels_channel_id_seq; Type: SEQUENCE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE SEQUENCE public.channels_channel_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.channels_channel_id_seq OWNER TO emprend_db_y01w_user;

--
-- Name: channels_channel_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: emprend_db_y01w_user
--

ALTER SEQUENCE public.channels_channel_id_seq OWNED BY public.channels.channel_id;


--
-- Name: clients; Type: TABLE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE TABLE public.clients (
    client_id integer NOT NULL,
    user_id integer NOT NULL,
    name text NOT NULL,
    phone text,
    email text,
    instagram_user text,
    notes text,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.clients OWNER TO emprend_db_y01w_user;

--
-- Name: clients_client_id_seq; Type: SEQUENCE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE SEQUENCE public.clients_client_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.clients_client_id_seq OWNER TO emprend_db_y01w_user;

--
-- Name: clients_client_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: emprend_db_y01w_user
--

ALTER SEQUENCE public.clients_client_id_seq OWNED BY public.clients.client_id;


--
-- Name: consignment_stock; Type: TABLE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE TABLE public.consignment_stock (
    id integer NOT NULL,
    user_id integer NOT NULL,
    product_id integer NOT NULL,
    channel_id integer NOT NULL,
    quantity integer DEFAULT 0,
    updated_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.consignment_stock OWNER TO emprend_db_y01w_user;

--
-- Name: consignment_stock_id_seq; Type: SEQUENCE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE SEQUENCE public.consignment_stock_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.consignment_stock_id_seq OWNER TO emprend_db_y01w_user;

--
-- Name: consignment_stock_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: emprend_db_y01w_user
--

ALTER SEQUENCE public.consignment_stock_id_seq OWNED BY public.consignment_stock.id;


--
-- Name: expense_categories; Type: TABLE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE TABLE public.expense_categories (
    expense_category_id integer NOT NULL,
    name text NOT NULL,
    user_id integer,
    is_active boolean DEFAULT true NOT NULL
);


ALTER TABLE public.expense_categories OWNER TO emprend_db_y01w_user;

--
-- Name: expense_categories_expense_category_id_seq; Type: SEQUENCE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE SEQUENCE public.expense_categories_expense_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.expense_categories_expense_category_id_seq OWNER TO emprend_db_y01w_user;

--
-- Name: expense_categories_expense_category_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: emprend_db_y01w_user
--

ALTER SEQUENCE public.expense_categories_expense_category_id_seq OWNED BY public.expense_categories.expense_category_id;


--
-- Name: expense_concepts; Type: TABLE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE TABLE public.expense_concepts (
    concept_id integer NOT NULL,
    name text NOT NULL,
    expense_category_id integer,
    user_id integer NOT NULL,
    is_active boolean DEFAULT true NOT NULL
);


ALTER TABLE public.expense_concepts OWNER TO emprend_db_y01w_user;

--
-- Name: expense_concepts_concept_id_seq; Type: SEQUENCE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE SEQUENCE public.expense_concepts_concept_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.expense_concepts_concept_id_seq OWNER TO emprend_db_y01w_user;

--
-- Name: expense_concepts_concept_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: emprend_db_y01w_user
--

ALTER SEQUENCE public.expense_concepts_concept_id_seq OWNED BY public.expense_concepts.concept_id;


--
-- Name: expenses; Type: TABLE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE TABLE public.expenses (
    expense_id integer NOT NULL,
    expense_category_id integer,
    expense_concept_id integer,
    amount numeric(15,6) NOT NULL,
    expense_date timestamp without time zone NOT NULL,
    user_id integer
);


ALTER TABLE public.expenses OWNER TO emprend_db_y01w_user;

--
-- Name: expenses_expense_id_seq; Type: SEQUENCE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE SEQUENCE public.expenses_expense_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.expenses_expense_id_seq OWNER TO emprend_db_y01w_user;

--
-- Name: expenses_expense_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: emprend_db_y01w_user
--

ALTER SEQUENCE public.expenses_expense_id_seq OWNED BY public.expenses.expense_id;


--
-- Name: inventory_losses; Type: TABLE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE TABLE public.inventory_losses (
    loss_id integer NOT NULL,
    user_id integer NOT NULL,
    item_type text NOT NULL,
    item_id integer,
    item_name text,
    reason_id integer,
    quantity numeric NOT NULL,
    unit_cost numeric NOT NULL,
    total_loss numeric NOT NULL,
    loss_date timestamp without time zone DEFAULT now(),
    notes text
);


ALTER TABLE public.inventory_losses OWNER TO emprend_db_y01w_user;

--
-- Name: inventory_losses_loss_id_seq; Type: SEQUENCE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE SEQUENCE public.inventory_losses_loss_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.inventory_losses_loss_id_seq OWNER TO emprend_db_y01w_user;

--
-- Name: inventory_losses_loss_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: emprend_db_y01w_user
--

ALTER SEQUENCE public.inventory_losses_loss_id_seq OWNED BY public.inventory_losses.loss_id;


--
-- Name: login_history; Type: TABLE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE TABLE public.login_history (
    id integer NOT NULL,
    user_id integer NOT NULL,
    login_date timestamp without time zone DEFAULT now()
);


ALTER TABLE public.login_history OWNER TO emprend_db_y01w_user;

--
-- Name: login_history_id_seq; Type: SEQUENCE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE SEQUENCE public.login_history_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.login_history_id_seq OWNER TO emprend_db_y01w_user;

--
-- Name: login_history_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: emprend_db_y01w_user
--

ALTER SEQUENCE public.login_history_id_seq OWNED BY public.login_history.id;


--
-- Name: loss_reasons; Type: TABLE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE TABLE public.loss_reasons (
    reason_id integer NOT NULL,
    user_id integer NOT NULL,
    name text NOT NULL,
    is_active boolean DEFAULT true
);


ALTER TABLE public.loss_reasons OWNER TO emprend_db_y01w_user;

--
-- Name: loss_reasons_reason_id_seq; Type: SEQUENCE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE SEQUENCE public.loss_reasons_reason_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.loss_reasons_reason_id_seq OWNER TO emprend_db_y01w_user;

--
-- Name: loss_reasons_reason_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: emprend_db_y01w_user
--

ALTER SEQUENCE public.loss_reasons_reason_id_seq OWNED BY public.loss_reasons.reason_id;


--
-- Name: material_purchases; Type: TABLE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE TABLE public.material_purchases (
    purchase_id integer NOT NULL,
    material_id integer NOT NULL,
    quantity_purchased numeric(15,6) NOT NULL,
    total_cost numeric(15,6) NOT NULL,
    purchase_date timestamp without time zone NOT NULL,
    supplier text,
    notes text,
    user_id integer NOT NULL,
    supplier_id integer
);


ALTER TABLE public.material_purchases OWNER TO emprend_db_y01w_user;

--
-- Name: material_purchases_purchase_id_seq; Type: SEQUENCE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE SEQUENCE public.material_purchases_purchase_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.material_purchases_purchase_id_seq OWNER TO emprend_db_y01w_user;

--
-- Name: material_purchases_purchase_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: emprend_db_y01w_user
--

ALTER SEQUENCE public.material_purchases_purchase_id_seq OWNED BY public.material_purchases.purchase_id;


--
-- Name: orders; Type: TABLE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE TABLE public.orders (
    order_id integer NOT NULL,
    user_id integer NOT NULL,
    product_id integer NOT NULL,
    customer_name text,
    order_date timestamp without time zone,
    quantity integer,
    extra_charge numeric DEFAULT 0,
    status text DEFAULT 'Pendiente'::text,
    notes text,
    client_id integer,
    channel_id integer,
    payment_method text DEFAULT 'Efectivo'::text,
    cash_received numeric DEFAULT 0
);


ALTER TABLE public.orders OWNER TO emprend_db_y01w_user;

--
-- Name: orders_order_id_seq; Type: SEQUENCE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE SEQUENCE public.orders_order_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.orders_order_id_seq OWNER TO emprend_db_y01w_user;

--
-- Name: orders_order_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: emprend_db_y01w_user
--

ALTER SEQUENCE public.orders_order_id_seq OWNED BY public.orders.order_id;


--
-- Name: product_materials; Type: TABLE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE TABLE public.product_materials (
    product_material_id integer NOT NULL,
    product_id integer NOT NULL,
    material_id integer NOT NULL,
    quantity_used numeric(15,6) NOT NULL,
    user_id integer NOT NULL
);


ALTER TABLE public.product_materials OWNER TO emprend_db_y01w_user;

--
-- Name: product_materials_product_material_id_seq; Type: SEQUENCE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE SEQUENCE public.product_materials_product_material_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.product_materials_product_material_id_seq OWNER TO emprend_db_y01w_user;

--
-- Name: product_materials_product_material_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: emprend_db_y01w_user
--

ALTER SEQUENCE public.product_materials_product_material_id_seq OWNED BY public.product_materials.product_material_id;


--
-- Name: products; Type: TABLE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE TABLE public.products (
    product_id integer NOT NULL,
    name text NOT NULL,
    description text,
    category_id integer,
    price numeric(15,6) DEFAULT 0 NOT NULL,
    cost numeric(15,6) DEFAULT 0 NOT NULL,
    stock integer DEFAULT 0 NOT NULL,
    alert_threshold integer DEFAULT 5 NOT NULL,
    user_id integer,
    is_active boolean DEFAULT true NOT NULL,
    sku text
);


ALTER TABLE public.products OWNER TO emprend_db_y01w_user;

--
-- Name: products_product_id_seq; Type: SEQUENCE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE SEQUENCE public.products_product_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.products_product_id_seq OWNER TO emprend_db_y01w_user;

--
-- Name: products_product_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: emprend_db_y01w_user
--

ALTER SEQUENCE public.products_product_id_seq OWNED BY public.products.product_id;


--
-- Name: raw_materials; Type: TABLE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE TABLE public.raw_materials (
    material_id integer NOT NULL,
    name text NOT NULL,
    unit_measure text NOT NULL,
    current_stock numeric(15,6) DEFAULT 0 NOT NULL,
    average_cost numeric(15,6) DEFAULT 0 NOT NULL,
    alert_threshold numeric(10,3) DEFAULT 0 NOT NULL,
    user_id integer NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    supplier_id integer
);


ALTER TABLE public.raw_materials OWNER TO emprend_db_y01w_user;

--
-- Name: raw_materials_material_id_seq; Type: SEQUENCE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE SEQUENCE public.raw_materials_material_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.raw_materials_material_id_seq OWNER TO emprend_db_y01w_user;

--
-- Name: raw_materials_material_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: emprend_db_y01w_user
--

ALTER SEQUENCE public.raw_materials_material_id_seq OWNED BY public.raw_materials.material_id;


--
-- Name: sales; Type: TABLE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE TABLE public.sales (
    sale_id integer NOT NULL,
    product_id integer,
    quantity integer NOT NULL,
    total_amount numeric(15,6) NOT NULL,
    cogs_total numeric(15,6) DEFAULT 0 NOT NULL,
    sale_date timestamp without time zone NOT NULL,
    user_id integer,
    discount_amount numeric(10,2) DEFAULT 0,
    fee_amount numeric(10,2) DEFAULT 0,
    client_id integer,
    channel_id integer,
    invoice_id text,
    notes text,
    payment_method text DEFAULT 'Efectivo'::text,
    cash_received numeric DEFAULT 0,
    change_returned numeric DEFAULT 0
);


ALTER TABLE public.sales OWNER TO emprend_db_y01w_user;

--
-- Name: sales_sale_id_seq; Type: SEQUENCE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE SEQUENCE public.sales_sale_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.sales_sale_id_seq OWNER TO emprend_db_y01w_user;

--
-- Name: sales_sale_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: emprend_db_y01w_user
--

ALTER SEQUENCE public.sales_sale_id_seq OWNED BY public.sales.sale_id;


--
-- Name: suppliers; Type: TABLE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE TABLE public.suppliers (
    supplier_id integer NOT NULL,
    user_id integer NOT NULL,
    name text NOT NULL,
    contact_name text,
    phone text,
    notes text
);


ALTER TABLE public.suppliers OWNER TO emprend_db_y01w_user;

--
-- Name: suppliers_supplier_id_seq; Type: SEQUENCE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE SEQUENCE public.suppliers_supplier_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.suppliers_supplier_id_seq OWNER TO emprend_db_y01w_user;

--
-- Name: suppliers_supplier_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: emprend_db_y01w_user
--

ALTER SEQUENCE public.suppliers_supplier_id_seq OWNED BY public.suppliers.supplier_id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE TABLE public.users (
    id integer NOT NULL,
    username text NOT NULL,
    password text NOT NULL,
    is_admin boolean DEFAULT false,
    is_blocked boolean DEFAULT false,
    must_change_password boolean DEFAULT true,
    first_login timestamp without time zone,
    last_block_change timestamp without time zone,
    subscription_end_date date,
    display_name text,
    is_test_user boolean DEFAULT false
);


ALTER TABLE public.users OWNER TO emprend_db_y01w_user;

--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: emprend_db_y01w_user
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_id_seq OWNER TO emprend_db_y01w_user;

--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: emprend_db_y01w_user
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: categories category_id; Type: DEFAULT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.categories ALTER COLUMN category_id SET DEFAULT nextval('public.categories_category_id_seq'::regclass);


--
-- Name: channels channel_id; Type: DEFAULT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.channels ALTER COLUMN channel_id SET DEFAULT nextval('public.channels_channel_id_seq'::regclass);


--
-- Name: clients client_id; Type: DEFAULT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.clients ALTER COLUMN client_id SET DEFAULT nextval('public.clients_client_id_seq'::regclass);


--
-- Name: consignment_stock id; Type: DEFAULT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.consignment_stock ALTER COLUMN id SET DEFAULT nextval('public.consignment_stock_id_seq'::regclass);


--
-- Name: expense_categories expense_category_id; Type: DEFAULT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.expense_categories ALTER COLUMN expense_category_id SET DEFAULT nextval('public.expense_categories_expense_category_id_seq'::regclass);


--
-- Name: expense_concepts concept_id; Type: DEFAULT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.expense_concepts ALTER COLUMN concept_id SET DEFAULT nextval('public.expense_concepts_concept_id_seq'::regclass);


--
-- Name: expenses expense_id; Type: DEFAULT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.expenses ALTER COLUMN expense_id SET DEFAULT nextval('public.expenses_expense_id_seq'::regclass);


--
-- Name: inventory_losses loss_id; Type: DEFAULT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.inventory_losses ALTER COLUMN loss_id SET DEFAULT nextval('public.inventory_losses_loss_id_seq'::regclass);


--
-- Name: login_history id; Type: DEFAULT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.login_history ALTER COLUMN id SET DEFAULT nextval('public.login_history_id_seq'::regclass);


--
-- Name: loss_reasons reason_id; Type: DEFAULT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.loss_reasons ALTER COLUMN reason_id SET DEFAULT nextval('public.loss_reasons_reason_id_seq'::regclass);


--
-- Name: material_purchases purchase_id; Type: DEFAULT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.material_purchases ALTER COLUMN purchase_id SET DEFAULT nextval('public.material_purchases_purchase_id_seq'::regclass);


--
-- Name: orders order_id; Type: DEFAULT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.orders ALTER COLUMN order_id SET DEFAULT nextval('public.orders_order_id_seq'::regclass);


--
-- Name: product_materials product_material_id; Type: DEFAULT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.product_materials ALTER COLUMN product_material_id SET DEFAULT nextval('public.product_materials_product_material_id_seq'::regclass);


--
-- Name: products product_id; Type: DEFAULT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.products ALTER COLUMN product_id SET DEFAULT nextval('public.products_product_id_seq'::regclass);


--
-- Name: raw_materials material_id; Type: DEFAULT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.raw_materials ALTER COLUMN material_id SET DEFAULT nextval('public.raw_materials_material_id_seq'::regclass);


--
-- Name: sales sale_id; Type: DEFAULT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.sales ALTER COLUMN sale_id SET DEFAULT nextval('public.sales_sale_id_seq'::regclass);


--
-- Name: suppliers supplier_id; Type: DEFAULT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.suppliers ALTER COLUMN supplier_id SET DEFAULT nextval('public.suppliers_supplier_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: emprend_db_y01w_user
--

COPY public.categories (category_id, name, user_id, is_active) FROM stdin;
1	Salsas	1	t
2	Ejemplo	1	t
9	PROTEIN ICE CREAM	10	t
10	salsas unidad	3	t
11	salsas mayoreo	3	t
16	Ropa	13	t
17	Electronica	13	t
18	Ropas	13	f
19	prueba123	13	f
21	Prueba Categoria	13	f
22	Accesoriosss	13	f
14	Accesorios	13	t
23	prueba borrado	13	f
20	Helaos	13	f
24	pruebasd	13	f
25	nueva prueba	13	f
15	Hogar	13	t
26	ejemplo1	13	t
13	Helados	13	t
30	Camisetas	13	t
31	Salsas	13	t
32	Cinnamon rolls	4	t
34	Tienda1	13	t
35	Tienda 2	13	t
44	Cacao	26	t
45	Skin Care	26	t
36	3 onz	3	f
56	8nz	3	t
58	Skincare	29	t
59	Lentes de Sol	31	t
60		26	t
61	Cuidado personal	29	t
63	Higiene	29	t
64	Cacao Ceremonial	32	t
65	Sistema	36	t
66	postre	26	t
67	Bienestar Integral	37	t
68	Cookie dough	40	t
69	Servicios	39	t
\.


--
-- Data for Name: channels; Type: TABLE DATA; Schema: public; Owner: emprend_db_y01w_user
--

COPY public.channels (channel_id, user_id, name, commission_percent, commission_fixed, is_active, is_physical) FROM stdin;
3	13	Instagram	0.0	0.0	t	f
4	13	Whatsapp	0.0	0.0	t	f
5	13	Mercadito	0.0	0.0	t	f
6	13	Farmers Market	0.0	0.0	t	f
7	13	Local 1	0.0	0.0	t	f
8	13	Local 2	0.0	0.0	t	f
10	13	prueba 89	0.0	0.0	t	f
11	13	prueba26	0.0	0.0	t	f
13	10	instagram	0.0	0.0	t	f
14	3	instagram	0.0	0.0	t	f
15	3	feria	0.0	0.0	t	f
17	10	Farmers market	0.0	0.0	t	f
9	13	Ejemplo 1	0.036000000000000004	0.0	t	f
34	26	Tienda Física	0	0	t	f
35	26	Instagram	0	0	t	f
36	26	WhatsApp	0	0	t	f
37	26	Ferias Orgánicas	0	0	t	f
38	26	Farmers Market	0.0	0.0	t	f
39	26	Farmers market	0.0	0.0	t	f
64	10	Legion	0.0	0.0	t	f
65	3	Soya Nutribar	0.43	0.0	f	t
66	29	Yektunal	0.0	0.0	t	t
67	29	NaoMarket	0.0	12.0	t	t
68	29	Yaguah	0.0	0.0	t	t
69	29	Fresh Tienda Ecologica SM	0.0	0.0	t	t
70	29	Glass Mountain	0.0	0.0	t	f
75	13	Tienda 1	0.0	0.0	t	t
76	13	Tienda 2	0.0	0.0	t	t
79	26	insta	0.0	0.0	t	f
82	31	Instagram	0.0	0.0	t	f
83	31	Referido	0.0	0.0	t	f
84	31	Evento	0.0	0.0	t	f
85	31	Influencer	0.0	0.0	t	f
86	31	Regalado	0.0	0.0	t	f
87	31	Tiktok	0.0	0.0	t	f
88	31	Facebook	0.0	0.0	t	f
89	29	Bodega principal	0.0	0.0	t	f
80	26	Gasolinera	0	0	t	t
78	26	Tienda Bienestar	0	0	t	t
71	26	TuMarket	0.25	5	t	t
90	3	Yo	0.0	0.0	t	f
91	3	Base de cliente 	0.0	0.0	t	f
98	29	Comiendo Verde	0.0	0.0	t	f
99	29	Bitcoin Market	0.0	0.0	t	f
100	32	Comiendo Verde 22 febrero	0.0	0.0	t	f
101	36	X	0.0	0.0	t	f
102	37	Instagram	0.0	0.0	t	f
103	37	Contacto por Web	0.0	0.0	t	f
104	37	Feria	0.0	0.0	t	f
105	13	instagram Purbea	0.0	0.0	t	f
106	13	instagram Purbea	0.0	0.0	t	f
107	40	Instagram	0.0	0.0	t	f
108	40	Farmers Market	0.0	0.0	t	f
\.


--
-- Data for Name: clients; Type: TABLE DATA; Schema: public; Owner: emprend_db_y01w_user
--

COPY public.clients (client_id, user_id, name, phone, email, instagram_user, notes, created_at) FROM stdin;
4	13	Daniel					2025-11-24 00:08:44.053847
5	13	Andres					2025-11-24 00:08:57.439267
6	13	Laura					2025-11-24 00:09:05.406787
7	13	Rodrigo					2025-11-24 00:09:13.674062
8	13	Alejandra					2025-11-24 00:09:30.376556
9	13	Carlos					2025-11-24 00:09:40.241719
10	13	ejemplo 1					2025-11-26 01:30:20.943871
11	13	prueba 89				Creado desde venta rápida	2025-11-26 04:23:21.323495
12	13	prueba26					2025-11-26 19:15:38.964302
13	13	Diego					2025-12-02 22:08:37.411623
15	3	mama beto				Creado desde Pedidos	2025-12-17 03:20:29.044886
16	3	deniel				Creado desde Pedidos	2025-12-17 03:22:23.226512
17	3	Daniel 				Creado desde Pedidos	2025-12-17 03:43:18.584066
18	3	Tio Fer GM				Creado desde Pedidos	2025-12-18 20:11:52.103685
19	3	Angelica amiga mama				Creado desde Pedidos	2025-12-19 20:15:31.996351
20	3	Camila mayorga				Creado desde Pedidos	2025-12-20 16:12:15.777728
21	3	Sofi Martinez				Creado desde Pedidos	2026-01-11 18:16:50.896615
38	26	Juan Pérez	\N	\N	\N	\N	2026-01-22 00:17:58.379215
39	26	Ana Martínez	\N	\N	\N	\N	2026-01-22 00:17:58.379215
40	26	Eco-Market San Benito	\N	\N	\N	\N	2026-01-22 00:17:58.379215
41	26	María López	\N	\N	\N	\N	2026-01-22 00:17:58.379215
42	26	Cliente Final	\N	\N	\N	\N	2026-01-22 00:17:58.379215
53	3	Andre Hawener				Creado desde Pedidos	2026-01-27 03:32:48.481099
54	3	natalia Zablah				Creado desde Pedidos	2026-01-28 19:15:45.031647
55	3	Nuria Rauda				Creado desde Pedidos	2026-01-28 22:40:44.748477
60	3	Sebastian Avilez				Creado desde Pedidos	2026-01-31 18:33:14.795188
61	3	Vera Mejia				Creado desde Pedidos	2026-01-31 19:09:40.201322
63	26	jime q				Creado desde venta rápida	2026-02-06 16:26:02.98228
64	3	Jaime Castaños				Creado desde Pedidos	2026-02-10 21:48:05.198119
65	31	Sofi Estrada				Creado desde Pedidos	2026-02-11 04:07:11.884981
66	31	Gustavo Chacon				Creado desde Pedidos	2026-02-12 13:13:30.631958
67	3	Diego Safie				Creado desde Pedidos	2026-02-12 20:20:48.386208
68	26	Martín 				Creado desde Pedidos	2026-02-14 23:19:37.843551
69	3	Martín Serpas				Creado desde Pedidos	2026-02-15 15:02:00.814126
70	31	Gabriela Estrada				Creado desde Pedidos	2026-02-17 05:03:36.164948
75	31	Montse				Creado desde Pedidos	2026-02-19 00:07:41.686202
76	31	Florence Buitrago				Creado desde venta rápida	2026-02-22 02:21:56.781538
77	31	Ana Melendez				Creado desde venta rápida	2026-02-22 02:23:24.685578
78	31	Monica Rubio				Creado desde Pedidos	2026-02-22 02:24:42.846274
79	31	Ada bonet					2026-02-22 16:10:12.289315
80	31	Emma Estrada 				Creado desde Pedidos	2026-02-23 12:36:33.984491
81	3	Xime Santamaria				Creado desde Pedidos	2026-02-24 00:29:55.011887
82	3	Tanini Payandeh				Creado desde Pedidos	2026-02-26 16:40:14.504539
83	3	Dani Corado				Creado desde Pedidos	2026-02-26 16:40:39.033437
84	32	Diversos clientes				Creado desde venta rápida	2026-02-26 17:30:58.731587
85	36	Ricardo Vasquez				Creado desde venta rápida	2026-03-05 16:11:42.849852
86	3	daniela Corleto				Creado desde Pedidos	2026-03-10 05:14:33.624232
87	3	Fernando Nuñez				Creado desde Pedidos	2026-03-10 05:20:30.033558
88	3	Kriscia Benitez				Creado desde Pedidos	2026-03-10 05:22:32.016057
89	3	Marvin Sermeño				Creado desde Pedidos	2026-03-10 05:23:35.854918
90	3	Bea W. 				Creado desde Pedidos	2026-03-10 05:24:37.300108
91	3	Concepción Carpio				Creado desde Pedidos	2026-03-10 05:26:24.77794
92	3	Paola Perez				Creado desde Pedidos	2026-03-10 05:27:30.517607
93	31	Andrea Quintanilla				Creado desde Pedidos	2026-03-21 17:59:05.812276
94	31	María José Calvo Guerra				Creado desde Pedidos	2026-03-25 13:32:20.353207
95	31	Karla Renderos de González				Creado desde Pedidos	2026-03-26 20:47:34.259458
96	37	Consumidor Final				Creado desde venta rápida	2026-03-27 00:27:50.362673
97	37	Cami				Creado desde venta rápida	2026-03-27 00:37:01.742201
98	37	Andres				Creado desde venta rápida	2026-03-27 00:39:19.341514
99	10	Cristina Quiros				Creado desde Pedidos	2026-03-27 23:55:06.195706
100	31	Barbara Murillo				Creado desde Pedidos	2026-03-28 16:19:55.355505
101	31	Daniela Salome				Creado desde Pedidos	2026-03-28 23:50:09.645694
102	31	Guillermo Vela				Creado desde Pedidos	2026-03-30 19:35:17.793556
103	31	Rene Alexis Zelaya				Creado desde Pedidos	2026-03-31 20:23:36.111375
104	31	Jackie Ceron				Creado desde Pedidos	2026-04-01 20:33:39.631115
105	31	Marco Miranda				Creado desde Pedidos	2026-04-16 23:20:49.469437
106	31	Fernando Cuenca				Creado desde Pedidos	2026-04-16 23:21:41.225045
107	31	Mau				Creado desde Pedidos	2026-04-17 14:07:35.358147
108	31	Manu				Creado desde Pedidos	2026-04-17 14:07:43.627812
109	31	Xime (yo)				Creado desde Pedidos	2026-04-17 14:08:17.260865
110	40	Karla Garcia			karlagc_29	Creado desde Pedidos	2026-04-20 18:33:25.190742
111	40	Daniela del Cid			dani.delcid		2026-04-20 18:42:40.906337
112	40	Camila Nolasco			camila_nolasco1		2026-04-20 18:43:28.819165
113	40	Gil Palucha			gil.palucha		2026-04-20 18:44:09.873464
114	40	Sebastian Cabrera				Creado desde Pedidos	2026-04-20 19:03:54.274959
115	40	Mya Cascante				Creado desde Pedidos	2026-04-20 19:12:12.769572
116	40	Farmers Market				Creado desde Pedidos	2026-04-20 19:15:26.555062
117	31	Diana Quintanilla				Creado desde Pedidos	2026-04-21 14:06:07.43604
\.


--
-- Data for Name: consignment_stock; Type: TABLE DATA; Schema: public; Owner: emprend_db_y01w_user
--

COPY public.consignment_stock (id, user_id, product_id, channel_id, quantity, updated_at) FROM stdin;
1	13	103	7	30	2026-01-19 15:47:05.408056
3	13	103	3	5	2026-01-19 17:37:32.300989
4	13	103	5	10	2026-01-19 17:37:50.65685
5	13	146	7	0	2026-01-28 02:17:48.295052
2	13	103	6	8	2026-01-19 17:37:23.797197
8	3	17	65	5	2026-02-04 14:17:33.10219
9	26	128	71	48	2026-02-04 22:54:23.936725
10	26	127	71	3	2026-02-05 00:52:26.988787
13	13	103	75	9	2026-02-05 23:31:13.012241
14	13	57	76	4	2026-02-05 23:43:10.047039
16	26	129	78	10	2026-02-05 23:54:07.470128
18	26	128	80	5	2026-02-06 00:38:48.486426
19	26	171	78	1	2026-02-06 16:18:06.562335
21	26	128	78	15	2026-02-14 19:10:30.000945
26	29	173	67	8	2026-03-06 15:21:07.146358
27	29	173	66	3	2026-03-06 15:22:00.305171
\.


--
-- Data for Name: expense_categories; Type: TABLE DATA; Schema: public; Owner: emprend_db_y01w_user
--

COPY public.expense_categories (expense_category_id, name, user_id, is_active) FROM stdin;
5	Marketing	10	f
7	Ingredientes	10	f
8	COGS	10	t
6	Materiales	10	f
9	OPEX	10	t
10	CAPEX	10	t
13	Servicios	13	t
14	Transporte	13	t
15	marketing	3	f
16	materia prima	3	f
19	Ejemploasdf	13	f
20	ejemplos	13	f
24	1eventos	3	f
18	costos	3	f
17	gastos	3	f
25	Evento	3	t
26	Maquinaria	4	t
27	Ingredientes	4	t
28	Empaques	4	t
29	Pruebas	4	t
12	Oficina	13	f
38	Operativos	26	t
39	Marketing y Ventas	26	t
40	Logística	26	t
41	Administrativos	26	t
53	Marketing	29	t
54	Gastos operativos	29	t
55	Envíos Erróneos	31	f
56	Envíos	31	t
57	Eventos	31	t
11	Marketing	13	t
58	Inventada	13	f
62	Markets	29	t
63	importacion contenedor de 20 puesto en puerta	34	f
64	Logistica contenedor de 20	34	t
65	Servidor	36	f
66	Render	36	f
67	Operativo	36	f
68	Operativos	36	f
69	Costo Operativo	36	t
70	Gasto Operativo	36	t
71	Puntos de venta alquiler	29	t
72	servicios contables	3	t
73	Abogada	31	t
74	Marketing	37	t
75	Gasolina	37	t
76	adminstrativo	37	t
77	Envases	40	t
78	Stickers	40	t
79	Stand	40	t
80	Supermercado	40	t
\.


--
-- Data for Name: expense_concepts; Type: TABLE DATA; Schema: public; Owner: emprend_db_y01w_user
--

COPY public.expense_concepts (concept_id, name, expense_category_id, user_id, is_active) FROM stdin;
7	Ingredientes	8	10	t
9	Stickers/ Sleeves	8	10	t
10	Marketing	9	10	t
12	Freezer	10	10	t
13	Caja Chica	10	10	t
14	Hielera ( muestras)	10	10	t
11	Icecream Machine	10	10	t
8	Materiales de Empaque	8	10	t
15	Pauta Instagram	11	13	t
16	Café para Oficina	12	13	t
18	Renta	12	13	t
20	Uber	14	13	t
21	muestras	17	3	t
23	marketing	17	3	t
114	Producción audiovisual	53	29	t
115	Contador	54	29	t
116	Capcut	54	29	t
17	Papeleria	11	13	t
117	Canva	54	29	t
118	Linea telefónica	54	29	t
24	Ejemplo 2	11	13	f
119	Gasolina	54	29	t
29	Ejemplo	\N	13	f
30	Pauta Instagram	\N	13	f
31	Entrada FM	10	10	t
32	Decoración Stand	8	10	t
33	evento	17	3	t
38	Farmes Market	25	3	t
39	Procesador de alimentos	26	4	t
40	Cuchara glaseado + espatula	26	4	t
41	Manga pastelera	26	4	t
42	Cajas (20)	28	4	t
43	Stickers pequeños	28	4	t
44	Stickers grandes	28	4	t
45	Cinnamon rolls	29	4	t
46	Salsas	29	4	t
19	Internet	13	13	f
74	Energía Eléctrica	38	26	t
75	Agua	38	26	t
76	Mantenimiento Molino	38	26	t
77	Internet	38	26	t
78	Publicidad Instagram	39	26	t
79	Diseño de Post	39	26	t
80	Comisión Ferias	39	26	t
81	Gasolina	40	26	t
82	Reparto Domicilio	40	26	t
83	Empaque de Envío	40	26	t
84	Alquiler Local	41	26	t
85	Sueldo Asistente	41	26	t
86	Papelería	41	26	t
120	Erróneo	56	31	t
121	Stand	57	31	t
122	Tarjetitas de descuento	57	31	t
123	Caja de 2 (lote de 25)	28	4	t
124	Luz	13	13	t
133	Comiendo Verde	62	29	t
134	puesto en puerta	64	34	t
135	Render	69	36	t
136	Dominio Web	70	36	t
137	Correo Electronico	70	36	t
138	Alquiler de espacio	71	29	t
22	materia prima	18	3	f
139	contabilidad	72	3	t
140	primer balance	72	3	t
141	Honorarios	73	31	t
142	CNR	73	31	t
143	Google AI	70	36	t
144	Hardware	70	36	t
145	Pautas en Instagram	74	37	t
146	Gasolina	75	37	t
147	salarios	76	37	t
148	Evases y cucharas farmers y roda	77	40	t
149	200 Sticker envases	78	40	t
150	Stand marketplace	79	40	t
151	super farmers market y roda	80	40	t
\.


--
-- Data for Name: expenses; Type: TABLE DATA; Schema: public; Owner: emprend_db_y01w_user
--

COPY public.expenses (expense_id, expense_category_id, expense_concept_id, amount, expense_date, user_id) FROM stdin;
575	\N	38	25.000000	2026-01-11 18:07:26.195538	3
578	\N	32	90.000000	2026-01-18 01:15:29.165763	10
579	\N	10	60.000000	2026-01-18 01:15:43.820504	10
750	\N	74	47.137663	2025-02-19 18:17:53.605635	26
751	\N	75	37.823137	2025-01-31 18:17:53.605635	26
752	\N	76	27.366032	2025-01-31 18:17:53.605635	26
753	\N	77	46.614968	2025-01-28 18:17:53.605635	26
754	\N	78	41.561122	2025-02-15 18:17:53.605635	26
755	\N	79	21.693109	2025-02-16 18:17:53.605635	26
756	\N	80	37.007307	2025-02-16 18:17:53.605635	26
757	\N	81	32.496421	2025-02-19 18:17:53.605635	26
758	\N	82	44.241286	2025-02-11 18:17:53.605635	26
759	\N	83	23.297718	2025-02-20 18:17:53.605635	26
760	\N	84	41.845115	2025-02-13 18:17:53.605635	26
761	\N	85	30.066031	2025-02-06 18:17:53.605635	26
762	\N	86	44.733821	2025-02-02 18:17:53.605635	26
763	\N	74	47.323104	2025-02-28 18:17:53.605635	26
764	\N	75	39.732355	2025-03-20 18:17:53.605635	26
765	\N	76	22.419924	2025-03-04 18:17:53.605635	26
766	\N	77	35.977911	2025-03-02 18:17:53.605635	26
767	\N	78	30.421824	2025-03-06 18:17:53.605635	26
768	\N	79	29.496899	2025-03-16 18:17:53.605635	26
769	\N	80	40.803437	2025-03-10 18:17:53.605635	26
770	\N	81	26.339193	2025-03-13 18:17:53.605635	26
771	\N	82	25.587856	2025-03-11 18:17:53.605635	26
772	\N	83	24.222512	2025-03-03 18:17:53.605635	26
773	\N	84	22.752160	2025-03-05 18:17:53.605635	26
774	\N	85	31.155974	2025-03-08 18:17:53.605635	26
775	\N	86	27.853389	2025-03-15 18:17:53.605635	26
776	\N	74	45.062381	2025-04-19 18:17:53.605635	26
777	\N	75	26.623908	2025-04-16 18:17:53.605635	26
778	\N	76	42.372446	2025-04-12 18:17:53.605635	26
779	\N	77	34.630151	2025-04-15 18:17:53.605635	26
780	\N	78	36.448436	2025-04-09 18:17:53.605635	26
781	\N	79	31.247534	2025-04-21 18:17:53.605635	26
782	\N	80	43.189734	2025-04-03 18:17:53.605635	26
783	\N	81	38.434103	2025-04-04 18:17:53.605635	26
784	\N	82	20.548042	2025-04-14 18:17:53.605635	26
785	\N	83	39.200098	2025-04-12 18:17:53.605635	26
786	\N	84	44.412986	2025-04-03 18:17:53.605635	26
787	\N	85	31.708070	2025-03-29 18:17:53.605635	26
788	\N	86	24.438512	2025-04-08 18:17:53.605635	26
789	\N	74	105.717625	2025-05-22 18:17:53.605635	26
790	\N	75	50.362832	2025-05-14 18:17:53.605635	26
791	\N	76	104.854930	2025-05-16 18:17:53.605635	26
792	\N	77	56.156539	2025-05-20 18:17:53.605635	26
793	\N	78	99.722986	2025-05-21 18:17:53.605635	26
794	\N	79	109.640959	2025-04-27 18:17:53.605635	26
795	\N	80	56.657498	2025-05-24 18:17:53.605635	26
796	\N	81	98.410248	2025-05-21 18:17:53.605635	26
797	\N	82	66.962838	2025-05-11 18:17:53.605635	26
798	\N	83	108.561402	2025-05-20 18:17:53.605635	26
799	\N	84	79.716441	2025-05-04 18:17:53.605635	26
800	\N	85	68.918102	2025-05-24 18:17:53.605635	26
801	\N	86	112.623584	2025-04-27 18:17:53.605635	26
802	\N	74	30.592402	2025-06-13 18:17:53.605635	26
803	\N	75	42.212234	2025-06-04 18:17:53.605635	26
804	\N	76	26.179183	2025-05-30 18:17:53.605635	26
805	\N	77	47.230620	2025-06-22 18:17:53.605635	26
806	\N	78	20.462951	2025-06-23 18:17:53.605635	26
807	\N	79	22.056172	2025-06-09 18:17:53.605635	26
808	\N	80	22.666771	2025-06-19 18:17:53.605635	26
809	\N	81	29.564948	2025-06-15 18:17:53.605635	26
810	\N	82	46.212799	2025-06-03 18:17:53.605635	26
811	\N	83	26.748786	2025-05-28 18:17:53.605635	26
812	\N	84	26.265076	2025-06-18 18:17:53.605635	26
813	\N	85	31.825528	2025-06-08 18:17:53.605635	26
814	\N	86	27.247662	2025-06-09 18:17:53.605635	26
815	\N	74	28.156094	2025-07-23 18:17:53.605635	26
816	\N	75	26.484049	2025-07-03 18:17:53.605635	26
817	\N	76	28.280029	2025-07-12 18:17:53.605635	26
818	\N	77	20.588611	2025-07-21 18:17:53.605635	26
819	\N	78	40.754402	2025-07-03 18:17:53.605635	26
820	\N	79	30.348919	2025-07-07 18:17:53.605635	26
821	\N	80	36.279805	2025-07-21 18:17:53.605635	26
822	\N	81	32.059141	2025-06-28 18:17:53.605635	26
823	\N	82	46.186784	2025-07-10 18:17:53.605635	26
824	\N	83	42.169159	2025-07-11 18:17:53.605635	26
825	\N	84	40.912391	2025-07-14 18:17:53.605635	26
826	\N	85	46.520048	2025-07-06 18:17:53.605635	26
827	\N	86	22.475537	2025-07-07 18:17:53.605635	26
828	\N	74	23.832663	2025-08-17 18:17:53.605635	26
829	\N	75	30.218828	2025-08-04 18:17:53.605635	26
830	\N	76	22.408138	2025-07-27 18:17:53.605635	26
831	\N	77	45.990711	2025-07-27 18:17:53.605635	26
832	\N	78	21.221300	2025-08-04 18:17:53.605635	26
833	\N	79	45.479128	2025-08-22 18:17:53.605635	26
834	\N	80	30.385515	2025-08-06 18:17:53.605635	26
835	\N	81	46.420646	2025-08-07 18:17:53.605635	26
836	\N	82	41.933638	2025-08-14 18:17:53.605635	26
837	\N	83	42.519231	2025-08-21 18:17:53.605635	26
838	\N	84	42.375456	2025-08-02 18:17:53.605635	26
839	\N	85	41.576096	2025-08-06 18:17:53.605635	26
840	\N	86	27.755959	2025-07-31 18:17:53.605635	26
841	\N	74	43.491064	2025-09-10 18:17:53.605635	26
842	\N	75	42.608568	2025-08-28 18:17:53.605635	26
843	\N	76	43.569420	2025-09-11 18:17:53.605635	26
844	\N	77	36.700483	2025-09-14 18:17:53.605635	26
845	\N	78	44.282201	2025-09-16 18:17:53.605635	26
846	\N	79	32.461999	2025-08-26 18:17:53.605635	26
330	\N	20	9.640000	2024-11-23 00:00:00	13
332	\N	19	82.840000	2024-11-25 00:00:00	13
333	\N	16	30.190000	2024-11-25 00:00:00	13
334	\N	20	9.920000	2024-12-02 00:00:00	13
335	\N	15	151.510000	2024-12-02 00:00:00	13
336	\N	17	47.620000	2024-12-03 00:00:00	13
337	\N	20	10.470000	2024-12-08 00:00:00	13
338	\N	20	9.700000	2024-12-15 00:00:00	13
339	\N	20	10.140000	2024-12-22 00:00:00	13
341	\N	15	151.730000	2024-12-26 00:00:00	13
342	\N	20	10.110000	2024-12-30 00:00:00	13
343	\N	19	83.430000	2024-12-30 00:00:00	13
344	\N	16	31.100000	2025-01-05 00:00:00	13
345	\N	20	10.430000	2025-01-05 00:00:00	13
346	\N	20	10.500000	2025-01-13 00:00:00	13
347	\N	20	10.260000	2025-01-20 00:00:00	13
348	\N	16	30.270000	2025-01-25 00:00:00	13
349	\N	20	10.430000	2025-01-26 00:00:00	13
350	\N	15	156.690000	2025-01-27 00:00:00	13
351	\N	19	78.570000	2025-01-29 00:00:00	13
352	\N	17	48.810000	2025-02-01 00:00:00	13
353	\N	20	9.720000	2025-02-02 00:00:00	13
355	\N	20	10.500000	2025-02-10 00:00:00	13
356	\N	20	9.630000	2025-02-16 00:00:00	13
357	\N	20	10.500000	2025-02-23 00:00:00	13
358	\N	18	1161.010000	2025-02-26 00:00:00	13
359	\N	15	149.010000	2025-02-27 00:00:00	13
360	\N	16	29.840000	2025-03-01 00:00:00	13
361	\N	20	10.290000	2025-03-02 00:00:00	13
362	\N	19	83.670000	2025-03-04 00:00:00	13
363	\N	20	10.240000	2025-03-08 00:00:00	13
364	\N	20	10.470000	2025-03-17 00:00:00	13
365	\N	20	9.960000	2025-03-23 00:00:00	13
576	\N	9	125.000000	2026-01-18 01:14:55.617958	10
367	\N	16	31.350000	2025-03-29 00:00:00	13
368	\N	20	9.960000	2025-03-29 00:00:00	13
369	\N	19	82.940000	2025-03-31 00:00:00	13
370	\N	15	147.890000	2025-04-06 00:00:00	13
371	\N	20	10.150000	2025-04-07 00:00:00	13
372	\N	17	49.440000	2025-04-08 00:00:00	13
373	\N	20	9.910000	2025-04-12 00:00:00	13
374	\N	20	9.910000	2025-04-19 00:00:00	13
580	\N	7	150.000000	2026-01-18 01:16:16.03891	10
376	\N	16	31.170000	2025-04-23 00:00:00	13
377	\N	20	9.870000	2025-04-26 00:00:00	13
378	\N	19	79.640000	2025-04-30 00:00:00	13
379	\N	15	147.320000	2025-05-02 00:00:00	13
380	\N	20	10.350000	2025-05-04 00:00:00	13
381	\N	20	9.680000	2025-05-10 00:00:00	13
382	\N	20	9.500000	2025-05-17 00:00:00	13
383	\N	15	157.280000	2025-05-25 00:00:00	13
384	\N	20	9.960000	2025-05-26 00:00:00	13
385	\N	19	82.280000	2025-05-28 00:00:00	13
386	\N	16	30.470000	2025-05-30 00:00:00	13
387	\N	20	9.960000	2025-06-02 00:00:00	13
847	\N	80	22.778783	2025-09-10 18:17:53.605635	26
389	\N	20	10.330000	2025-06-08 00:00:00	13
390	\N	17	47.840000	2025-06-12 00:00:00	13
391	\N	20	10.360000	2025-06-15 00:00:00	13
392	\N	19	78.640000	2025-06-21 00:00:00	13
393	\N	20	10.130000	2025-06-21 00:00:00	13
394	\N	16	28.590000	2025-06-30 00:00:00	13
395	\N	20	9.710000	2025-06-30 00:00:00	13
848	\N	81	32.207770	2025-09-21 18:17:53.605635	26
397	\N	15	145.860000	2025-07-02 00:00:00	13
398	\N	20	9.760000	2025-07-07 00:00:00	13
399	\N	20	10.150000	2025-07-14 00:00:00	13
400	\N	20	9.620000	2025-07-21 00:00:00	13
401	\N	19	80.090000	2025-07-21 00:00:00	13
402	\N	20	9.870000	2025-07-27 00:00:00	13
403	\N	15	142.950000	2025-07-31 00:00:00	13
404	\N	16	31.400000	2025-08-01 00:00:00	13
405	\N	20	10.180000	2025-08-04 00:00:00	13
849	\N	82	43.416070	2025-08-30 18:17:53.605635	26
407	\N	20	10.440000	2025-08-11 00:00:00	13
408	\N	17	51.410000	2025-08-14 00:00:00	13
409	\N	20	10.160000	2025-08-18 00:00:00	13
410	\N	15	149.440000	2025-08-22 00:00:00	13
411	\N	19	78.040000	2025-08-23 00:00:00	13
412	\N	20	10.190000	2025-08-23 00:00:00	13
850	\N	83	39.862412	2025-09-15 18:17:53.605635	26
414	\N	16	29.270000	2025-08-27 00:00:00	13
415	\N	20	10.460000	2025-09-01 00:00:00	13
416	\N	20	9.890000	2025-09-06 00:00:00	13
417	\N	20	10.450000	2025-09-13 00:00:00	13
418	\N	16	30.450000	2025-09-19 00:00:00	13
419	\N	20	10.420000	2025-09-21 00:00:00	13
420	\N	15	149.550000	2025-09-26 00:00:00	13
421	\N	17	48.180000	2025-09-27 00:00:00	13
422	\N	20	10.160000	2025-09-29 00:00:00	13
423	\N	19	81.110000	2025-10-03 00:00:00	13
424	\N	18	1213.340000	2025-10-03 00:00:00	13
425	\N	20	9.790000	2025-10-06 00:00:00	13
426	\N	20	10.120000	2025-10-12 00:00:00	13
427	\N	20	10.460000	2025-10-19 00:00:00	13
428	\N	16	29.470000	2025-10-23 00:00:00	13
429	\N	20	10.300000	2025-10-26 00:00:00	13
851	\N	84	37.622476	2025-09-02 18:17:53.605635	26
431	\N	19	77.840000	2025-11-01 00:00:00	13
432	\N	15	154.010000	2025-11-02 00:00:00	13
433	\N	20	9.960000	2025-11-03 00:00:00	13
434	\N	20	10.280000	2025-11-10 00:00:00	13
435	\N	20	9.650000	2025-11-16 00:00:00	13
852	\N	85	40.099106	2025-09-01 18:17:53.605635	26
853	\N	86	38.109275	2025-09-11 18:17:53.605635	26
439	\N	19	30.000000	2025-11-25 21:50:22.335894	13
440	\N	20	9.640000	2024-11-23 00:00:00	13
441	\N	18	1155.990000	2024-11-24 00:00:00	13
442	\N	19	82.840000	2024-11-25 00:00:00	13
443	\N	16	30.190000	2024-11-25 00:00:00	13
444	\N	20	9.920000	2024-12-02 00:00:00	13
445	\N	15	151.510000	2024-12-02 00:00:00	13
446	\N	17	47.620000	2024-12-03 00:00:00	13
447	\N	20	10.470000	2024-12-08 00:00:00	13
448	\N	20	9.700000	2024-12-15 00:00:00	13
449	\N	20	10.140000	2024-12-22 00:00:00	13
450	\N	18	1177.490000	2024-12-23 00:00:00	13
451	\N	15	151.730000	2024-12-26 00:00:00	13
452	\N	20	10.110000	2024-12-30 00:00:00	13
453	\N	19	83.430000	2024-12-30 00:00:00	13
454	\N	16	31.100000	2025-01-05 00:00:00	13
455	\N	20	10.430000	2025-01-05 00:00:00	13
456	\N	20	10.500000	2025-01-13 00:00:00	13
457	\N	20	10.260000	2025-01-20 00:00:00	13
458	\N	16	30.270000	2025-01-25 00:00:00	13
459	\N	20	10.430000	2025-01-26 00:00:00	13
460	\N	15	156.690000	2025-01-27 00:00:00	13
461	\N	19	78.570000	2025-01-29 00:00:00	13
462	\N	17	48.810000	2025-02-01 00:00:00	13
463	\N	20	9.720000	2025-02-02 00:00:00	13
464	\N	18	1200.900000	2025-02-04 00:00:00	13
465	\N	20	10.500000	2025-02-10 00:00:00	13
466	\N	20	9.630000	2025-02-16 00:00:00	13
467	\N	20	10.500000	2025-02-23 00:00:00	13
468	\N	18	1161.010000	2025-02-26 00:00:00	13
469	\N	15	149.010000	2025-02-27 00:00:00	13
470	\N	16	29.840000	2025-03-01 00:00:00	13
471	\N	20	10.290000	2025-03-02 00:00:00	13
472	\N	19	83.670000	2025-03-04 00:00:00	13
473	\N	20	10.240000	2025-03-08 00:00:00	13
474	\N	20	10.470000	2025-03-17 00:00:00	13
475	\N	20	9.960000	2025-03-23 00:00:00	13
476	\N	18	1241.700000	2025-03-28 00:00:00	13
477	\N	16	31.350000	2025-03-29 00:00:00	13
478	\N	20	9.960000	2025-03-29 00:00:00	13
479	\N	19	82.940000	2025-03-31 00:00:00	13
480	\N	15	147.890000	2025-04-06 00:00:00	13
481	\N	20	10.150000	2025-04-07 00:00:00	13
482	\N	17	49.440000	2025-04-08 00:00:00	13
483	\N	20	9.910000	2025-04-12 00:00:00	13
484	\N	20	9.910000	2025-04-19 00:00:00	13
485	\N	18	1208.200000	2025-04-22 00:00:00	13
486	\N	16	31.170000	2025-04-23 00:00:00	13
487	\N	20	9.870000	2025-04-26 00:00:00	13
488	\N	19	79.640000	2025-04-30 00:00:00	13
489	\N	15	147.320000	2025-05-02 00:00:00	13
490	\N	20	10.350000	2025-05-04 00:00:00	13
491	\N	20	9.680000	2025-05-10 00:00:00	13
492	\N	20	9.500000	2025-05-17 00:00:00	13
493	\N	15	157.280000	2025-05-25 00:00:00	13
494	\N	20	9.960000	2025-05-26 00:00:00	13
495	\N	19	82.280000	2025-05-28 00:00:00	13
496	\N	16	30.470000	2025-05-30 00:00:00	13
497	\N	20	9.960000	2025-06-02 00:00:00	13
498	\N	18	1166.290000	2025-06-05 00:00:00	13
499	\N	20	10.330000	2025-06-08 00:00:00	13
500	\N	17	47.840000	2025-06-12 00:00:00	13
501	\N	20	10.360000	2025-06-15 00:00:00	13
502	\N	19	78.640000	2025-06-21 00:00:00	13
503	\N	20	10.130000	2025-06-21 00:00:00	13
504	\N	16	28.590000	2025-06-30 00:00:00	13
505	\N	20	9.710000	2025-06-30 00:00:00	13
506	\N	18	1219.080000	2025-07-01 00:00:00	13
507	\N	15	145.860000	2025-07-02 00:00:00	13
508	\N	20	9.760000	2025-07-07 00:00:00	13
509	\N	20	10.150000	2025-07-14 00:00:00	13
510	\N	20	9.620000	2025-07-21 00:00:00	13
511	\N	19	80.090000	2025-07-21 00:00:00	13
512	\N	20	9.870000	2025-07-27 00:00:00	13
513	\N	15	142.950000	2025-07-31 00:00:00	13
514	\N	16	31.400000	2025-08-01 00:00:00	13
515	\N	20	10.180000	2025-08-04 00:00:00	13
516	\N	18	1246.280000	2025-08-04 00:00:00	13
517	\N	20	10.440000	2025-08-11 00:00:00	13
518	\N	17	51.410000	2025-08-14 00:00:00	13
519	\N	20	10.160000	2025-08-18 00:00:00	13
520	\N	15	149.440000	2025-08-22 00:00:00	13
521	\N	19	78.040000	2025-08-23 00:00:00	13
522	\N	20	10.190000	2025-08-23 00:00:00	13
523	\N	18	1156.840000	2025-08-23 00:00:00	13
524	\N	16	29.270000	2025-08-27 00:00:00	13
525	\N	20	10.460000	2025-09-01 00:00:00	13
526	\N	20	9.890000	2025-09-06 00:00:00	13
527	\N	20	10.450000	2025-09-13 00:00:00	13
528	\N	16	30.450000	2025-09-19 00:00:00	13
529	\N	20	10.420000	2025-09-21 00:00:00	13
530	\N	15	149.550000	2025-09-26 00:00:00	13
531	\N	17	48.180000	2025-09-27 00:00:00	13
532	\N	20	10.160000	2025-09-29 00:00:00	13
533	\N	19	81.110000	2025-10-03 00:00:00	13
534	\N	18	1213.340000	2025-10-03 00:00:00	13
535	\N	20	9.790000	2025-10-06 00:00:00	13
536	\N	20	10.120000	2025-10-12 00:00:00	13
537	\N	20	10.460000	2025-10-19 00:00:00	13
538	\N	16	29.470000	2025-10-23 00:00:00	13
539	\N	20	10.300000	2025-10-26 00:00:00	13
540	\N	18	1142.860000	2025-10-28 00:00:00	13
541	\N	19	77.840000	2025-11-01 00:00:00	13
542	\N	15	154.010000	2025-11-02 00:00:00	13
543	\N	20	9.960000	2025-11-03 00:00:00	13
544	\N	20	10.280000	2025-11-10 00:00:00	13
545	\N	20	9.650000	2025-11-16 00:00:00	13
546	\N	15	40.000000	2025-11-28 18:53:31.534304	13
547	\N	15	20.000000	2025-11-28 18:58:14.876796	13
548	\N	15	40.000000	2025-11-28 18:58:23.470122	13
550	\N	10	100.000000	2025-12-08 16:38:44.027403	10
551	\N	9	100.000000	2025-12-08 16:39:07.495922	10
552	\N	8	35.000000	2025-12-08 16:39:17.690139	10
549	\N	7	300.000000	2025-12-08 00:00:00	10
553	\N	14	20.000000	2025-12-08 16:55:45.373072	10
554	\N	12	230.000000	2025-12-08 16:55:55.0185	10
555	\N	11	300.000000	2025-12-08 16:56:01.544412	10
556	\N	13	15.000000	2025-12-08 16:56:10.320071	10
557	\N	13	15.000000	2025-12-08 16:56:10.760481	10
558	\N	13	15.000000	2025-12-08 16:56:11.475958	10
559	\N	31	100.000000	2025-12-08 16:56:51.506692	10
577	\N	8	51.000000	2026-01-18 01:15:08.768306	10
561	\N	32	35.000000	2025-12-15 17:50:56.398878	10
562	\N	10	50.000000	2025-12-15 17:51:33.349905	10
581	\N	7	130.000000	2026-01-18 01:17:31.256235	10
854	\N	74	97.133993	2025-10-06 18:17:53.605635	26
855	\N	75	56.998606	2025-09-28 18:17:53.605635	26
856	\N	76	110.322832	2025-09-24 18:17:53.605635	26
567	\N	39	79.800000	2026-01-02 18:13:59.720859	4
568	\N	40	19.900000	2026-01-02 18:14:32.77072	4
569	\N	41	1.500000	2026-01-02 18:15:09.451213	4
570	\N	42	18.290000	2026-01-02 18:17:21.118716	4
571	\N	43	7.960000	2026-01-02 18:17:51.87087	4
572	\N	44	7.500000	2026-01-02 18:18:24.260062	4
573	\N	45	150.000000	2026-01-02 18:19:24.75686	4
574	\N	46	40.000000	2026-01-02 18:19:40.381696	4
857	\N	77	66.347145	2025-10-02 18:17:53.605635	26
858	\N	78	113.404642	2025-10-03 18:17:53.605635	26
859	\N	79	72.296280	2025-10-11 18:17:53.605635	26
860	\N	80	91.260583	2025-10-15 18:17:53.605635	26
861	\N	81	81.255708	2025-09-28 18:17:53.605635	26
862	\N	82	79.131908	2025-10-15 18:17:53.605635	26
863	\N	83	57.556465	2025-10-11 18:17:53.605635	26
864	\N	84	92.234578	2025-10-15 18:17:53.605635	26
865	\N	85	91.823165	2025-09-29 18:17:53.605635	26
866	\N	86	54.519682	2025-10-05 18:17:53.605635	26
867	\N	74	32.649843	2025-10-29 18:17:53.605635	26
868	\N	75	40.682873	2025-10-28 18:17:53.605635	26
869	\N	76	37.632274	2025-11-16 18:17:53.605635	26
870	\N	77	26.478234	2025-11-11 18:17:53.605635	26
871	\N	78	45.805678	2025-10-26 18:17:53.605635	26
872	\N	79	45.148809	2025-11-06 18:17:53.605635	26
873	\N	80	36.011678	2025-10-24 18:17:53.605635	26
874	\N	81	36.857877	2025-11-15 18:17:53.605635	26
875	\N	82	43.921315	2025-11-14 18:17:53.605635	26
876	\N	83	45.049542	2025-11-12 18:17:53.605635	26
877	\N	84	34.764685	2025-11-09 18:17:53.605635	26
878	\N	85	40.139297	2025-11-06 18:17:53.605635	26
879	\N	86	31.470953	2025-11-19 18:17:53.605635	26
880	\N	74	46.905820	2025-12-02 18:17:53.605635	26
881	\N	75	22.338168	2025-12-01 18:17:53.605635	26
882	\N	76	30.593920	2025-12-12 18:17:53.605635	26
883	\N	77	20.900243	2025-12-12 18:17:53.605635	26
884	\N	78	38.994935	2025-12-14 18:17:53.605635	26
885	\N	79	44.080158	2025-11-24 18:17:53.605635	26
886	\N	80	24.846367	2025-12-15 18:17:53.605635	26
887	\N	81	24.481693	2025-12-15 18:17:53.605635	26
888	\N	82	20.714097	2025-12-02 18:17:53.605635	26
889	\N	83	41.516694	2025-12-02 18:17:53.605635	26
890	\N	84	26.362778	2025-11-24 18:17:53.605635	26
891	\N	85	25.488548	2025-12-14 18:17:53.605635	26
892	\N	86	22.339840	2025-12-17 18:17:53.605635	26
893	\N	74	45.553434	2025-12-31 18:17:53.605635	26
894	\N	75	23.880674	2025-12-27 18:17:53.605635	26
895	\N	76	42.006571	2026-01-15 18:17:53.605635	26
896	\N	77	45.153254	2026-01-13 18:17:53.605635	26
897	\N	78	20.353392	2026-01-11 18:17:53.605635	26
898	\N	79	41.162373	2026-01-05 18:17:53.605635	26
899	\N	80	45.121442	2025-12-24 18:17:53.605635	26
900	\N	81	42.979125	2026-01-17 18:17:53.605635	26
901	\N	82	34.222154	2025-12-29 18:17:53.605635	26
902	\N	83	40.320652	2026-01-19 18:17:53.605635	26
903	\N	84	40.678832	2025-12-24 18:17:53.605635	26
904	\N	85	45.055903	2026-01-17 18:17:53.605635	26
905	\N	86	34.696207	2026-01-02 18:17:53.605635	26
1356	\N	78	10.000000	2026-04-17 16:36:04.28357	26
1360	\N	151	104.500000	2026-04-20 18:52:42.61818	40
1357	\N	148	34.790000	2026-04-20 18:47:50.577815	40
1098	\N	38	6.250000	2026-01-28 17:31:38.531324	3
1358	\N	149	15.000000	2026-04-20 18:49:29.796039	40
1200	\N	114	75.000000	2026-02-04 05:08:54.450265	29
1201	\N	115	30.000000	2026-02-04 05:09:57.111036	29
1202	\N	116	13.990000	2026-02-04 05:10:30.302386	29
1203	\N	117	6.590000	2026-02-04 05:11:49.867225	29
1204	\N	118	50.000000	2026-02-04 05:12:19.963323	29
1205	\N	119	30.000000	2026-02-04 15:36:30.934014	29
1206	\N	75	50.000000	2026-02-05 00:49:58.462521	26
1207	\N	80	5.000000	2026-02-05 22:58:36.624322	26
1208	\N	76	44.000000	2026-02-05 23:02:41.188537	26
1209	\N	74	12.000000	2026-02-05 23:55:11.485535	26
1210	\N	81	10.000000	2026-02-05 23:55:23.921549	26
1211	\N	75	90.000000	2026-02-06 02:17:20.445864	26
1212	\N	121	100.000000	2026-02-06 03:41:13.503194	31
1213	\N	122	3.390000	2026-02-06 03:41:50.14128	31
1214	\N	122	2.360000	2026-02-06 03:42:40.712581	31
1215	\N	78	15.000000	2026-02-06 16:19:12.353644	26
1216	\N	123	10.520000	2026-02-11 15:29:05.271579	4
1217	\N	15	10.000000	2024-05-11 00:00:00	13
1218	\N	15	101.000000	2024-05-12 00:00:00	13
1219	\N	124	45.000000	2024-10-10 00:00:00	13
1220	\N	15	25.500000	2024-05-10 00:00:00	13
1221	\N	15	15.000000	2024-05-13 00:00:00	13
1222	\N	38	28.260000	2026-02-16 00:45:49.583934	3
1223	\N	15	25.500000	2024-05-10 00:00:00	13
1224	\N	15	15.000000	2024-05-13 00:00:00	13
1225	\N	15	25.500000	2024-05-10 00:00:00	13
1226	\N	15	15.000000	2024-05-13 00:00:00	13
1227	\N	15	25.500000	2024-05-10 00:00:00	13
1228	\N	15	15.000000	2024-05-13 00:00:00	13
1229	\N	120	0.380000	2026-02-17 04:25:26.4203	31
1230	\N	120	0.480000	2026-02-17 04:25:44.635139	31
1231	\N	120	1.980000	2026-02-17 04:25:57.301911	31
1232	\N	120	1.210000	2026-02-17 04:26:12.410424	31
1359	\N	150	55.000000	2026-04-20 18:51:05.902933	40
1330	\N	133	28.300000	2026-02-25 16:43:56.310816	29
1331	\N	134	18662.680000	2026-03-04 02:58:42.668917	34
1334	\N	136	13.000000	2026-03-06 01:13:27.741768	36
1335	\N	137	12.000000	2026-03-06 01:51:57.062075	36
1333	\N	135	31.000000	2026-02-15 00:00:00	36
1332	\N	135	31.000000	2026-01-15 00:00:00	36
1336	\N	138	12.000000	2026-03-06 15:29:33.946851	29
1337	\N	139	395.500000	2026-03-10 05:32:19.237655	3
1338	\N	140	25.000000	2026-03-10 05:32:49.439586	3
1339	\N	75	50.000000	2026-03-18 16:14:58.239038	26
1340	\N	77	25.000000	2026-03-18 16:15:05.453301	26
1341	\N	141	100.000000	2026-03-21 17:50:29.355622	31
1342	\N	142	30.000000	2026-03-21 17:51:40.435722	31
1343	\N	142	40.000000	2026-03-21 17:51:47.542094	31
1344	\N	142	55.000000	2026-03-21 17:51:54.077227	31
1345	\N	120	0.610000	2026-03-25 13:33:36.650212	31
1346	\N	143	20.000000	2026-03-25 15:34:40.656898	36
1347	\N	144	1967.000000	2026-03-25 15:35:28.81749	36
1348	\N	145	300.000000	2026-03-26 23:55:20.49347	37
1349	\N	145	100.000000	2026-03-27 18:14:21.457797	37
1350	\N	7	800.000000	2026-03-27 21:15:35.936477	10
1352	\N	9	180.000000	2026-03-27 21:16:05.382778	10
1351	\N	8	140.000000	2026-03-27 00:00:00	10
1353	\N	10	360.000000	2026-03-27 21:17:50.855383	10
1354	\N	78	10.000000	2026-03-28 17:55:03.925082	26
1355	\N	147	500.000000	2026-04-07 18:27:48.350021	37
\.


--
-- Data for Name: inventory_losses; Type: TABLE DATA; Schema: public; Owner: emprend_db_y01w_user
--

COPY public.inventory_losses (loss_id, user_id, item_type, item_id, item_name, reason_id, quantity, unit_cost, total_loss, loss_date, notes) FROM stdin;
1	13	product	45	Audifonos	1	5.0	10.0	50.0	2025-11-26 03:51:50.701638	
2	13	product	45	Audifonos	2	2.0	10.0	20.0	2025-11-26 04:46:44.463055	
3	13	material	67	asdfad	3	20.0	0.00525	0.10500000000000001	2025-11-26 05:15:29.738313	
4	13	material	64	prueba 2	2	10.0	0.625	6.25	2025-11-26 05:20:29.608031	
5	13	material	64	prueba 2	1	10.0	0.625	6.25	2025-11-26 05:22:05.0513	
6	13	material	69	Prueba26	2	2.0	3.0	6.0	2025-11-29 19:08:44.764738	
14	26	product	128	Hidratante Natural Facial	19	3	2.786525556295071	8.359576668885213	2025-01-26 18:17:53.605635	\N
15	26	product	128	Hidratante Natural Facial	18	3	2.786525556295071	8.359576668885213	2025-04-26 18:17:53.605635	\N
16	26	product	129	Desodorante Natural	17	2	2.8178315511637666	5.635663102327533	2025-07-25 18:17:53.605635	\N
17	26	product	129	Desodorante Natural	18	2	2.8178315511637666	5.635663102327533	2025-09-23 18:17:53.605635	\N
18	26	product	128	Hidratante Natural Facial	19	3	2.786525556295071	8.359576668885213	2025-10-23 18:17:53.605635	\N
33	29	material	301	Aceite de girasol	29	264.0	0.002399	0.633336	2026-02-10 22:52:24.79686	Receta salio mal
34	29	material	300	Aceite de coco	29	115.5	0.01	1.155	2026-02-10 22:53:11.274697	
35	29	material	298	Cera emulsificante	29	85.8	0.011815	1.013727	2026-02-10 22:54:51.475331	
36	29	material	287	Manteca de Karite	29	16.5	0.019	0.3135	2026-02-10 22:55:47.510726	
37	29	material	291	Alcohol cetoestearilico	29	59.4	0.00425	0.25245	2026-02-10 22:56:27.96682	
38	3	material	17	cilantro	33	164.0	0.012005	1.96882	2026-02-18 23:04:00.295849	
39	3	product	90	tomate chiltepe 12nz	38	1.0	0.96109	0.96109	2026-02-18 23:30:18.7324	
40	29	product	172	Lipbalm cacao	42	2.0	0.858953	1.717906	2026-02-25 16:09:10.093245	
41	29	product	173	Pasta dental	40	20.0	1.901809	38.03618	2026-02-25 16:09:29.894683	
42	29	product	172	Lipbalm cacao	42	1.0	0.858953	0.858953	2026-02-25 16:13:47.000045	
43	29	material	298	Cera emulsificante	43	368.0	0.01121	4.12528	2026-02-25 17:34:14.070671	
44	29	material	287	Manteca de Karite	44	84.0	0.017973	1.5097319999999999	2026-02-25 17:53:00.04864	pruebas con recetas
45	29	product	193	Butter Almater	42	2.0	2.645381	5.290762	2026-03-14 00:21:35.409069	
46	29	product	191	Desodorante de magnesio	42	1.0	0.462193	0.462193	2026-03-14 04:47:13.918984	
47	29	product	201	Body butter Serafina	42	1.0	1.690162	1.690162	2026-03-14 04:48:33.687343	
48	29	product	193	Butter Almater	42	2.0	2.645381	5.290762	2026-03-17 03:25:38.105055	
49	29	product	153	Face Butter	43	2.0	1.911829	3.823658	2026-03-27 17:46:21.612169	
50	29	product	153	Face Butter	43	1.0	1.911829	1.911829	2026-03-27 17:47:18.813756	
51	29	product	185	Body butter ambrosia	42	1.0	1.917028	1.917028	2026-04-09 20:05:36.319302	
\.


--
-- Data for Name: login_history; Type: TABLE DATA; Schema: public; Owner: emprend_db_y01w_user
--

COPY public.login_history (id, user_id, login_date) FROM stdin;
\.


--
-- Data for Name: loss_reasons; Type: TABLE DATA; Schema: public; Owner: emprend_db_y01w_user
--

COPY public.loss_reasons (reason_id, user_id, name, is_active) FROM stdin;
1	13	Dañado	t
2	13	Caducado	t
3	13	Perdido	t
4	13	Regalado	t
5	10	Dañado	t
6	10	Caducado	t
7	10	Perdido	t
8	10	Regalado	t
17	26	Dañado	t
18	26	Muestra	t
19	26	Vencido	t
29	29	Receta fallida	t
33	3	vencimiento	t
34	3	Dañado	t
35	3	Caducado	t
36	3	Perdido	t
37	3	Regalado	t
38	3	prueba	t
39	29	Dañado	t
40	29	Caducado	t
41	29	Perdido	t
42	29	Regalado	t
43	29	perdida en receta fallida	t
44	29	Pruebas	t
45	26	Caducado	t
46	26	Perdido	t
47	26	Regalado	t
\.


--
-- Data for Name: material_purchases; Type: TABLE DATA; Schema: public; Owner: emprend_db_y01w_user
--

COPY public.material_purchases (purchase_id, material_id, quantity_purchased, total_cost, purchase_date, supplier, notes, user_id, supplier_id) FROM stdin;
2	19	120.000000	1.690000	2025-11-18 00:00:00	\N	\N	3	\N
3	16	220.000000	2.000000	2025-11-18 00:00:00	\N	\N	3	\N
4	15	5.000000	0.250000	2025-11-18 00:00:00	\N	\N	3	\N
5	15	4.000000	1.000000	2025-11-18 00:00:00	\N	\N	3	\N
6	17	100.000000	1.100000	2025-11-18 00:00:00	\N	\N	3	\N
7	40	7.000000	12.000000	2025-11-18 00:00:00	\N	\N	3	\N
10	23	454.000000	2.140000	2025-11-24 00:00:00	\N	\N	3	\N
11	64	10.000000	5.000000	2025-11-25 19:58:52.080785	\N		13	\N
12	64	10.000000	10.000000	2025-11-25 19:59:04.576004	\N		13	\N
13	69	2.000000	3.000000	2025-11-29 13:09:35.09745	\N	\N	13	\N
15	15	10.000000	5.000000	2025-12-15 13:55:21.364375	\N		3	\N
16	15	10.000000	5.000000	2025-12-15 13:55:22.979638	\N		3	\N
17	13	10000.000000	11.000000	2025-12-15 13:57:00.834296	\N		3	\N
18	56	2550.000000	5.000000	2025-12-15 13:59:20.408066	\N		3	\N
19	40	1.000000	3.000000	2025-12-15 14:02:41.733901	\N		3	\N
20	61	2.000000	1.200000	2025-12-15 14:03:26.618664	\N		3	\N
21	39	50.000000	4.520000	2025-12-15 14:12:22.632863	\N		3	\N
26	57	4.000000	3.000000	2025-12-17 02:20:00.970692	\N		3	6
27	111	10.000000	30.000000	2025-12-16 20:39:58.595271	\N		13	\N
28	112	24.000000	20.000000	2025-12-16 20:40:47.552045	\N		13	\N
29	63	5.000000	5.000000	2025-12-17 04:02:09.613989	\N		13	\N
30	56	2.450000	2.330000	2025-12-23 05:44:04.770806	\N		3	6
31	57	1.550000	1.530000	2025-12-23 05:44:35.672133	\N		3	6
32	117	1.000000	1.690000	2025-12-23 05:44:59.187561	\N		3	\N
33	115	2.070000	4.430000	2025-12-23 05:56:52.087617	\N		3	\N
34	56	1.180000	1.090000	2025-12-23 05:57:11.769708	\N		3	\N
35	17	100.000000	1.090000	2025-12-23 05:57:53.286428	\N		3	\N
36	123	1000.000000	1.010000	2026-01-02 19:08:24.347248	\N		4	9
37	136	400.000000	0.950000	2026-01-02 19:09:51.888637	\N		4	9
38	122	2000.000000	2.020000	2026-01-02 19:11:18.559629	\N		4	9
41	57	3.000000	2.670000	2026-01-09 17:05:35.507064	\N		3	\N
42	12	120.000000	0.630000	2026-01-09 17:06:00.308756	\N		3	\N
43	12	120.000000	0.630000	2026-01-09 17:06:22.814395	\N		3	\N
44	15	7.000000	3.290000	2026-01-09 17:12:53.551978	\N		3	\N
45	119	7500.000000	8.250000	2026-01-11 17:51:25.889378	\N		3	\N
46	57	2.000000	1.980000	2026-01-11 18:14:04.849909	\N		3	\N
47	15	10.000000	4.700000	2026-01-11 18:20:33.08156	\N		3	6
48	57	10.000000	5.340000	2026-01-11 18:22:40.035524	\N		3	6
49	17	100.000000	0.950000	2026-01-11 18:24:14.155721	\N		3	\N
50	56	1.000000	0.850000	2026-01-11 18:25:25.963337	\N		3	\N
51	16	1320.000000	12.000000	2026-01-28 17:33:47.42215	\N		3	6
52	116	2.000000	4.380000	2026-01-28 17:34:47.047114	\N		3	6
53	56	6.450000	4.840000	2026-01-28 17:36:22.602018	\N		3	\N
54	12	120.000000	1.800000	2026-01-28 17:37:05.579416	\N		3	\N
55	140	3785.000000	2.950000	2026-01-28 17:38:16.614773	\N		3	\N
56	26	28.000000	0.980000	2026-01-28 17:40:57.324	\N		3	6
57	18	20.000000	2.490000	2026-01-28 17:42:11.928515	\N		3	\N
58	121	2640.000000	13.950000	2026-01-28 18:33:11.708545	\N		3	\N
59	38	0.500000	0.370000	2026-01-28 18:35:57.612003	\N		3	6
60	38	0.500000	0.370000	2026-01-28 18:36:49.426068	\N		3	\N
61	38	0.500000	0.370000	2026-01-28 18:37:36.419346	\N		3	\N
62	142	3.800000	1.000000	2026-01-28 18:39:29.113098	\N		3	\N
63	120	9100.000000	24.500000	2026-01-28 18:44:24.722233	\N		3	\N
64	33	50.000000	4.520000	2026-01-28 18:47:51.00421	\N		3	\N
65	115	10.330000	22.110000	2026-01-28 18:52:07.827733	\N		3	\N
66	17	500.000000	5.450000	2026-01-28 18:53:48.197152	\N		3	\N
67	87	0.960000	1.680000	2026-01-28 18:55:16.736148	\N		3	6
68	56	8.910000	8.140000	2026-01-28 18:56:55.062525	\N		3	\N
69	57	8.220000	8.140000	2026-01-28 18:59:30.139357	\N		3	\N
70	15	10.000000	4.700000	2026-01-28 19:00:06.939501	\N		3	6
71	34	50.000000	4.520000	2026-01-28 19:09:49.467902	\N		3	\N
72	121	4400.000000	19.000000	2026-01-28 19:13:57.868271	\N		3	\N
73	140	3785.000000	2.950000	2026-01-28 23:47:15.890964	\N		3	\N
74	30	460.000000	0.220000	2026-01-28 23:48:11.838491	\N		3	\N
75	115	1.690000	3.620000	2026-01-31 18:52:11.447404	\N		3	6
76	187	10.000000	100.000000	2026-02-05 00:50:34.825627	\N		26	\N
77	300	1520.000000	1445.000000	2026-02-05 02:22:35.065009	\N		29	42
78	312	20.000000	10.000000	2026-02-06 00:44:24.216966	\N		31	\N
79	184	300.000000	10.000000	2026-02-06 02:11:28.147041	\N		26	\N
80	293	226.300000	18.800000	2026-02-06 14:15:42.547931	\N		29	\N
81	143	10.000000	0.000000	2026-02-06 09:18:09.78735	\N		13	\N
82	112	35.000000	0.000000	2026-02-06 09:19:13.288139	\N		13	\N
83	339	100.000000	0.000000	2026-02-06 09:25:10.017502	\N		13	\N
84	298	500.000000	6.000000	2026-02-06 18:46:29.819779	\N		29	40
85	266	8.000000	3.050000	2026-02-10 21:36:08.706768	\N		3	\N
86	302	454.000000	20.000000	2026-02-10 23:02:37.348699	\N		29	43
87	351	1000.000000	9.500000	2026-02-10 23:06:43.308335	\N		29	40
90	334	83.000000	0.000000	2026-02-11 00:37:59.263171	\N		31	48
91	335	83.000000	0.000000	2026-02-11 00:38:12.499033	\N		31	48
92	327	2.000000	10.500000	2026-02-11 03:37:12.055065	\N		31	48
93	327	2.000000	10.500000	2026-02-11 03:37:47.527579	\N		31	48
94	336	50.000000	11.930000	2026-02-11 03:49:35.396908	\N	No las he comrpado yet	31	49
95	366	10.000000	0.070000	2026-02-13 05:07:00.225814	\N		29	\N
96	366	10.000000	0.070000	2026-02-13 05:07:03.225303	\N		29	\N
97	304	20.000000	10.400000	2026-02-13 05:16:53.232513	\N		29	44
99	117	8.000000	15.000000	2026-02-18 22:34:03.563348	\N		3	\N
100	117	8.000000	15.000000	2026-02-18 22:47:43.901075	\N		3	\N
101	15	10.000000	2.000000	2026-02-18 22:57:59.946261	\N		3	\N
102	56	1130.000000	1.690000	2026-02-18 23:00:52.314919	\N		3	\N
103	17	400.000000	5.000000	2026-02-18 23:02:59.311923	\N		3	57
104	121	2640.000000	9.300000	2026-02-18 23:05:42.467502	\N		3	\N
105	12	240.000000	1.200000	2026-02-18 23:06:41.413758	\N		3	\N
106	26	56.000000	1.580000	2026-02-18 23:07:49.082159	\N		3	\N
107	115	5.000000	10.000000	2026-02-18 23:26:17.80172	\N		3	\N
108	87	1.000000	1.750000	2026-02-18 23:28:52.941844	\N		3	\N
109	57	1.670000	1.220000	2026-02-18 23:32:56.476901	\N		3	\N
110	266	75.000000	25.680000	2026-02-18 23:33:52.782999	\N		3	\N
111	142	19.000000	5.000000	2026-02-18 23:35:46.365638	\N		3	\N
112	120	142.210000	0.160000	2026-02-18 23:38:34.953412	\N		3	\N
113	119	2500.000000	2.750000	2026-02-18 23:40:01.890649	\N		3	\N
114	354	8000.000000	37.500000	2026-02-22 20:07:51.059103	\N		29	\N
115	354	8000.000000	37.500000	2026-02-22 20:08:14.596848	\N		29	\N
116	354	8000.000000	37.500000	2026-02-22 20:08:23.014457	\N		29	\N
117	351	1000.000000	9.500000	2026-02-22 20:11:07.401049	\N		29	\N
118	344	15.000000	3.500000	2026-02-22 20:13:07.05492	\N		29	\N
119	303	40.000000	22.000000	2026-02-22 20:15:27.481	\N		29	\N
120	355	40.000000	6.500000	2026-02-22 20:16:54.645423	\N		29	\N
121	342	20.000000	8.850000	2026-02-22 20:24:00.35906	\N		29	40
122	341	2.000000	0.100000	2026-02-22 20:34:54.579092	\N		29	\N
123	290	55.000000	5.000000	2026-02-23 19:43:29.133938	\N		29	40
124	120	557.140000	1.070000	2026-02-23 22:16:16.842794	\N		3	\N
125	33	5.000000	0.800000	2026-02-23 22:20:48.368658	\N		3	\N
126	344	5.000000	0.900000	2026-02-25 16:33:31.415436	\N		29	41
127	298	500.000000	5.310000	2026-02-25 17:32:11.667306	\N		29	40
128	287	1000.000000	16.810000	2026-02-25 17:37:21.837591	\N		29	40
129	393	2704.000000	31.660000	2026-02-27 22:12:38.145914	\N		32	52
130	393	2704.000000	31.660000	2026-02-27 22:12:43.925517	\N		32	52
131	304	20.000000	9.200000	2026-03-05 19:34:08.446568	\N		29	44
132	303	20.000000	10.800000	2026-03-05 19:34:43.503156	\N		29	44
133	303	20.000000	10.800000	2026-03-05 19:35:00.352731	\N		29	44
134	292	452.000000	0.750000	2026-03-06 17:57:53.459305	\N		29	\N
135	292	452.000000	0.750000	2026-03-06 17:58:00.052199	\N		29	\N
136	355	40.000000	5.000000	2026-03-06 17:59:50.169837	\N		29	45
137	367	72.000000	5.000000	2026-03-06 18:04:08.120453	\N		29	45
138	367	72.000000	5.000000	2026-03-06 18:04:12.303597	\N		29	45
139	351	500.000000	4.420000	2026-03-06 18:28:53.067372	\N		29	40
140	344	8.000000	0.200000	2026-03-06 18:30:41.926769	\N		29	\N
141	295	500.000000	6.190000	2026-03-06 18:31:43.461958	\N		29	40
142	295	500.000000	6.190000	2026-03-06 18:31:48.578885	\N		29	40
143	342	20.000000	7.080000	2026-03-06 18:35:41.053526	\N		29	40
144	397	40.000000	5.000000	2026-03-06 18:39:32.319642	\N		29	40
145	341	70.000000	5.000000	2026-03-06 18:41:26.861034	\N		29	45
146	302	453.000000	24.000000	2026-03-14 17:41:39.634556	\N		29	\N
147	418	1456.000000	2.850000	2026-03-18 15:37:13.090696	\N		26	28
148	317	5.000000	9.800000	2026-03-21 17:10:03.176829	\N	Me vinieron muy grandes los logos y solo 5 de una orden de 10.	31	48
149	317	5.000000	9.800000	2026-03-21 17:10:10.270675	\N	Me vinieron muy grandes los logos y solo 5 de una orden de 10.	31	48
150	317	5.000000	9.800000	2026-03-21 17:23:32.418425	\N	Me vinieron muy grandes los logos y solo 5 de una orden de 10.	31	48
151	326	10.000000	10.480000	2026-03-21 17:25:28.557486	\N		31	48
152	331	10.000000	5.500000	2026-03-21 17:27:43.171208	\N		31	48
153	320	10.000000	10.500000	2026-03-21 17:28:06.654992	\N		31	48
154	337	50.000000	125.000000	2026-03-21 17:47:52.370226	\N		31	48
155	335	50.000000	0.000000	2026-03-21 17:48:51.741134	\N		31	48
156	334	50.000000	0.000000	2026-03-21 17:49:06.249609	\N		31	48
157	336	50.000000	11.930000	2026-03-21 17:54:45.786833	\N	No las he comprado tbh	31	49
158	317	5.000000	0.000000	2026-03-24 04:32:10.129676	\N	Me faltan 5. Estos me los mandaron porque los sin logo me vinieron mal (logo gigante)	31	48
159	331	10.000000	5.500000	2026-03-24 04:33:27.600437	\N		31	48
160	326	10.000000	1.500000	2026-03-24 04:34:56.969562	\N		31	48
161	304	20.000000	9.200000	2026-03-27 17:39:50.55924	\N		29	44
162	303	40.000000	19.600000	2026-03-27 17:40:22.744242	\N		29	44
163	287	1000.000000	16.810000	2026-03-27 17:41:29.015806	\N		29	40
164	295	500.000000	6.190000	2026-03-27 17:41:55.852602	\N		29	40
165	289	500.000000	8.190000	2026-03-27 17:42:30.269944	\N		29	40
166	294	500.000000	6.640000	2026-03-27 17:43:05.034433	\N		29	40
167	410	1000.000000	3.540000	2026-03-27 17:43:45.523205	\N		29	40
168	351	1000.000000	8.410000	2026-03-27 17:44:30.589318	\N		29	40
169	298	500.000000	5.310000	2026-03-27 17:45:02.655074	\N		29	40
170	354	6000.000000	25.000000	2026-03-27 17:58:14.804687	\N		29	\N
171	344	30.000000	8.000000	2026-04-07 05:15:17.3786	\N		29	40
172	365	20.000000	10.620000	2026-04-09 19:47:59.190328	\N		29	40
173	300	1000.000000	11.000000	2026-04-09 19:48:29.165095	\N		29	40
174	298	500.000000	5.310000	2026-04-09 20:16:26.621498	\N		29	\N
175	351	1000.000000	10.000000	2026-04-20 15:25:35.273947	\N		29	\N
176	288	40.000000	3.000000	2026-04-20 15:46:26.717533	\N		29	\N
177	304	8.000000	4.000000	2026-04-20 16:22:46.09591	\N		29	\N
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: emprend_db_y01w_user
--

COPY public.orders (order_id, user_id, product_id, customer_name, order_date, quantity, extra_charge, status, notes, client_id, channel_id, payment_method, cash_received) FROM stdin;
29	13	103	Andres	2026-01-28 02:44:05.929438	1	3.0	Finalizado		\N	\N	Efectivo	0
30	3	88	Nuria Rauda	2026-01-28 22:42:14.480356	2	0.0	Finalizado		\N	\N	Efectivo	0
17	3	80	deniel	2025-12-17 03:22:58.916322	1	0.0	Finalizado	mas picante	\N	\N	Efectivo	0
14	3	80	mama beto	2025-12-15 03:32:14.810916	10	0.0	Finalizado		\N	\N	Efectivo	0
49	26	129	Juan Pérez	2026-02-13 00:00:00	2	0.0	Pendiente		\N	\N	Efectivo	0.0
50	26	129	Cliente Final	2026-02-13 00:00:00	3	0.0	Pendiente		\N	\N	Efectivo	0.0
21	3	80	Angelica amiga mama	2025-12-19 23:49:08.271329	1	2.5	Finalizado	Envío sábado 20 	\N	\N	Efectivo	0
22	3	88	Camila mayorga	2025-12-20 18:15:36.007379	1	2.5	Finalizado		\N	\N	Efectivo	0
23	3	88	Sofi Martinez	2025-12-13 18:16:54.115869	1	2.5	Finalizado		\N	\N	Efectivo	0
51	26	128	María López	2026-02-13 00:00:00	4	0.0	Listo		\N	\N	Efectivo	0.0
52	26	128	María López	2026-02-13 00:00:00	9	0.0	En Proceso		\N	\N	Efectivo	0.0
76	3	145	Bea W. 	2026-03-10 00:00:00	1	2.5	Finalizado		\N	\N	Efectivo	0.0
10	13	45	Andres	2025-11-25 21:57:15.278963	2	0.0	Finalizado		\N	\N	Efectivo	0
53	26	127	Ana Martínez	2026-02-14 00:00:00	2	0.0	Pendiente		\N	\N	Efectivo	0.0
75	3	147	Bea W. 	2026-03-10 00:00:00	1	0.0	En Proceso		\N	\N	Efectivo	0.0
12	13	74		2025-11-28 19:39:32.73191	1	0.0	Finalizado		5	6	Efectivo	0
11	13	45		2025-11-26 13:48:45.99363	1	0.0	Finalizado		11	10	Efectivo	0
33	3	88	Sebastian Avilez	2026-01-31 18:33:36.4953	1	0.0	Finalizado		\N	\N	Efectivo	0
54	26	157	Cliente Final	2026-02-14 00:00:00	2	0.0	Pendiente		\N	\N	Efectivo	0.0
34	3	82	Sebastian Avilez	2026-01-31 18:53:56.426543	3	0.0	Finalizado		\N	\N	Efectivo	0
26	3	107	Andre Hawener	2026-01-27 19:00:54.401603	4	2.5	Listo		\N	\N	Efectivo	0
27	3	82	Andre Hawener	2026-01-27 19:00:42.832286	4	0.0	Finalizado		\N	\N	Efectivo	0
37	26	128	Ana Martínez	2026-02-05 23:15:25.410238	1	3.0	Listo	Envío a san Benito 	\N	\N	Efectivo	0
13	3	82	mama beto	2025-12-15 03:23:23.830473	5	0.0	Finalizado		\N	\N	Efectivo	0
15	3	90	mama beto	2025-12-15 18:18:11.645709	5	0.0	Finalizado		\N	\N	Efectivo	0
38	26	129	Juan Pérez	2026-02-06 00:16:51.73317	1	2.5	Finalizado		\N	\N	Efectivo	0
18	3	82	Tio Fer GM	2025-12-18 18:56:03.795339	2	0.0	Finalizado		\N	\N	Efectivo	0
20	3	82	Angelica amiga mama	2025-12-19 18:15:19.518526	1	0.0	Finalizado	Entrega el sábado 20	\N	\N	Efectivo	0
39	26	127	Ana Martínez	2026-02-06 00:18:47.934303	1	0.0	Pendiente		\N	\N	Efectivo	0
24	26	129	Cliente Final	2026-01-23 14:17:36.016835	2	0.0	Finalizado		\N	\N	Efectivo	0
71	3	144	Kriscia Benitez	2026-03-10 00:00:00	1	0.0	Finalizado		\N	\N	Efectivo	0.0
69	3	144	Fernando Nuñez	2026-03-10 00:00:00	1	0.0	Finalizado		\N	\N	Efectivo	0.0
19	3	90	Angelica amiga mama	2025-12-19 18:15:08.603474	1	0.0	Finalizado	Entrega el sábado 20	\N	\N	Efectivo	0
73	3	116	Marvin Sermeño	2026-03-10 00:00:00	2	0.0	Finalizado		\N	\N	Efectivo	0.0
61	31	177	Monica Rubio	2026-02-22 00:00:00	1	0.0	Listo		\N	\N	Efectivo	0.0
41	13	108	Andres	2026-02-06 11:07:30.333523	1	0.0	Finalizado		\N	\N	Efectivo	0
43	13	70	Carlos	2026-02-06 00:00:00	1	0.0	Finalizado		\N	\N	Efectivo	0.0
42	13	44	Andres	2026-02-06 00:00:00	2	0.0	Finalizado		\N	\N	Efectivo	0.0
44	13	103	Carlos	2026-02-06 00:00:00	3	20.0	Finalizado		\N	\N	Efectivo	0.0
46	3	90	Jaime Castaños	2026-02-10 00:00:00	1	0.0	Finalizado		\N	\N	Efectivo	0.0
45	3	82	Jaime Castaños	2026-02-10 00:00:00	1	2.5	Finalizado		\N	\N	Efectivo	0.0
62	31	167	Emma Estrada 	2026-02-23 00:00:00	1	2.0	Finalizado		\N	\N	Efectivo	0.0
48	31	164	Gustavo Chacon	2026-02-12 00:00:00	1	6.0	Finalizado	No he revisado, el shipping de uber help.	\N	\N	Efectivo	0.0
63	31	177	Ada bonet	2026-02-23 00:00:00	1	0.0	Listo		\N	\N	Efectivo	0.0
77	3	80	Concepción Carpio	2026-03-10 00:00:00	1	0.0	Pendiente		\N	\N	Efectivo	0.0
55	3	80	Diego Safie	2026-02-15 00:00:00	1	0.0	Finalizado		\N	\N	Efectivo	0.0
65	3	116	Sebastian Avilez	2026-02-24 00:00:00	1	0.0	Finalizado		\N	\N	Efectivo	0.0
68	3	82	Dani Corado	2026-02-26 00:00:00	1	0.0	Finalizado		\N	\N	Efectivo	0.0
72	3	116	Kriscia Benitez	2026-03-10 00:00:00	1	2.5	Pendiente		\N	\N	Efectivo	0.0
67	3	145	Dani Corado	2026-02-26 00:00:00	2	0.0	Finalizado		\N	\N	Efectivo	0.0
80	3	116	Paola Perez	2026-03-10 00:00:00	1	2.5	Finalizado		\N	\N	Efectivo	0.0
70	3	116	Fernando Nuñez	2026-03-10 00:00:00	1	0.0	Finalizado		\N	\N	Efectivo	0.0
79	3	144	Paola Perez	2026-03-10 00:00:00	1	0.0	Finalizado		\N	\N	Efectivo	0.0
78	3	144	Concepción Carpio	2026-03-10 00:00:00	1	2.5	Finalizado		\N	\N	Efectivo	0.0
74	3	144	Bea W. 	2026-03-10 00:00:00	1	0.0	Finalizado		\N	\N	Efectivo	0.0
81	31	165	Andrea Quintanilla	2026-03-21 00:00:00	1	1.5	Finalizado		\N	\N	Efectivo	0.0
57	31	167	Gabriela Estrada	2026-02-17 00:00:00	1	4.0	Finalizado		\N	\N	Efectivo	0.0
47	31	177	Sofi Estrada	2026-02-11 00:00:00	1	0.0	Finalizado	No me ha pagado!	\N	\N	Efectivo	0.0
82	31	168	María José Calvo Guerra	2026-03-25 00:00:00	1	2.0	Finalizado		\N	\N	Efectivo	0.0
83	31	183	Karla Renderos de González	2026-03-26 00:00:00	1	2.0	Finalizado		\N	\N	Efectivo	0.0
84	10	13	Cristina Quiros	2026-03-27 00:00:00	1	0.0	Pendiente		\N	\N	Efectivo	0.0
86	31	176	Daniela Salome	2026-03-28 00:00:00	1	0.0	Finalizado		\N	\N	Efectivo	0.0
87	31	181	Guillermo Vela	2026-03-30 00:00:00	1	3.0	Finalizado		\N	\N	Efectivo	0.0
88	31	183	Rene Alexis Zelaya	2026-03-31 00:00:00	1	2.0	Finalizado		\N	\N	Efectivo	0.0
89	31	165	Jackie Ceron	2026-04-01 00:00:00	1	0.0	Finalizado		\N	\N	Efectivo	0.0
90	37	217	Andres	2026-04-07 00:00:00	1	0.0	Finalizado		\N	\N	Efectivo	0.0
91	31	180	Marco Miranda	2026-04-16 00:00:00	1	0.0	Finalizado		\N	\N	Efectivo	0.0
92	31	179	Fernando Cuenca	2026-04-16 00:00:00	1	0.0	Listo		\N	\N	Efectivo	0.0
93	31	181	Manu	2026-04-17 00:00:00	1	0.0	Listo	SE LO PRESTE NO HA DEVUELTO	\N	\N	Efectivo	0.0
94	31	176	Xime (yo)	2026-04-17 00:00:00	1	0.0	Listo		\N	\N	Efectivo	0.0
95	26	202	Ana Martínez	2026-04-17 00:00:00	1	2.5	Listo		\N	\N	Efectivo	0.0
96	40	223	Karla Garcia	2026-04-20 00:00:00	4	0.0	En Proceso	Cookie dough entregado por Cristi	\N	\N	Efectivo	0.0
85	31	177	Barbara Murillo	2026-03-28 00:00:00	2	0.0	Finalizado		\N	\N	Efectivo	0.0
98	40	223	Gil Palucha	2026-04-04 00:00:00	1	0.0	Finalizado	Entregado a Gil	\N	\N	Efectivo	0.0
99	40	223	Mya Cascante	2026-04-21 00:00:00	2	0.0	En Proceso	Entrega en clase de sociologia 	\N	\N	Efectivo	0.0
100	40	223	Daniela del Cid	2026-04-15 00:00:00	1	0.0	Finalizado	Pago de cookie dough entrega en universidad	\N	\N	Efectivo	0.0
101	40	224	Farmers Market	2026-04-12 00:00:00	75	0.0	Finalizado	Pagados a 5 en el farmers market	\N	\N	Efectivo	0.0
102	40	223	Farmers Market	2026-04-12 00:00:00	3	0.0	Finalizado	Los que fueron pagado a 4.50 que fueron 3 	\N	\N	Efectivo	0.0
103	31	166	Diana Quintanilla	2026-04-21 00:00:00	1	7.0	Finalizado		\N	\N	Efectivo	0.0
\.


--
-- Data for Name: product_materials; Type: TABLE DATA; Schema: public; Owner: emprend_db_y01w_user
--

COPY public.product_materials (product_material_id, product_id, material_id, quantity_used, user_id) FROM stdin;
1103	202	413	0.100000	26
3	16	13	142.830000	3
4	17	12	5.000000	3
5	17	13	142.830000	3
6	17	19	52.000000	3
7	17	40	1.000000	3
8	17	31	1.000000	3
9	17	33	1.000000	3
10	17	30	15.000000	3
11	18	12	5.000000	3
12	18	13	142.830000	3
13	18	19	52.000000	3
14	18	40	1.000000	3
15	18	30	15.000000	3
16	18	31	1.000000	3
17	18	33	1.000000	3
18	48	61	6.600000	3
19	48	56	90.000000	3
20	48	17	12.000000	3
21	48	23	180.000000	3
22	48	62	73.200000	3
23	49	63	10.000000	13
24	50	63	10.000000	13
25	59	63	3.000000	13
26	60	63	10.000000	13
1104	202	414	50.000000	26
28	61	65	60.000000	13
1105	202	418	10.000000	26
1106	202	373	1.000000	26
31	63	66	1.000000	13
32	64	66	1.000000	13
33	65	66	1.000000	13
1107	202	184	10.000000	26
40	67	66	1.000000	13
41	69	67	2.000000	13
42	69	66	1.000000	13
43	70	66	1.000000	13
44	71	66	1.000000	13
49	81	67	3.000000	13
50	81	69	10.000000	13
51	83	67	3.000000	13
52	83	64	10.000000	13
277	127	185	1.000000	26
278	127	183	1.000000	26
62	91	101	1.000000	13
63	91	64	3.000000	13
279	127	194	1.000000	26
66	92	64	1.000000	13
67	92	101	1.000000	13
68	92	70	1.000000	13
69	92	71	1.000000	13
280	127	181	10.000000	26
72	93	70	1.000000	13
73	93	101	1.000000	13
511	144	140	47.000000	3
512	144	12	4.400000	3
513	144	115	0.265000	3
514	144	17	8.000000	3
515	144	87	0.019000	3
516	144	30	2.160000	3
517	144	56	0.132000	3
518	144	266	1.000000	3
85	104	112	1.000000	13
86	104	110	5.000000	13
87	104	111	0.500000	13
88	105	63	1.000000	13
89	106	63	1.000000	13
519	144	34	1.000000	3
125	108	143	10.000000	13
577	156	112	1.000000	13
583	128	188	1.000000	26
584	128	190	1.000000	26
585	128	181	1.000000	26
586	128	184	1.000000	26
591	129	190	1.000000	26
592	129	192	1.000000	26
593	129	188	1.000000	26
138	109	143	1.000000	13
139	109	112	1.000000	13
140	109	101	2.000000	13
141	109	146	1.000000	13
142	109	145	2.000000	13
143	109	63	1.000000	13
144	109	64	1.000000	13
145	109	70	1.000000	13
146	109	71	1.000000	13
147	109	110	1.000000	13
148	109	111	1.000000	13
149	110	143	1.000000	13
150	110	112	1.000000	13
151	110	101	1.000000	13
594	129	194	1.000000	26
595	129	187	3.000000	26
596	129	184	1.000000	26
628	161	311	1.000000	31
629	161	334	1.000000	31
630	161	335	1.000000	31
631	161	336	1.000000	31
632	161	316	1.000000	31
633	161	337	1.000000	31
634	161	338	1.000000	31
244	114	142	0.470000	3
245	114	119	660.000000	3
246	114	16	220.000000	3
247	114	140	125.000000	3
248	114	150	0.250000	3
656	165	319	1.000000	31
657	165	311	1.000000	31
658	165	336	1.000000	31
659	165	334	1.000000	31
660	165	335	1.000000	31
661	165	338	1.000000	31
662	165	337	1.000000	31
677	167	321	1.000000	31
678	167	311	1.000000	31
679	167	334	1.000000	31
680	167	335	1.000000	31
681	167	336	1.000000	31
682	167	337	1.000000	31
683	167	338	1.000000	31
691	168	322	1.000000	31
692	168	334	1.000000	31
693	168	335	1.000000	31
694	168	311	1.000000	31
695	168	338	1.000000	31
696	168	337	1.000000	31
697	168	336	1.000000	31
705	170	324	1.000000	31
706	170	311	1.000000	31
707	170	334	1.000000	31
708	170	335	1.000000	31
709	170	338	1.000000	31
710	170	337	1.000000	31
711	170	336	1.000000	31
520	90	57	0.480000	3
521	90	12	3.000000	3
522	90	15	0.600000	3
523	90	26	0.320000	3
524	90	56	0.200000	3
525	90	142	0.120000	3
526	90	140	59.150000	3
1108	221	287	28.800000	29
1109	221	286	16.200000	29
1110	221	302	9.000000	29
1111	221	289	16.200000	29
1112	221	295	12.600000	29
1113	221	291	1.800000	29
1114	221	292	2.700000	29
1115	221	293	0.900000	29
1116	221	304	1.000000	29
889	191	300	4.050000	29
890	191	295	1.500000	29
891	191	287	3.750000	29
892	191	297	1.350000	29
893	191	395	3.000000	29
578	157	186	1.000000	26
579	157	190	1.000000	26
580	157	191	1.000000	26
581	157	188	1.000000	26
582	157	194	1.000000	26
894	191	396	1.500000	29
895	191	293	0.150000	29
589	158	311	1.000000	31
590	158	312	1.000000	31
896	191	397	1.000000	29
904	192	287	36.000000	29
905	192	302	9.000000	29
906	192	300	15.660000	29
907	192	295	23.490000	29
908	192	292	2.700000	29
909	192	291	1.800000	29
910	192	293	0.900000	29
458	89	142	0.080000	3
459	89	119	5.000000	3
460	89	117	0.044000	3
461	89	38	0.110000	3
462	89	26	0.830000	3
463	89	12	1.670000	3
464	89	30	2.500000	3
465	89	140	39.430000	3
466	89	56	0.110000	3
467	89	39	1.000000	3
468	89	149	1.000000	3
469	88	16	44.000000	3
470	88	26	0.600000	3
471	88	35	1.000000	3
472	88	121	225.000000	3
473	88	141	1.000000	3
474	88	140	15.000000	3
475	88	150	0.006000	3
476	88	268	0.400000	3
477	147	16	29.330000	3
478	147	26	0.400000	3
479	147	35	1.000000	3
480	147	121	150.000000	3
481	147	266	1.000000	3
482	147	140	10.000000	3
483	147	150	0.004000	3
484	147	268	0.400000	3
920	194	300	27.600000	29
921	194	296	10.800000	29
922	194	297	4.100000	29
923	194	293	0.230000	29
924	194	344	0.540000	29
925	194	348	0.400000	29
926	194	350	0.450000	29
927	194	347	0.360000	29
493	116	142	0.070000	3
494	116	120	123.810000	3
495	116	119	80.950000	3
496	116	117	0.011000	3
497	116	33	1.000000	3
498	116	12	0.480000	3
499	116	266	1.000000	3
500	116	140	23.810000	3
501	116	30	1.900000	3
502	80	120	185.710000	3
503	80	119	128.000000	3
504	80	117	0.016000	3
505	80	33	1.000000	3
506	80	12	0.714000	3
507	80	140	35.700000	3
508	80	30	4.630000	3
509	80	141	1.000000	3
510	80	142	0.070000	3
928	194	345	0.360000	29
929	194	403	1.000000	29
930	194	404	1.000000	29
621	162	311	1.000000	31
622	162	334	1.000000	31
623	162	335	1.000000	31
624	162	336	1.000000	31
625	162	337	1.000000	31
626	162	338	1.000000	31
627	162	315	1.000000	31
635	160	334	1.000000	31
636	160	335	1.000000	31
637	160	311	1.000000	31
638	160	336	1.000000	31
639	160	314	1.000000	31
640	160	337	1.000000	31
641	160	338	1.000000	31
649	164	311	1.000000	31
650	164	336	1.000000	31
651	164	334	1.000000	31
652	164	335	1.000000	31
653	164	338	1.000000	31
654	164	337	1.000000	31
655	164	318	1.000000	31
940	196	361	6.000000	32
941	196	393	1020.000000	32
942	196	375	6.000000	32
698	169	323	1.000000	31
699	169	311	1.000000	31
700	169	334	1.000000	31
701	169	335	1.000000	31
702	169	338	1.000000	31
703	169	337	1.000000	31
704	169	336	1.000000	31
712	171	184	10.000000	26
713	171	340	0.500000	26
714	172	297	2.990000	29
715	172	302	3.400000	29
716	172	295	3.130000	29
717	172	296	3.940000	29
718	172	293	0.140000	29
719	172	342	1.000000	29
720	172	341	2.000000	29
743	159	313	1.000000	31
744	159	311	1.000000	31
745	159	334	1.000000	31
746	159	335	1.000000	31
747	159	336	1.000000	31
748	159	338	1.000000	31
749	159	337	1.000000	31
757	177	327	1.000000	31
758	177	311	1.000000	31
759	177	336	1.000000	31
760	177	334	1.000000	31
761	177	335	1.000000	31
762	177	337	1.000000	31
763	177	338	1.000000	31
764	178	328	1.000000	31
765	178	311	1.000000	31
766	178	336	1.000000	31
767	178	337	1.000000	31
768	178	338	1.000000	31
769	178	334	1.000000	31
770	178	335	1.000000	31
771	179	329	1.000000	31
772	179	336	1.000000	31
773	179	337	1.000000	31
774	179	338	1.000000	31
775	179	334	1.000000	31
776	179	335	1.000000	31
777	179	311	1.000000	31
778	180	330	1.000000	31
779	180	311	1.000000	31
780	180	334	1.000000	31
781	180	335	1.000000	31
782	180	336	1.000000	31
783	180	337	1.000000	31
784	180	338	1.000000	31
792	182	332	1.000000	31
793	182	338	1.000000	31
794	182	337	1.000000	31
795	182	334	1.000000	31
796	182	335	1.000000	31
797	182	311	1.000000	31
798	182	336	1.000000	31
799	183	333	1.000000	31
800	183	334	1.000000	31
801	183	338	1.000000	31
802	183	337	1.000000	31
803	183	335	1.000000	31
804	183	311	1.000000	31
805	183	336	1.000000	31
876	184	309	31.960000	29
877	184	296	1.680000	29
878	184	297	5.040000	29
879	184	299	1.260000	29
880	184	293	0.420000	29
881	184	344	1.010000	29
882	184	347	0.750000	29
883	184	348	0.750000	29
884	184	350	0.590000	29
885	184	345	0.750000	29
886	184	346	0.590000	29
830	185	304	1.000000	29
831	185	287	32.080000	29
832	185	302	8.020000	29
833	185	300	13.960000	29
834	185	295	20.940000	29
835	185	292	2.410000	29
836	185	291	1.600000	29
837	185	293	0.800000	29
838	153	286	12.100000	29
839	153	287	6.820000	29
840	153	288	7.570000	29
841	153	289	5.680000	29
842	153	290	2.650000	29
843	153	291	1.890000	29
844	153	292	0.750000	29
845	153	293	0.380000	29
846	153	305	1.000000	29
847	153	306	1.000000	29
848	153	307	1.000000	29
887	184	365	1.000000	29
888	184	366	2.000000	29
897	175	325	1.000000	31
898	175	311	1.000000	31
899	175	335	1.000000	31
900	175	336	1.000000	31
901	175	337	1.000000	31
902	175	338	1.000000	31
903	175	334	1.000000	31
911	193	287	28.800000	29
861	82	12	0.110000	3
862	82	17	12.000000	3
863	82	34	1.000000	3
864	82	115	0.397000	3
865	82	87	0.030000	3
866	82	56	0.200000	3
867	82	30	3.240000	3
868	82	141	1.000000	3
912	193	286	16.200000	29
913	193	302	9.000000	29
914	193	289	16.200000	29
915	193	295	12.600000	29
916	193	291	1.800000	29
917	193	293	0.900000	29
918	193	402	1.000000	29
919	193	304	1.000000	29
931	195	405	1.000000	29
943	196	362	6.000000	32
944	197	401	6.000000	32
945	197	393	450.000000	32
946	197	406	6.000000	32
947	197	407	6.000000	32
948	198	361	1.000000	32
949	198	393	170.000000	32
950	198	375	1.000000	32
951	198	362	1.000000	32
952	199	401	1.000000	32
953	199	393	75.000000	32
954	199	406	1.000000	32
955	199	407	1.000000	32
964	201	287	32.080000	29
965	201	286	8.020000	29
966	201	301	20.940000	29
967	201	294	13.960000	29
968	201	292	2.410000	29
969	201	291	1.600000	29
970	201	293	0.800000	29
971	201	304	1.000000	29
972	201	409	1.000000	29
973	145	57	0.317000	3
974	145	12	2.000000	3
975	145	56	0.132000	3
976	145	15	0.400000	3
977	145	266	1.000000	3
978	145	86	1.000000	3
979	145	140	23.660000	3
980	145	142	0.047318	3
1119	222	422	6.000000	29
1120	222	288	27.000000	29
1010	205	419	1.000000	31
1011	205	338	1.000000	31
1012	205	420	1.000000	31
1013	205	336	1.000000	31
1014	205	334	1.000000	31
1015	205	335	1.000000	31
1016	166	320	1.000000	31
1017	166	311	1.000000	31
1018	166	334	1.000000	31
1019	166	338	1.000000	31
1020	166	335	1.000000	31
1021	166	336	1.000000	31
1022	166	337	1.000000	31
1023	181	331	1.000000	31
1024	181	336	1.000000	31
1025	181	338	1.000000	31
1026	181	337	1.000000	31
1027	181	311	1.000000	31
1028	181	334	1.000000	31
1029	181	335	1.000000	31
1030	181	420	1.000000	31
1031	176	326	1.000000	31
1032	176	311	1.000000	31
1033	176	337	1.000000	31
1034	176	338	1.000000	31
1035	176	335	1.000000	31
1036	176	334	1.000000	31
1037	176	336	1.000000	31
1038	176	420	1.000000	31
1039	163	311	1.000000	31
1040	163	337	1.000000	31
1041	163	338	1.000000	31
1042	163	335	1.000000	31
1043	163	334	1.000000	31
1044	163	336	1.000000	31
1045	163	317	1.000000	31
1046	163	420	1.000000	31
1057	203	416	1.000000	26
1058	203	417	10.000000	26
1059	203	414	5.000000	26
1060	203	418	12.000000	26
1061	218	340	0.500000	26
1062	218	188	1.000000	26
1063	204	413	0.200000	26
1064	173	354	130.000000	29
1065	173	351	44.000000	29
1066	173	300	8.000000	29
1067	173	353	0.350000	29
1068	173	344	0.480000	29
1069	173	346	0.180000	29
1070	173	303	1.000000	29
1071	173	355	1.000000	29
1081	219	300	11.500000	29
1082	219	295	6.000000	29
1083	219	287	11.500000	29
1084	219	292	2.250000	29
1085	219	297	5.000000	29
1086	219	395	7.500000	29
1087	219	396	5.500000	29
1088	219	293	0.500000	29
1089	219	403	1.000000	29
1090	219	425	2.000000	29
1091	220	408	204.270000	29
1092	220	410	26.400000	29
1093	220	352	30.360000	29
1094	220	351	12.540000	29
1095	220	301	15.840000	29
1096	220	294	15.840000	29
1097	220	298	12.540000	29
1098	220	291	12.540000	29
1099	220	353	0.033000	29
1100	220	426	1.000000	29
1101	220	349	3.300000	29
1102	220	347	15.000000	29
\.


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: emprend_db_y01w_user
--

COPY public.products (product_id, name, description, category_id, price, cost, stock, alert_threshold, user_id, is_active, sku) FROM stdin;
70	nuevo		14	3.330000	3.000000	0	5	13	t	\N
2	Piña Habanero		2	4.000000	1.000000	10	5	1	f	\N
1	Piña Habanero		1	4.000000	1.000000	4	5	1	f	\N
159	Sienna		59	25.000000	14.039883	14	5	31	t	S0001
17	Piña Habanero	12 onz	10	5.000000	5.780000	2	3	3	f	\N
16	Piña Habanero	12 onz	10	5.000000	1.920000	1	3	3	f	\N
57	verificacion	\N	\N	3.200000	2.000000	6	0	13	f	\N
155	Amara Amarillo	Amara en color amarillo tortoishelle	59	35.000000	0.000000	0	5	31	f	\N
161	Vita Negro		59	35.000000	15.739883	1	5	31	t	S0002 negro
51	asdf	\N	\N	0.000000	0.000000	0	0	13	f	\N
49	prueba	\N	\N	1.000000	0.000000	10	5	13	f	\N
52	prueba1	\N	\N	20.000000	10.000000	10	0	13	f	\N
50	prueba	\N	\N	0.000000	1.000000	0	0	13	f	\N
56	verificacion	\N	\N	3.200000	2.000000	10	0	13	f	\N
83	pruebasdf	\N	17	20.670000	8.265750	1	5	13	t	\N
58	verificacion	\N	\N	0.000000	2.000000	10	0	13	f	\N
114	Chipotle Honey	3.712 lb	10	5.000000	4.609676	0	5	3	t	\N
53	prueba1	\N	\N	0.000000	1.000000	10	0	13	f	\N
165	Amara Amarillo		59	35.000000	12.739883	13	5	31	t	S0006 amarillo
54	prueba1	\N	\N	9.980000	1.000000	10	0	13	f	\N
55	verificacion	\N	\N	3.200000	2.000000	10	0	13	f	\N
89	Salsa Piquetacho	5 onz	10	2.500000	0.869714	0	5	3	t	\N
180	Eterno Negro		59	35.000000	10.731006	8	5	31	t	S0013 Negro
177	Roma Cafe		59	35.000000	14.864883	6	5	31	t	S0010 gris
88	Chipotle Mayo 12nz	12 onz	10	6.000000	2.260318	4	5	3	t	\N
90	tomate chiltepe 12nz	12 onz	10	5.000000	0.961090	0	5	3	t	\N
146	Lentes de Sol	Lentes de Sol sin insumo	26	15.000000	5.000000	0	1	13	t	\N
112	Toat		34	12.500000	5.000000	5	5	13	t	\N
74	Audifonos 		17	12.000000	1.000000	0	5	13	t	\N
80	Piña Habanero 12nz	12 onz	10	5.000000	1.476613	0	5	3	t	\N
18	Piña Habanero	12 onz	10	5.000000	3.880000	1	3	3	f	\N
75	Helado Cookies and Cream		13	4.000000	4.000000	3	5	13	f	\N
67	ehgf	\N	16	6.000000	3.500000	1	5	13	f	\N
173	Pasta dental	Pasta de arcilla	61	8.000000	1.861443	2	5	29	t	PSTD
169	Amara Ambar Error		59	35.000000	5.239883	8	5	31	t	S0006 ambarL
42	Reloj de Pulsera	\N	14	45.000000	10.000000	15	5	13	t	\N
69	prueba26	\N	26	4.300000	3.010500	1	5	13	t	\N
43	Taza de Café	\N	15	8.000000	2.000000	15	5	13	t	\N
60	salsa	\N	\N	5.000000	1.552500	10	5	13	f	\N
59	prueba	\N	\N	3.230000	2.015750	25	5	13	f	\N
71	nuevo		14	3.330000	3.000000	1	5	13	t	\N
61	ejemplo1	ejemplo 1	26	2.100000	1.315000	3	1	13	f	\N
72	otro nuevo		14	2.220000	2.000000	1	5	13	t	\N
63	ejemplo2	añlskdjf	26	8.000000	3.000000	1	5	13	f	\N
64	asdfad	\N	26	0.000000	2.000000	1	5	13	f	\N
62	ejemplo1	ejemplo 1	26	8.000000	1.000000	1	5	13	f	\N
65	asdf	asdf	26	5.000000	2.000000	1	5	13	f	\N
48	cilantro Jalapeño	12 onz	10	5.000000	0.000000	10	1	3	f	\N
73	tiempositos		14	3.000000	2.000000	1	5	13	t	\N
68	sorting	\N	17	2.000000	1.000000	0	5	13	t	\N
144	cilantro Jalapeño 8nz		56	3.000000	1.354866	20	5	3	t	\N
44	Jeans Azules	\N	16	40.000000	15.000000	13	5	13	t	\N
76	Helado de Cookies and cream		13	4.000000	3.000000	0	5	13	t	\N
77	sfda		14	0.000000	0.000000	0	5	13	t	\N
103	Camisa Freus		30	5.600000	3.500000	26	20	13	t	\N
66	asdf	\N	14	1.000000	1.000000	0	5	13	t	\N
13	Chocolate		9	5.000000	2.060000	39	0	10	t	\N
81	Pruebasadfj	alsdfj	16	75.050000	30.015750	1	5	13	t	\N
82	cilantro Jalapeño 12nz	12 onz	10	5.000000	2.054903	0	5	3	t	\N
93	toasts		16	5.000000	4.500000	0	5	13	t	\N
182	Sandro Negro		59	35.000000	10.731006	7	5	31	t	S0014 Negro
92	mvp123		16	9.050000	7.125000	1	5	13	f	\N
91	pruebamvp		16	12.200000	4.875000	0	5	13	f	\N
175	Aria		59	25.000000	17.139906	7	5	31	t	S0009
41	Helado de Cookies and cream	\N	\N	5.000000	2.000000	14	5	13	f	\N
94	sdfg		17	1.000000	0.000000	2	5	13	t	\N
46	Camiseta Negra	\N	16	12.000000	7.000000	13	5	13	f	\N
171	granola de mani 		44	15.000000	4.044540	0	5	26	f	\N
157	VENUS	BATCH 15 VENUS - 5 FEBRERO	45	12.590000	2.144797	1	5	26	f	\N
163	Ambra		59	35.000000	8.862171	5	5	31	t	S0005
167	Amara Cafecito		59	35.000000	5.239883	6	5	31	t	S0006 cafecito
116	Piña Habanero 8nz		56	3.000000	0.913068	32	5	3	t	\N
78	Coffee	\N	9	5.000000	0.000000	63	5	10	t	\N
104	Salsa tomate		31	3.000000	1.272220	9	5	13	t	\N
105	preusbas		17	5.000000	1.000000	1	5	13	t	\N
106	prueba2		17	5.000000	1.000000	2	5	13	t	\N
45	Audifonossss	\N	17	25.000000	10.000000	0	5	13	t	\N
156	Prueba sku	sku descripcion	35	2.000000	0.673913	0	5	13	t	1234asdf23
113	Toat		35	12.500000	5.000000	10	5	13	t	\N
108	2026 Porudctos		16	25.000000	10.000000	0	5	13	t	\N
201	Body butter Serafina	Mantequilla corporal	58	15.000000	1.690162	7	5	29	t	BBSER
185	Body butter ambrosia	manteca corporal	58	15.000000	1.917028	4	5	29	t	BAMB
193	Butter Almater	Mantequilla corporal	58	15.000000	2.625924	8	5	29	t	BALMTR
166	Amara Rosado		59	35.000000	6.573071	9	5	31	t	S0006 rosado
107	BUENA MULATA	5 onz	10	0.000000	0.000000	0	5	3	t	\N
109	muchos insumos		16	25.000000	16.103357	1	5	13	t	\N
110	muchos insumos 2		16	0.000000	4.673913	0	5	13	t	\N
197	Cacao ceremonial mediano		64	42.000000	7.755150	1	5	32	f	\N
178	Capri		59	35.000000	17.139883	8	5	31	t	S0011
145	tomate chiltepe 8nz		56	3.000000	1.055754	3	5	3	t	\N
164	Ambra Sin Logo		59	35.000000	15.039883	8	5	31	t	S0005L
191	Desodorante de magnesio		61	5.000000	0.453123	5	5	29	t	DEO
183	Sandro Amarillo		59	35.000000	10.731006	1	1	31	t	S0014 Amarillo
181	Eterno Azul		59	35.000000	7.452171	9	5	31	t	S0013 Azul
206	Health Coaching (Basico)	Talleres corporativos enfocados en las 8 áreas	67	50.000000	0.000000	100	0	37	t	\N
218	producto 3		66	5.000000	1.046853	1	5	26	t	\N
202	producto 1		66	5.000000	3.923352	3	5	26	t	\N
198	Cacao ceremonial grande		64	15.000000	2.618429	0	5	32	t	\N
79	Mint Choco	\N	9	5.000000	0.000000	83	5	10	t	\N
115	Piña Habanero 	3onz	10	0.000000	0.000000	0	5	3	f	\N
194	Vaporub		61	8.000000	1.409593	6	2	29	t	VAPO
192	Ambrosia	Mantequilla corporal	58	15.000000	1.709655	20	5	29	f	BBAM
203	producto 2 		66	4.500000	0.343994	3	2	26	t	\N
186	Taza Blanca		15	5.000000	2.000000	1	5	13	t	COD-01
147	Chipotle Mayo 8nz		56	3.500000	1.524768	0	5	3	t	\N
195	Cepillo dental de bambu		63	2.000000	0.288333	38	5	29	t	CEPB
199	Cacao ceremonial mediano		64	7.000000	1.292525	0	5	32	t	\N
184	Balsamo Antiinflamatorio	Balsamo muscular	61	10.000000	1.523865	0	5	29	t	BLANT
154	Amara Rosado	Amara en color rosado	59	35.000000	0.000000	0	5	31	f	\N
158	Sienna	Dupes YSL	59	35.000000	0.850000	30	5	31	f	S0001
207	Health Coaching (Mediano)	Talleres corporativos enfocados en las 8 áreas	67	80.000000	0.000000	1000	5	37	t	\N
162	Luana		59	35.000000	10.739883	0	5	31	t	S0003
160	Vita Cafe		59	35.000000	15.739883	2	5	31	t	S0002 cheetah
170	Luna		59	25.000000	17.139883	4	5	31	t	S0007
179	Vento		59	35.000000	10.731006	11	5	31	t	S0012
128	Hidratante Natural Facial	\N	45	12.548771	3.927790	28	5	26	f	\N
127	Cacao Ceremonial Puro (1lb)	\N	44	10.268837	25.003716	0	5	26	f	\N
217	Estrategia de Bienestar Integral (G)		67	1500.000000	0.000000	97	5	37	t	\N
129	Desodorante Natural	\N	45	20.000000	5.364600	70	5	26	f	\N
14	Vainilla		9	5.000000	0.515000	50	0	10	t	\N
196	Cacao ceremonial grande		64	90.000000	15.710574	1	5	32	f	\N
204	producto 4		66	0.000000	0.878485	0	5	26	t	\N
211	Power Workshops (Grande Empresa)		67	1200.000000	0.000000	99	5	37	t	\N
210	Power Workshops (Mediana Empresa)		67	800.000000	0.000000	100	5	37	t	\N
205	Miele		59	35.000000	5.985682	10	5	31	t	S0015
168	Amara Ambar		59	35.000000	12.739883	8	5	31	t	S0006 ambar
200	Bolder Vintage		65	42.000000	0.000000	9	2	36	t	\N
213	Wellness Days (Mediano)		67	1500.000000	0.000000	100	5	37	t	\N
214	Wellness Days (Grande)		67	3000.000000	0.000000	100	5	37	t	\N
174	Berry Cheescake 		9	5.000000	0.000000	100	5	10	t	\N
212	Wellness Days (Pequeño)		67	900.000000	0.000000	99	5	37	t	\N
208	Health Coaching (Premium)	Talleres corporativos enfocados en las 8 áreas	67	120.000000	0.000000	99	5	37	t	\N
209	Power Workshops (Pequeña Empresa)		67	300.000000	0.000000	99	5	37	t	\N
216	Estrategia de Bienestar Integral (M)		67	500.000000	0.000000	1000	5	37	t	\N
215	Estrategia de Bienestar Integral (P)		67	200.000000	0.000000	100	5	37	t	\N
12	Cookies & Cream		9	5.000000	1.618600	57	0	10	t	\N
176	Roma Gris		59	35.000000	9.564944	10	5	31	t	S0010 gris
172	Lipbalm cacao	Balsamo labial de caco	58	5.000000	0.844547	8	5	29	t	LPB
221	Body butter Almatter	Mantequila corporal	58	15.000000	2.424737	6	2	29	t	ALMTR
219	Desodorante 50g	desodorante de magnesio	63	10.000000	1.871044	11	5	29	t	DEO50
220	Scrub rosa lavanda		58	15.000000	3.166269	6	1	29	t	SCRB
153	Face Butter	Manteca facial botánica	58	25.000000	1.911829	0	5	29	t	\N
222	Aceite de jojoba 30ml	aceite facial	58	8.000000	4.761270	0	2	29	t	AJOJOBA
224	Cookie Dough con Peanut Butter Farmers	Precio Farmers Market	68	5.000000	0.000000	3	5	40	t	02
223	Cookie Dough con Peanut Butter	Cookie normal de venta 	68	4.500000	0.000000	15	5	40	t	01
225	Health Coaching	Coaching de Salud 50 minutos	69	33.000000	0.000000	0	5	39	t	\N
226	Power Workshop	Taller de 1 hora	69	175.000000	0.000000	0	5	39	t	\N
\.


--
-- Data for Name: raw_materials; Type: TABLE DATA; Schema: public; Owner: emprend_db_y01w_user
--

COPY public.raw_materials (material_id, name, unit_measure, current_stock, average_cost, alert_threshold, user_id, is_active, supplier_id) FROM stdin;
15	chile verde	u	12.200000	0.248689	1.000	3	t	6
190	Aceite de Coco	u	106.000000	0.676875	10.000	26	t	28
6	Xantan gum	kg	0.500000	36.000000	0.200	10	t	\N
9	Oreo	g	0.000000	3.490000	200.000	10	t	\N
7	Miel Karo	ml	0.000000	4.500000	200.000	10	t	\N
3	Proteina en polvo	kg	5.500000	120.000000	1.000	10	t	\N
8	Leche deslactosada con proteina	ml	0.000000	3.070000	500.000	10	t	\N
10	Cacao en polvo	g	0.000000	21.000000	200.000	10	t	\N
4	Azucar	g	0.000000	2.520000	500.000	10	t	\N
11	Heavy cream	g	0.000000	1.810000	500.000	10	t	\N
192	Cera de Abeja	u	470.000000	0.282898	0.000	26	t	28
14	cabolla	g	454.000000	0.006000	100.000	3	f	\N
425	Stickers desodorante 50g	u	0.000000	0.125000	0.000	29	t	45
184	Aceite de Coco	g	658.000000	0.329454	0.000	26	t	28
101	fasdfa	g	8.000000	3.000000	0.000	13	t	\N
146	muchos 1	u	9.000000	0.100000	0.000	13	t	\N
18	comino	g	28.980000	0.098781	0.000	3	f	6
63	Prueba	u	3.000000	1.000000	0.000	13	t	\N
64	prueba 2	unidad	9.000000	0.625000	5.000	13	t	\N
70	prueba27	kg	9.000000	1.500000	0.000	13	t	\N
71	pruieba28	u	0.000000	2.000000	0.000	13	t	\N
110	Sal	g	439.000000	0.004444	100.000	13	t	\N
111	Tomates	lb	9.000000	3.000000	0.500	13	t	\N
144	muchos 123	u	10.000000	0.100000	0.000	13	t	\N
181	Grano de Cacao Orgánico	u	378.000000	2.377841	0.000	26	t	25
17	cilantro	g	260.000000	0.012005	20.000	3	t	6
188	Envase de Vidrio 2oz	u	396.000000	0.296853	0.000	26	t	25
186	Cera de Abeja	u	500.000000	0.300114	0.000	26	t	26
16	chipotle	g	660.040000	0.009091	1.000	3	t	\N
36	tomates	g	454.000000	0.002000	100.000	3	f	\N
112	Envase	u	70.000000	0.336957	10.000	13	t	\N
27	vinagre de manzana	litro	3.700000	1.703000	0.500	3	f	\N
57	tomate	lb	8.242000	0.796729	0.000	3	t	6
28	vinagre de piña	litro	3.700000	0.784000	0.500	3	f	\N
65	ejemplo 1	g	120.000000	0.005250	30.000	13	f	3
114	chile chipotle	u	0.000000	0.000000	0.000	3	f	\N
116	remolacha cocida	lb	4.000000	2.190000	0.500	3	t	6
23	milltomate	g	3422.380000	0.004716	300.000	3	f	\N
31	envase	unidad	16.000000	0.450000	10.000	3	f	\N
19	habanero	g	158.000000	0.006000	60.000	3	f	\N
20	jalapeño	g	454.000000	0.004000	21.000	3	f	\N
21	mayonesa	g	880.000000	0.004000	750.000	3	f	\N
22	miel de abeja	libra	12.000000	2.083000	1.000	3	f	\N
86	STICKER TC	u	26.000000	0.090400	10.000	3	t	\N
35	sticker CM	u	26.000000	0.090400	10.000	3	t	7
85	pimienta negra	g	56.000000	0.034643	15.000	3	f	\N
142	agua	L	16.614368	0.263195	1.000	3	t	6
24	oregano	g	20.000000	0.041000	10.000	3	f	\N
25	paprika	g	453.000000	0.014000	50.000	3	f	\N
191	Manteca de Cacao	u	500.000000	0.588505	0.000	26	t	26
67	asdfad	u	92.000000	0.005250	5.000	13	f	\N
40	piña	u	7.000000	3.000000	2.000	3	f	\N
32	sticker	unidad	300.000000	0.075000	50.000	3	f	\N
183	Sticker Circular Samawa	u	495.000000	0.304260	0.000	26	t	27
66	ejemplo1	u	2.000000	2.000000	5.000	13	f	3
84	remolacha	g	454.000000	0.004736	0.000	3	f	\N
37	sticker CT	unidad	50.000000	0.075000	5.000	3	f	\N
68	gramos	g	1.000000	1.000000	0.000	13	f	\N
59	Ajos	g	120.000000	0.630000	20.000	13	f	\N
60	Ajo 2	g	120.000000	0.005250	20.000	13	f	\N
182	Empaque Kraft Biodegradable	u	500.000000	0.300399	0.000	26	t	27
120	Piñas	g	0.000000	0.002373	1300.000	3	t	8
55	mayonesa helmans	g	880.000000	3.150000	750.000	3	f	\N
187	Aceites Esenciales	u	420.000000	1.083101	0.000	26	t	28
119	azucar morena	g	1698.900000	0.001100	100.000	3	t	6
185	Manteca de Cacao	u	495.000000	0.638596	0.000	26	t	27
61	ajo red 3  cabezas	g	181.400000	0.011807	25.000	3	f	\N
13	azucar	g	12493.000000	0.001100	100.000	3	f	6
58	chile habanero	g	2270.000000	0.003722	60.000	3	f	\N
117	habaneros	lb	19.458000	1.838886	1.000	3	t	6
62	vinagre blanco piña	g	4308.800000	0.000808	500.000	3	f	\N
189	Sticker SkinCare	u	500.000000	0.337485	0.000	26	t	26
193	Aceites Esenciales	u	500.000000	0.676637	0.000	26	t	25
33	sticker PH	u	0.000000	0.119400	0.000	3	t	\N
69	Prueba26	kg	0.000000	2.700000	0.000	13	f	\N
38	zanahoria	lb	0.370000	0.735754	0.000	3	t	6
113	hierba-buena	g	1.000000	454.000000	10.000	3	f	6
118	hierba buena	g	100.000000	0.010000	5.000	3	t	6
124	Harina de trigo (all purpose) 	kg	0.000000	0.000000	1000.000	4	t	9
126	Mantequilla	u	0.000000	0.000000	2.000	4	t	9
127	Queso philadephia 	g	0.000000	0.000000	180.000	4	t	9
128	Levadura instantánea 	u	0.000000	0.000000	0.500	4	t	10
129	Huevos (60 unidades) 	u	0.000000	0.000000	10.000	4	t	9
130	Huevos (30 unidades)	u	0.000000	0.000000	10.000	4	t	10
132	Leche entera Salud	ml	0.000000	0.000000	1892.000	4	t	9
131	Leche entera 	L	0.000000	0.000000	473.000	4	f	10
133	Leche entera Sula	ml	0.000000	0.000000	473.000	4	t	10
134	Leche evaporada	g	0.000000	0.000000	102.000	4	t	10
137	Nutella	kg	0.000000	0.000000	0.500	4	t	11
138	Caja previa 	u	0.000000	0.000000	0.000	4	t	12
139	Caja previa 2	u	0.000000	0.000000	0.000	4	t	12
426	Frascos 280ml	u	8.000000	0.550000	3.000	29	t	44
122	Azúcar morena 	u	2000.000000	0.001010	0.500	4	t	9
136	Azúcar glass	u	400.000000	0.002375	0.500	4	t	10
123	Azúcar blanca	u	1000.000000	0.001010	0.500	4	t	9
135	Canela 	u	0.000000	0.000000	0.200	4	t	11
125	Esencia de vainilla 	ml	0.000000	0.000000	0.500	4	t	10
324	Luna	u	4.000000	11.900000	2.000	31	t	48
145	muchos 12	u	8.000000	0.100000	0.000	13	t	\N
194	Tubo de Cartón	u	465.000000	0.282450	0.000	26	t	26
26	pimienta	g	94.490000	0.030894	15.000	3	t	6
115	miltomate	lb	0.363000	2.000000	0.660	3	t	6
195	Sticker Desodorante	u	500.000000	0.310466	0.000	26	t	27
267	Sticker	u	100.000000	1.000000	0.000	13	t	5
328	Capri	u	8.000000	11.900000	0.000	31	t	48
325	Aria	u	7.000000	11.900000	0.000	31	t	48
12	ajo	g	193.832000	0.005639	20.000	3	t	6
140	vinagre blanco	ml	1842.880000	0.000779	100.000	3	t	\N
150	miel	L	3.670000	6.596306	0.500	3	t	\N
143	2026	u	89.000000	0.887640	0.000	13	t	\N
39	sticker SP	u	23.000000	0.090400	0.000	3	t	\N
149	envase 5onz	u	93.000000	0.436250	10.000	3	t	13
268	comino 	g	50.400000	0.041500	10.000	3	t	6
311	Bolsas	u	136.000000	0.350000	25.000	31	t	47
121	mayonesa hellmanns	g	6940.000000	0.004118	880.000	3	t	6
363	lentes	u	500.000000	2.000000	0.000	13	t	4
419	Miele	u	0.000000	1.250000	0.000	31	t	48
364	lentes 2	u	500.000000	0.200000	0.000	13	t	4
141	envases	u	20.000000	0.672500	24.000	3	t	13
352	Agua destilada 	g	994.480000	0.000986	10.000	29	t	40
318	Ambra Sin Logo	u	8.000000	9.800000	0.000	31	t	48
313	Sienna	u	15.000000	8.800000	5.000	31	t	48
312	Lentes de Sol	u	29.000000	0.500000	0.000	31	f	\N
34	sticker CJ	u	11.000000	0.090400	10.000	3	t	7
301	Aceite de girasol	g	582.780000	0.002399	0.000	29	t	42
297	Cera de abejas	g	321.400000	0.020000	0.000	29	t	40
294	Aceite de uva	g	1388.560000	0.014429	0.000	29	t	40
292	Harina de tapioca	g	790.560000	0.001659	0.000	29	t	40
288	Aceite de jojoba	g	199.740000	0.043010	0.000	29	t	40
427	chocolate	lb	3.000000	3.333333	0.500	26	t	\N
287	Manteca de Karite	g	255.270000	0.017158	0.000	29	t	40
286	Manteca de mango	g	2072.780000	0.030000	0.000	29	t	40
354	Arcilla blanca	g	3340.000000	0.004256	0.000	29	t	\N
351	Glicerina	g	921.220000	0.009695	0.000	29	t	40
298	Cera emulsificante	g	1531.420000	0.010845	0.000	29	t	40
302	Manteca de cacao	g	129.740000	0.051981	0.000	29	t	43
289	Aceite de macadamia	g	355.560000	0.016775	0.000	29	t	40
349	AE Rosas	g	42.140000	0.094114	5.000	29	t	41
295	Aceite de almendras	g	77.160000	0.012571	0.000	29	t	40
291	Alcohol cetoestearilico	g	260.600000	0.004250	0.000	29	t	40
293	Vitamina E	g	136.910000	0.080902	0.000	29	t	41
300	Aceite de coco	g	937.770000	0.010694	0.000	29	t	42
353	Goma Xantana	g	88.369000	0.035280	0.000	29	t	\N
303	Frascos de pasta dental 150ml	u	40.000000	0.511623	5.000	29	t	44
355	Etiqueta pasta dental	u	24.000000	0.133953	0.000	29	t	45
321	Amara Cafecito	u	8.000000	0.000000	0.000	31	t	48
304	Frasco de body butter/scrub 100ml	u	2.000000	0.492333	5.000	29	t	44
87	jalapeños	lb	0.828000	1.750035	0.210	3	t	6
361	Bolsas cacao grande	u	140.000000	0.250000	0.000	32	t	54
340	mani	lb	0.000000	1.500000	1.000	26	t	28
56	cebolla blanca	lb	2.366000	1.496366	0.500	3	t	57
362	Sticker trasero cacao grande	u	18.000000	0.260000	0.000	32	t	55
316	Vita Negro	u	1.000000	10.500000	2.000	31	t	48
326	Roma Gris	u	11.000000	0.309752	3.000	31	t	48
314	Vita Cafe	u	2.000000	10.500000	2.000	31	t	48
329	Vento	u	12.000000	5.500000	5.000	31	t	48
266	envase 8onz	u	61.000000	0.346932	0.000	3	t	37
30	sal	g	310.670000	0.000478	50.000	3	t	6
332	Sandro Negro	u	7.000000	5.500000	0.000	31	t	48
333	Sandro Amarillo	u	3.000000	5.500000	0.000	31	t	48
317	Ambra	u	6.000000	0.326667	5.000	31	t	48
308	cepillo 124lk 	u	1500.000000	0.200000	500.000	26	t	28
310	AE de Zacate limon	ml	2.000000	8.000000	1.000	26	t	26
327	Roma Cafe	u	9.000000	9.625000	5.000	31	t	48
330	Eterno negro	u	9.000000	5.500000	5.000	31	t	48
323	Amara Ambar Error	u	8.000000	0.000000	0.000	31	t	48
315	Luana	u	0.000000	5.500000	0.000	31	t	48
335	Franela de Tela	u	42.000000	0.000000	20.000	31	t	48
320	Amara Rosado	u	0.000000	1.050000	5.000	31	t	48
319	Amara Amarillo	u	15.000000	7.500000	5.000	31	t	48
322	Amara Ambar	u	10.000000	7.500000	2.000	31	t	48
339	prueba 0	u	120.000000	0.000000	2.000	13	t	\N
356	Cocao en polvo	g	227.000000	0.022026	0.000	29	t	43
331	Eterno Azul	u	10.000000	0.550000	3.000	31	t	48
343	AE de naranja	g	12.600000	1.031746	5.000	29	t	\N
296	Aceite de castor	g	325.500000	0.011994	0.000	29	t	40
342	Tarros 15ml lipbalm	u	2.000000	0.362934	5.000	29	t	40
357	Bolsas Kraft pequeñas	u	24.000000	0.375000	5.000	29	t	51
358	Bolsas kraft grandes	u	12.000000	0.583333	3.000	29	t	51
359	Frascos vidrio 250 ml	u	28.000000	0.617857	0.000	29	t	44
360	Grano de cacao crudo	g	6810.000000	0.011013	5.000	32	t	52
341	Stickers Lipbalm	u	30.000000	0.071429	0.000	29	t	45
309	Aceite de oliva	g	1500.400000	0.010000	0.000	29	t	42
290	Aceite rosa de mosqueta	g	37.850000	0.090841	0.000	29	t	40
299	Cera carnauba	g	274.400000	0.018502	0.000	29	t	40
305	Tarros Face Butter 50g	u	6.000000	0.650000	5.000	29	t	44
365	Tarros 50 g balsamos	u	20.000000	0.531000	3.000	29	t	40
395	Magnesio	g	168.000000	0.037307	0.000	29	t	41
396	Oxido de zinc	g	275.500000	0.033091	0.000	29	t	41
403	Pomaderas 50ml	u	0.000000	0.619333	0.000	29	t	40
408	Azucar	g	11040.110000	0.001010	0.000	29	t	42
410	Betaina de coco	g	1315.200000	0.003540	0.000	29	t	40
347	AE Lavanda	g	46.610000	0.094094	5.000	29	t	41
344	AE menta	g	22.580000	0.265087	5.000	29	t	41
367	Stickers ambrosia	u	163.000000	0.075951	5.000	29	t	45
346	AE Clavo	g	40.290000	0.094130	5.000	29	t	41
394	Tarros desodorante 15ml	u	60.000000	0.217333	5.000	29	t	\N
421	Prueba Mensaje	u	100.000000	1.000000	10.000	26	t	\N
373	Empaquetado	u	90.000000	0.100000	0.000	26	t	\N
422	Goteros 30 mL verde	u	10.000000	0.600000	3.000	29	t	44
398	Cardamomo	g	48.000000	0.125000	0.000	32	t	58
399	canela en raja	g	60.000000	0.033333	0.000	32	t	58
400	Clavo de olor	g	48.000000	0.041667	0.000	32	t	58
409	Stickers Serafina	u	61.000000	0.069444	0.000	29	t	45
402	Stickers Almater	u	2.000000	0.175000	0.000	29	t	45
423	galletas	u	50.000000	0.400000	5.000	37	t	\N
424	almendras	lb	1.000000	5.000000	0.500	26	t	\N
366	Stickers B Antiinflamatorio	u	0.000000	0.028000	5.000	29	t	45
368	cajas de madera 12 x 12	u	21.000000	1.250000	0.000	29	t	51
369	Extracto de Curcuma	u	100.000000	0.020000	0.000	26	t	\N
370	Leche de Pistacho	u	100.000000	0.500000	0.000	26	t	\N
371	Sal	g	200.000000	0.010000	0.000	26	t	\N
372	Botella 350 ml	u	100.000000	0.100000	0.000	26	t	\N
374	Alcohol	L	10.000000	1.000000	0.000	26	t	\N
416	huevos	u	22.000000	0.205000	10.000	26	t	\N
417	canela	g	373.600000	0.011001	30.000	26	t	\N
414	azucar	g	1960.000000	0.001100	100.000	26	t	\N
348	AE Hierba buena	g	84.390000	0.094066	5.000	29	t	41
350	AE Eucalipto	g	74.730000	0.094091	5.000	29	t	41
345	AE Alcanfor	g	45.450000	0.094076	5.000	29	t	41
404	Stickers Vaporub	u	0.000000	0.039000	2.000	29	t	45
405	Cepillo de bambu	u	0.000000	0.288333	0.000	29	t	41
418	harina	g	2900.000000	0.001957	100.000	26	t	\N
337	Shipping	u	132.000000	1.816489	0.000	31	t	\N
375	Sticker frente cacao grande	u	68.000000	0.118919	0.000	32	t	55
401	Bolsas cacao mediano	u	144.000000	0.143533	0.000	32	t	54
397	Stickers Desodorante	u	15.000000	0.125000	0.000	29	t	45
406	Sticker frente cacao mediano	u	58.000000	0.097656	0.000	32	t	\N
407	Sticker trasero cacao mediano	u	30.000000	0.173611	0.000	32	t	55
412	mantequilla	g	1000.000000	0.008220	50.000	26	t	\N
393	Cacao ceremonial procesado en cuadritos	g	2704.000000	0.011709	0.000	32	t	52
306	Etiqueta frontal Facebutter	u	36.000000	0.046852	5.000	29	t	45
307	Etiqueta de tapa de Facebuter 	u	15.000000	0.075152	0.000	29	t	45
413	nutella	lb	5.600000	4.392424	1.000	26	t	\N
415	blue berries	lb	3.000000	4.263333	0.500	26	t	\N
411	Harina 	lb	997.500000	0.060000	50.000	26	f	\N
338	Impuestos	u	72.000000	3.116951	0.000	31	t	\N
420	Impresion de Logo 	u	14.000000	1.380000	0.000	31	t	48
336	Tarjetas de Gracias	u	22.000000	0.238731	10.000	31	t	48
334	Estuches de Tela	u	42.000000	0.000000	20.000	31	t	48
\.


--
-- Data for Name: sales; Type: TABLE DATA; Schema: public; Owner: emprend_db_y01w_user
--

COPY public.sales (sale_id, product_id, quantity, total_amount, cogs_total, sale_date, user_id, discount_amount, fee_amount, client_id, channel_id, invoice_id, notes, payment_method, cash_received, change_returned) FROM stdin;
4298	103	3	16.800000	10.500000	2026-01-08 15:35:08.292	13	0.00	0.00	8	6	29822197		Tarjeta	0.0	0.0
4353	78	1	5.000000	0.000000	2026-01-18 11:06:17.499	10	0.00	0.00	\N	17	b3edac23		Tarjeta	0.0	0.0
4262	13	2	9.000000	4.120000	2025-12-17 20:29:00.015297	10	0.00	0.00	\N	13	b0c843bd		Efectivo	0.0	0.0
4263	78	1	4.500000	0.000000	2025-12-17 20:29:00.015297	10	0.00	0.00	\N	13	b0c843bd		Efectivo	0.0	0.0
4264	12	1	4.500000	2.060000	2025-12-17 20:29:00.015297	10	0.00	0.00	\N	13	b0c843bd		Efectivo	0.0	0.0
4265	79	1	4.500000	0.000000	2025-12-17 20:29:00.015297	10	0.00	0.00	\N	13	b0c843bd		Efectivo	0.0	0.0
4266	14	2	9.000000	4.120000	2025-12-17 20:29:00.015297	10	0.00	0.00	\N	13	b0c843bd		Efectivo	0.0	0.0
4354	13	1	5.000000	2.060000	2026-01-18 11:06:17.499	10	0.00	0.00	\N	17	b3edac23		Tarjeta	0.0	0.0
4355	12	1	5.000000	2.060000	2026-01-18 11:06:17.499	10	0.00	0.00	\N	17	b3edac23		Tarjeta	0.0	0.0
6766	128	1	12.548771	2.786526	2025-02-01 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
6767	127	1	10.268837	2.982500	2025-02-13 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Tarjeta	0	0
6768	127	2	20.537675	5.965000	2025-02-07 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
6769	128	1	12.548771	2.786526	2025-02-23 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
6770	128	1	12.548771	2.786526	2025-01-29 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
6771	128	2	25.097542	5.573051	2025-02-03 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
6772	128	1	12.548771	2.786526	2025-02-21 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
6773	129	1	12.889444	2.817832	2025-02-03 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
6774	127	1	10.268837	2.982500	2025-02-09 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
6775	127	1	10.268837	2.982500	2025-02-12 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
6776	127	2	20.537675	5.965000	2025-02-15 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
6777	127	1	10.268837	2.982500	2025-02-05 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
6778	128	1	12.548771	2.786526	2025-02-18 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Tarjeta	0	0
6779	128	1	12.548771	2.786526	2025-02-13 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
6780	127	1	10.268837	2.982500	2025-02-08 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6781	129	2	25.778888	5.635663	2025-02-08 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
6782	128	1	12.548771	2.786526	2025-02-21 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Transferencia	0	0
6783	127	1	10.268837	2.982500	2025-01-30 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
6784	129	5	64.447219	14.089158	2025-02-07 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6785	127	1	10.268837	2.982500	2025-02-23 18:17:53.605635	26	0.00	0.00	41	37	\N	\N	Efectivo	0	0
6786	129	1	12.889444	2.817832	2025-01-30 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Efectivo	0	0
6787	128	1	12.548771	2.786526	2025-02-16 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
6788	128	1	12.548771	2.786526	2025-02-19 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Efectivo	0	0
6789	129	1	12.889444	2.817832	2025-02-17 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
6790	127	1	10.268837	2.982500	2025-02-10 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
6791	128	1	12.548771	2.786526	2025-02-18 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
6792	128	1	12.548771	2.786526	2025-01-28 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
6793	129	1	12.889444	2.817832	2025-02-19 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6794	129	1	12.889444	2.817832	2025-01-28 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
6795	129	1	12.889444	2.817832	2025-02-05 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
6796	128	1	12.548771	2.786526	2025-02-10 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6797	127	2	20.537675	5.965000	2025-02-06 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Transferencia	0	0
6798	129	2	25.778888	5.635663	2025-02-13 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
6799	127	1	10.268837	2.982500	2025-01-28 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
6800	128	1	12.548771	2.786526	2025-02-16 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6801	129	1	12.889444	2.817832	2025-01-27 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Transferencia	0	0
6802	128	1	12.548771	2.786526	2025-02-22 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
6803	128	1	12.548771	2.786526	2025-02-09 18:17:53.605635	26	0.00	0.00	39	37	\N	\N	Efectivo	0	0
6804	128	2	25.097542	5.573051	2025-01-27 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
6805	127	1	10.268837	2.982500	2025-01-27 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
6806	128	1	12.548771	2.786526	2025-02-12 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6807	127	1	10.268837	2.982500	2025-02-22 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6808	129	1	12.889444	2.817832	2025-01-27 18:17:53.605635	26	0.00	0.00	42	37	\N	\N	Transferencia	0	0
6809	127	1	10.268837	2.982500	2025-02-12 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6810	128	1	12.548771	2.786526	2025-02-06 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
6811	129	2	25.778888	5.635663	2025-02-05 18:17:53.605635	26	0.00	0.00	40	37	\N	\N	Efectivo	0	0
6812	129	2	25.778888	5.635663	2025-02-05 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6813	128	1	12.548771	2.786526	2025-02-08 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
6814	129	1	12.889444	2.817832	2025-02-03 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
6815	128	2	25.097542	5.573051	2025-02-15 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
6816	129	1	12.889444	2.817832	2025-01-31 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
6817	128	1	12.548771	2.786526	2025-02-08 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
6818	129	1	12.889444	2.817832	2025-02-12 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Tarjeta	0	0
6819	128	2	25.097542	5.573051	2025-02-11 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
6820	128	1	12.548771	2.786526	2025-02-06 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
6821	129	1	12.889444	2.817832	2025-02-18 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Tarjeta	0	0
6822	129	1	12.889444	2.817832	2025-02-14 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Transferencia	0	0
6823	127	1	10.268837	2.982500	2025-02-15 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
6824	129	1	12.889444	2.817832	2025-02-03 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
6825	127	1	10.268837	2.982500	2025-02-09 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
6826	129	2	25.778888	5.635663	2025-02-04 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
4299	103	1	5.600000	3.500000	2026-01-08 15:40:21.565169	13	0.00	0.00	\N	3	5483d851		Efectivo	10.0	4.4
4267	14	1	4.500000	2.060000	2025-12-23 05:09:47.362689	10	0.00	0.00	\N	13	1d2637ca		Efectivo	0.0	0.0
4268	78	1	4.500000	0.000000	2025-12-23 05:09:47.362689	10	0.00	0.00	\N	13	1d2637ca		Efectivo	0.0	0.0
4269	12	1	4.500000	2.060000	2025-12-23 05:09:47.362689	10	0.00	0.00	\N	13	1d2637ca		Efectivo	0.0	0.0
4270	79	1	4.500000	0.000000	2025-12-23 05:09:47.362689	10	0.00	0.00	\N	13	1d2637ca		Efectivo	0.0	0.0
6827	129	1	12.889444	2.817832	2025-02-21 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Transferencia	0	0
6828	128	1	12.548771	2.786526	2025-02-06 18:17:53.605635	26	0.00	0.00	42	37	\N	\N	Efectivo	0	0
6829	127	1	10.268837	2.982500	2025-02-04 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
6830	128	1	12.548771	2.786526	2025-02-03 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
6831	127	1	10.268837	2.982500	2025-02-06 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
6832	127	1	10.268837	2.982500	2025-01-27 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Tarjeta	0	0
6833	127	5	51.344187	14.912500	2025-02-20 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Tarjeta	0	0
6834	129	1	12.889444	2.817832	2025-01-30 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Transferencia	0	0
6835	127	1	10.268837	2.982500	2025-02-22 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
6836	128	1	12.548771	2.786526	2025-01-28 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Transferencia	0	0
6837	127	1	10.268837	2.982500	2025-02-09 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
6838	129	2	25.778888	5.635663	2025-02-01 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
6839	128	1	12.548771	2.786526	2025-02-01 18:17:53.605635	26	0.00	0.00	40	37	\N	\N	Efectivo	0	0
6840	128	1	12.548771	2.786526	2025-01-28 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Tarjeta	0	0
6841	127	1	10.268837	2.982500	2025-02-02 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
6842	127	5	51.344187	14.912500	2025-02-09 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
6843	128	1	12.548771	2.786526	2025-01-28 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
6844	129	1	12.889444	2.817832	2025-02-05 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Transferencia	0	0
6845	129	1	12.889444	2.817832	2025-02-12 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Efectivo	0	0
6846	127	1	10.268837	2.982500	2025-02-03 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
6847	128	2	25.097542	5.573051	2025-02-10 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
6848	127	1	10.268837	2.982500	2025-02-05 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
6849	129	1	12.889444	2.817832	2025-02-01 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
6850	129	1	12.889444	2.817832	2025-02-14 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Tarjeta	0	0
6851	128	2	25.097542	5.573051	2025-02-23 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
6852	128	1	12.548771	2.786526	2025-02-18 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
6853	128	1	12.548771	2.786526	2025-02-22 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
6854	129	1	12.889444	2.817832	2025-01-30 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
6855	129	1	12.889444	2.817832	2025-02-14 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
6856	127	1	10.268837	2.982500	2025-02-04 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
6857	127	1	10.268837	2.982500	2025-02-11 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
6858	129	1	12.889444	2.817832	2025-01-27 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
6859	129	1	12.889444	2.817832	2025-02-09 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
6860	129	1	12.889444	2.817832	2025-02-01 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
6861	128	1	12.548771	2.786526	2025-01-31 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6862	129	2	25.778888	5.635663	2025-01-29 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
6863	129	1	12.889444	2.817832	2025-01-27 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Transferencia	0	0
6864	127	5	51.344187	14.912500	2025-02-22 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Transferencia	0	0
6865	128	1	12.548771	2.786526	2025-02-15 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
6866	127	1	10.268837	2.982500	2025-01-28 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
6867	129	1	12.889444	2.817832	2025-02-15 18:17:53.605635	26	0.00	0.00	40	37	\N	\N	Efectivo	0	0
6868	127	1	10.268837	2.982500	2025-02-13 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
6869	128	1	12.548771	2.786526	2025-02-04 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
6870	128	1	12.548771	2.786526	2025-01-30 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
6871	127	1	10.268837	2.982500	2025-02-20 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
6872	127	1	10.268837	2.982500	2025-01-27 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
6873	129	1	12.889444	2.817832	2025-02-01 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Efectivo	0	0
6874	129	1	12.889444	2.817832	2025-02-05 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Efectivo	0	0
6875	129	1	12.889444	2.817832	2025-02-18 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6876	128	1	12.548771	2.786526	2025-02-21 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
6877	128	1	12.548771	2.786526	2025-02-08 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
6878	127	1	10.268837	2.982500	2025-02-11 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
6879	128	5	62.743854	13.932628	2025-03-25 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Transferencia	0	0
6880	129	1	12.889444	2.817832	2025-03-17 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
6881	129	1	12.889444	2.817832	2025-02-26 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6882	127	2	20.537675	5.965000	2025-03-21 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Transferencia	0	0
6883	128	1	12.548771	2.786526	2025-03-01 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
6884	129	1	12.889444	2.817832	2025-03-02 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
6885	129	1	12.889444	2.817832	2025-03-06 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
6886	128	1	12.548771	2.786526	2025-03-03 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
6887	127	1	10.268837	2.982500	2025-03-17 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6888	127	1	10.268837	2.982500	2025-03-03 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Tarjeta	0	0
6889	129	1	12.889444	2.817832	2025-03-07 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
6890	128	1	12.548771	2.786526	2025-03-17 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
6891	128	1	12.548771	2.786526	2025-03-03 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
15854	191	3	15.000000	1.359369	2026-04-09 20:02:41.378447	29	0.00	0.00	\N	89	6a378d40		Transferencia	0.0	0.0
4271	13	3	13.500000	6.180000	2025-12-23 05:10:41.408347	10	0.00	0.00	\N	13	b68e6094		Efectivo	0.0	0.0
4272	78	3	13.500000	0.000000	2025-12-23 05:10:41.408347	10	0.00	0.00	\N	13	b68e6094		Efectivo	0.0	0.0
4273	12	3	13.500000	6.180000	2025-12-23 05:10:41.408347	10	0.00	0.00	\N	13	b68e6094		Efectivo	0.0	0.0
4274	79	3	13.500000	0.000000	2025-12-23 05:10:41.408347	10	0.00	0.00	\N	13	b68e6094		Efectivo	0.0	0.0
4275	14	3	13.500000	6.180000	2025-12-23 05:10:41.408347	10	0.00	0.00	\N	13	b68e6094		Efectivo	0.0	0.0
4276	13	2	9.000000	4.120000	2025-12-23 05:11:29.52308	10	0.00	0.00	\N	13	095072d5		Efectivo	0.0	0.0
4277	78	2	9.000000	0.000000	2025-12-23 05:11:29.52308	10	0.00	0.00	\N	13	095072d5		Efectivo	0.0	0.0
4278	12	2	9.000000	4.120000	2025-12-23 05:11:29.52308	10	0.00	0.00	\N	13	095072d5		Efectivo	0.0	0.0
4279	79	3	13.500000	0.000000	2025-12-23 05:11:29.52308	10	0.00	0.00	\N	13	095072d5		Efectivo	0.0	0.0
4280	14	2	9.000000	4.120000	2025-12-23 05:11:29.52308	10	0.00	0.00	\N	13	095072d5		Efectivo	0.0	0.0
4357	79	1	5.000000	0.000000	2026-01-18 11:13:51.16	10	0.00	0.00	\N	17	f9ed3c12		Tarjeta	0.0	0.0
6892	128	1	12.548771	2.786526	2025-03-20 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Transferencia	0	0
6893	129	2	25.778888	5.635663	2025-03-18 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Transferencia	0	0
6894	129	1	12.889444	2.817832	2025-03-08 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
6895	129	1	12.889444	2.817832	2025-02-26 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
6896	128	1	12.548771	2.786526	2025-03-03 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
6897	127	1	10.268837	2.982500	2025-03-25 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
6898	127	1	10.268837	2.982500	2025-02-28 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
6899	127	1	10.268837	2.982500	2025-03-06 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
6900	129	1	12.889444	2.817832	2025-03-14 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
6901	127	1	10.268837	2.982500	2025-03-18 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Tarjeta	0	0
6902	128	5	62.743854	13.932628	2025-03-08 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
6903	127	1	10.268837	2.982500	2025-03-14 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
6904	129	1	12.889444	2.817832	2025-03-20 18:17:53.605635	26	0.00	0.00	42	37	\N	\N	Transferencia	0	0
6905	128	1	12.548771	2.786526	2025-03-17 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Transferencia	0	0
6906	128	1	12.548771	2.786526	2025-03-09 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
6907	129	1	12.889444	2.817832	2025-03-20 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Transferencia	0	0
6908	129	1	12.889444	2.817832	2025-03-22 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
6909	128	2	25.097542	5.573051	2025-03-04 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
6910	127	1	10.268837	2.982500	2025-03-19 18:17:53.605635	26	0.00	0.00	42	37	\N	\N	Efectivo	0	0
6911	128	1	12.548771	2.786526	2025-03-06 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
6912	128	1	12.548771	2.786526	2025-03-21 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
6913	129	2	25.778888	5.635663	2025-03-17 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Tarjeta	0	0
6914	128	2	25.097542	5.573051	2025-03-04 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
6915	127	1	10.268837	2.982500	2025-03-21 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Efectivo	0	0
6916	129	1	12.889444	2.817832	2025-03-16 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Efectivo	0	0
6917	127	1	10.268837	2.982500	2025-03-11 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6918	128	2	25.097542	5.573051	2025-03-19 18:17:53.605635	26	0.00	0.00	40	37	\N	\N	Efectivo	0	0
6919	128	1	12.548771	2.786526	2025-03-06 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6920	129	1	12.889444	2.817832	2025-03-07 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
6921	127	1	10.268837	2.982500	2025-03-18 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Transferencia	0	0
6922	127	2	20.537675	5.965000	2025-03-23 18:17:53.605635	26	0.00	0.00	41	37	\N	\N	Transferencia	0	0
6923	127	1	10.268837	2.982500	2025-03-10 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
6924	129	1	12.889444	2.817832	2025-03-21 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
6925	129	1	12.889444	2.817832	2025-03-23 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
6926	127	1	10.268837	2.982500	2025-03-06 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
6927	128	1	12.548771	2.786526	2025-03-21 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
6928	129	1	12.889444	2.817832	2025-03-08 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
6929	128	1	12.548771	2.786526	2025-03-16 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6930	128	1	12.548771	2.786526	2025-03-04 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
6931	127	1	10.268837	2.982500	2025-03-04 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Efectivo	0	0
6932	129	1	12.889444	2.817832	2025-03-05 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
6933	129	2	25.778888	5.635663	2025-03-11 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
6934	127	1	10.268837	2.982500	2025-03-21 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
6935	128	1	12.548771	2.786526	2025-02-26 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
6936	127	1	10.268837	2.982500	2025-03-18 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
6937	128	1	12.548771	2.786526	2025-03-02 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Transferencia	0	0
6938	129	1	12.889444	2.817832	2025-03-25 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Transferencia	0	0
6939	127	2	20.537675	5.965000	2025-03-20 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
6940	128	1	12.548771	2.786526	2025-03-23 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Transferencia	0	0
6941	128	1	12.548771	2.786526	2025-03-19 18:17:53.605635	26	0.00	0.00	38	37	\N	\N	Transferencia	0	0
6942	129	2	25.778888	5.635663	2025-03-18 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
6943	128	1	12.548771	2.786526	2025-03-22 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
6944	129	1	12.889444	2.817832	2025-03-14 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
6945	127	1	10.268837	2.982500	2025-03-12 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Tarjeta	0	0
6946	129	1	12.889444	2.817832	2025-03-23 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
6947	127	2	20.537675	5.965000	2025-03-24 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Efectivo	0	0
6948	129	2	25.778888	5.635663	2025-03-17 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
6949	129	2	25.778888	5.635663	2025-03-03 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
4301	88	18	108.000000	33.300000	2026-01-11 12:10:12.318	3	0.00	0.00	\N	15	ab414a67		Tarjeta	0.0	0.0
4281	13	3	13.500000	6.180000	2025-12-23 05:11:53.412655	10	0.00	0.00	\N	13	9a511963		Efectivo	0.0	0.0
4282	14	3	13.500000	6.180000	2025-12-23 05:11:53.412655	10	0.00	0.00	\N	13	9a511963		Efectivo	0.0	0.0
4286	13	1	4.500000	2.060000	2025-12-23 05:12:46.464355	10	0.00	0.00	\N	13	e37baca1		Efectivo	0.0	0.0
4287	78	1	4.500000	0.000000	2025-12-23 05:12:46.464355	10	0.00	0.00	\N	13	e37baca1		Efectivo	0.0	0.0
4288	12	1	4.500000	2.060000	2025-12-23 05:12:46.464355	10	0.00	0.00	\N	13	e37baca1		Efectivo	0.0	0.0
4289	79	1	4.500000	0.000000	2025-12-23 05:12:46.464355	10	0.00	0.00	\N	13	e37baca1		Efectivo	0.0	0.0
4290	14	1	4.500000	2.060000	2025-12-23 05:12:46.464355	10	0.00	0.00	\N	13	e37baca1		Efectivo	0.0	0.0
4302	80	32	160.000000	49.041408	2026-01-11 12:10:12.318	3	0.00	0.00	\N	15	ab414a67		Tarjeta	0.0	0.0
4303	89	9	22.500000	7.626312	2026-01-11 12:10:12.318	3	0.00	0.00	\N	15	ab414a67		Tarjeta	0.0	0.0
4304	82	20	100.000000	39.751820	2026-01-11 12:10:12.318	3	0.00	0.00	\N	15	ab414a67		Tarjeta	0.0	0.0
4305	90	28	140.000000	29.596168	2026-01-11 12:10:12.318	3	0.00	0.00	\N	15	ab414a67		Tarjeta	0.0	0.0
4358	78	1	5.000000	0.000000	2026-01-18 11:17:46.437	10	0.00	0.00	\N	17	a20dce79		Tarjeta	0.0	0.0
4359	12	1	5.000000	2.060000	2026-01-18 11:17:46.437	10	0.00	0.00	\N	17	a20dce79		Tarjeta	0.0	0.0
4360	13	1	5.000000	2.060000	2026-01-18 11:17:46.437	10	0.00	0.00	\N	17	a20dce79		Tarjeta	0.0	0.0
6950	127	1	10.268837	2.982500	2025-03-23 18:17:53.605635	26	0.00	0.00	39	37	\N	\N	Efectivo	0	0
6951	127	1	10.268837	2.982500	2025-03-04 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Transferencia	0	0
6952	129	1	12.889444	2.817832	2025-03-08 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
6953	127	1	10.268837	2.982500	2025-03-22 18:17:53.605635	26	0.00	0.00	39	37	\N	\N	Transferencia	0	0
6954	127	1	10.268837	2.982500	2025-03-24 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
6955	127	1	10.268837	2.982500	2025-03-15 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
6956	129	1	12.889444	2.817832	2025-03-10 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
6957	129	2	25.778888	5.635663	2025-03-04 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
6958	129	1	12.889444	2.817832	2025-03-25 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6959	128	1	12.548771	2.786526	2025-03-12 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
6960	129	2	25.778888	5.635663	2025-03-06 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Efectivo	0	0
6961	127	1	10.268837	2.982500	2025-02-26 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
6962	127	5	51.344187	14.912500	2025-03-25 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
6963	128	1	12.548771	2.786526	2025-03-21 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
6964	129	1	12.889444	2.817832	2025-03-04 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
6965	129	1	12.889444	2.817832	2025-03-14 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6966	129	1	12.889444	2.817832	2025-03-18 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
6967	127	1	10.268837	2.982500	2025-03-02 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
6968	127	1	10.268837	2.982500	2025-03-13 18:17:53.605635	26	0.00	0.00	40	37	\N	\N	Transferencia	0	0
6969	129	1	12.889444	2.817832	2025-03-15 18:17:53.605635	26	0.00	0.00	41	37	\N	\N	Efectivo	0	0
6970	129	2	25.778888	5.635663	2025-03-01 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Efectivo	0	0
6971	129	1	12.889444	2.817832	2025-03-03 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Tarjeta	0	0
6972	128	1	12.548771	2.786526	2025-03-15 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
6973	128	1	12.548771	2.786526	2025-03-23 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Tarjeta	0	0
6974	129	1	12.889444	2.817832	2025-03-11 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
6975	128	1	12.548771	2.786526	2025-04-06 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Tarjeta	0	0
6976	129	2	25.778888	5.635663	2025-04-19 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6977	128	1	12.548771	2.786526	2025-03-29 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
6978	129	1	12.889444	2.817832	2025-04-21 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
6979	129	1	12.889444	2.817832	2025-04-16 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Efectivo	0	0
6980	128	1	12.548771	2.786526	2025-04-01 18:17:53.605635	26	0.00	0.00	41	37	\N	\N	Transferencia	0	0
6981	128	2	25.097542	5.573051	2025-04-19 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Tarjeta	0	0
6982	129	1	12.889444	2.817832	2025-04-03 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
6983	128	1	12.548771	2.786526	2025-04-22 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Efectivo	0	0
6984	127	2	20.537675	5.965000	2025-04-05 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
6985	128	1	12.548771	2.786526	2025-03-28 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Tarjeta	0	0
6986	128	1	12.548771	2.786526	2025-04-16 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
6987	129	1	12.889444	2.817832	2025-04-05 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Transferencia	0	0
6988	129	1	12.889444	2.817832	2025-04-16 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
6989	128	5	62.743854	13.932628	2025-04-11 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Efectivo	0	0
6990	128	1	12.548771	2.786526	2025-03-30 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
6991	129	2	25.778888	5.635663	2025-04-05 18:17:53.605635	26	0.00	0.00	42	37	\N	\N	Efectivo	0	0
6992	129	2	25.778888	5.635663	2025-04-01 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
6993	127	1	10.268837	2.982500	2025-04-15 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
6994	129	1	12.889444	2.817832	2025-04-06 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Efectivo	0	0
6995	128	1	12.548771	2.786526	2025-04-09 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
6996	129	1	12.889444	2.817832	2025-04-20 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Transferencia	0	0
6997	128	5	62.743854	13.932628	2025-04-11 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
6998	129	1	12.889444	2.817832	2025-04-13 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
6999	128	1	12.548771	2.786526	2025-04-12 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7000	129	1	12.889444	2.817832	2025-04-07 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7001	128	2	25.097542	5.573051	2025-04-13 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7002	129	1	12.889444	2.817832	2025-04-24 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Transferencia	0	0
7003	128	1	12.548771	2.786526	2025-04-23 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7004	129	1	12.889444	2.817832	2025-04-05 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
4306	82	5	25.000000	9.860050	2026-01-11 18:55:46.728809	3	0.00	0.00	\N	\N	\N	\N	Efectivo	0	0
4283	78	1	4.500000	0.000000	2025-12-23 05:12:18.112291	10	0.00	0.00	\N	13	a1341a8b		Efectivo	0.0	0.0
4284	12	1	4.500000	2.060000	2025-12-23 05:12:18.112291	10	0.00	0.00	\N	13	a1341a8b		Efectivo	0.0	0.0
4285	79	1	4.500000	0.000000	2025-12-23 05:12:18.112291	10	0.00	0.00	\N	13	a1341a8b		Efectivo	0.0	0.0
4361	78	1	5.000000	0.000000	2026-01-18 17:25:47.00752	10	0.00	0.00	\N	17	b033222f		Tarjeta	0.0	0.0
7005	129	1	12.889444	2.817832	2025-04-11 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Transferencia	0	0
7006	127	1	10.268837	2.982500	2025-04-23 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7007	127	1	10.268837	2.982500	2025-04-20 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7008	127	1	10.268837	2.982500	2025-04-13 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7009	129	1	12.889444	2.817832	2025-04-15 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Efectivo	0	0
7010	129	2	25.778888	5.635663	2025-04-24 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
7011	129	1	12.889444	2.817832	2025-04-01 18:17:53.605635	26	0.00	0.00	39	37	\N	\N	Efectivo	0	0
7012	129	1	12.889444	2.817832	2025-04-07 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7013	128	1	12.548771	2.786526	2025-04-05 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Transferencia	0	0
7014	129	5	64.447219	14.089158	2025-03-31 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7015	129	1	12.889444	2.817832	2025-04-15 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7016	127	1	10.268837	2.982500	2025-03-31 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7017	127	1	10.268837	2.982500	2025-03-29 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Transferencia	0	0
7018	127	1	10.268837	2.982500	2025-03-30 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7019	129	1	12.889444	2.817832	2025-04-16 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7020	127	1	10.268837	2.982500	2025-03-29 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Efectivo	0	0
7021	127	1	10.268837	2.982500	2025-04-06 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7022	129	1	12.889444	2.817832	2025-04-22 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7023	129	1	12.889444	2.817832	2025-04-02 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7024	129	2	25.778888	5.635663	2025-04-14 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7025	127	1	10.268837	2.982500	2025-04-17 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7026	129	1	12.889444	2.817832	2025-04-03 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7027	129	1	12.889444	2.817832	2025-04-18 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Transferencia	0	0
7028	128	1	12.548771	2.786526	2025-03-29 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Tarjeta	0	0
7029	128	1	12.548771	2.786526	2025-04-14 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7030	127	1	10.268837	2.982500	2025-04-21 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Efectivo	0	0
7031	128	1	12.548771	2.786526	2025-04-05 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7032	129	1	12.889444	2.817832	2025-03-28 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
7033	128	2	25.097542	5.573051	2025-03-31 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7034	129	2	25.778888	5.635663	2025-04-06 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7035	129	5	64.447219	14.089158	2025-04-16 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Tarjeta	0	0
7036	129	1	12.889444	2.817832	2025-04-01 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7037	127	1	10.268837	2.982500	2025-04-10 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7038	127	1	10.268837	2.982500	2025-04-08 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7039	128	2	25.097542	5.573051	2025-04-20 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Efectivo	0	0
7040	129	2	25.778888	5.635663	2025-04-15 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Efectivo	0	0
7041	128	2	25.097542	5.573051	2025-04-23 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7042	129	1	12.889444	2.817832	2025-03-30 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7043	128	2	25.097542	5.573051	2025-04-13 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7044	128	1	12.548771	2.786526	2025-04-17 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7045	127	1	10.268837	2.982500	2025-04-16 18:17:53.605635	26	0.00	0.00	40	37	\N	\N	Efectivo	0	0
7046	128	1	12.548771	2.786526	2025-04-21 18:17:53.605635	26	0.00	0.00	41	37	\N	\N	Transferencia	0	0
7047	127	1	10.268837	2.982500	2025-04-20 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
7048	128	1	12.548771	2.786526	2025-04-18 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7049	128	2	25.097542	5.573051	2025-04-16 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7050	127	1	10.268837	2.982500	2025-04-15 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Efectivo	0	0
7051	128	1	12.548771	2.786526	2025-04-24 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7052	128	1	12.548771	2.786526	2025-04-22 18:17:53.605635	26	0.00	0.00	41	37	\N	\N	Efectivo	0	0
7053	129	1	12.889444	2.817832	2025-04-08 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Transferencia	0	0
7054	127	1	10.268837	2.982500	2025-04-11 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
7055	127	1	10.268837	2.982500	2025-04-08 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
7056	128	1	12.548771	2.786526	2025-04-11 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7057	127	1	10.268837	2.982500	2025-04-16 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7058	128	1	12.548771	2.786526	2025-04-23 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Transferencia	0	0
7059	129	1	12.889444	2.817832	2025-04-21 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7060	128	1	12.548771	2.786526	2025-04-19 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7061	128	1	12.548771	2.786526	2025-04-09 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7062	128	1	12.548771	2.786526	2025-04-07 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Tarjeta	0	0
7063	129	2	25.778888	5.635663	2025-04-05 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Tarjeta	0	0
7064	127	1	10.268837	2.982500	2025-04-10 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7065	127	1	10.268837	2.982500	2025-04-01 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7066	127	2	20.537675	5.965000	2025-04-04 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7067	128	1	12.548771	2.786526	2025-04-11 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Transferencia	0	0
7068	128	1	12.548771	2.786526	2025-04-23 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7069	128	1	12.548771	2.786526	2025-04-17 18:17:53.605635	26	0.00	0.00	39	37	\N	\N	Efectivo	0	0
4307	90	5	25.000000	4.471610	2026-01-11 18:55:57.207416	3	0.00	0.00	\N	\N	\N	\N	Efectivo	0	0
4291	12	1	4.500000	2.060000	2025-12-23 05:13:05.021048	10	0.00	0.00	\N	13	1688992e		Efectivo	0.0	0.0
4292	13	4	18.000000	8.240000	2025-12-23 05:14:01.574861	10	0.00	0.00	\N	13	50d449d5		Efectivo	0.0	0.0
4293	12	3	13.500000	6.180000	2025-12-23 05:14:01.574861	10	0.00	0.00	\N	13	50d449d5		Efectivo	0.0	0.0
4294	78	2	9.000000	0.000000	2025-12-23 05:14:01.574861	10	0.00	0.00	\N	13	50d449d5		Efectivo	0.0	0.0
4295	79	2	9.000000	0.000000	2025-12-23 05:14:01.574861	10	0.00	0.00	\N	13	50d449d5		Efectivo	0.0	0.0
4308	82	2	10.000000	3.944020	2026-01-11 18:56:11.379031	3	0.00	0.00	\N	\N	\N	\N	Efectivo	0	0
4362	79	1	5.000000	0.000000	2026-01-18 11:25:46.028	10	0.00	0.00	\N	17	d2fe4d13		Tarjeta	0.0	0.0
7070	127	1	10.268837	2.982500	2025-04-23 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
7071	128	1	12.548771	2.786526	2025-04-16 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7072	127	1	10.268837	2.982500	2025-03-29 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Tarjeta	0	0
7073	128	1	12.548771	2.786526	2025-04-27 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Efectivo	0	0
7074	128	1	12.548771	2.786526	2025-05-22 18:17:53.605635	26	0.00	0.00	38	37	\N	\N	Efectivo	0	0
7075	128	2	25.097542	5.573051	2025-04-27 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7076	129	1	12.889444	2.817832	2025-05-07 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
7077	128	1	12.548771	2.786526	2025-05-19 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7078	129	1	12.889444	2.817832	2025-05-12 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7079	128	1	12.548771	2.786526	2025-05-04 18:17:53.605635	26	0.00	0.00	40	37	\N	\N	Efectivo	0	0
7080	129	1	12.889444	2.817832	2025-05-10 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Efectivo	0	0
7081	127	2	20.537675	5.965000	2025-05-16 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Transferencia	0	0
7082	128	1	12.548771	2.786526	2025-05-10 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
7083	128	1	12.548771	2.786526	2025-05-11 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Efectivo	0	0
7084	129	2	25.778888	5.635663	2025-04-30 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Efectivo	0	0
7085	128	1	12.548771	2.786526	2025-05-24 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7086	129	1	12.889444	2.817832	2025-06-23 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7087	129	1	12.889444	2.817832	2025-06-13 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7088	128	1	12.548771	2.786526	2025-06-17 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7089	128	1	12.548771	2.786526	2025-05-31 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Tarjeta	0	0
7090	128	1	12.548771	2.786526	2025-06-22 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Transferencia	0	0
7091	127	2	20.537675	5.965000	2025-06-11 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Transferencia	0	0
7092	129	1	12.889444	2.817832	2025-06-01 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Efectivo	0	0
7093	127	2	20.537675	5.965000	2025-06-07 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Tarjeta	0	0
7094	129	1	12.889444	2.817832	2025-06-05 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Transferencia	0	0
7095	129	1	12.889444	2.817832	2025-06-11 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7096	129	1	12.889444	2.817832	2025-05-30 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Transferencia	0	0
7097	129	1	12.889444	2.817832	2025-05-28 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7098	129	2	25.778888	5.635663	2025-06-22 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7099	128	1	12.548771	2.786526	2025-06-09 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
7100	128	1	12.548771	2.786526	2025-05-31 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7101	128	1	12.548771	2.786526	2025-05-31 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Efectivo	0	0
7102	128	1	12.548771	2.786526	2025-06-05 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7103	127	1	10.268837	2.982500	2025-06-05 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7104	129	1	12.889444	2.817832	2025-06-04 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7105	129	1	12.889444	2.817832	2025-06-16 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Tarjeta	0	0
7106	128	1	12.548771	2.786526	2025-06-03 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
7107	129	2	25.778888	5.635663	2025-06-23 18:17:53.605635	26	0.00	0.00	40	37	\N	\N	Efectivo	0	0
7108	128	1	12.548771	2.786526	2025-06-01 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7109	127	1	10.268837	2.982500	2025-06-08 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Transferencia	0	0
7110	128	1	12.548771	2.786526	2025-06-15 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7111	128	1	12.548771	2.786526	2025-06-02 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7112	128	1	12.548771	2.786526	2025-06-14 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7113	128	1	12.548771	2.786526	2025-05-29 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Tarjeta	0	0
7114	129	2	25.778888	5.635663	2025-06-02 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
7115	128	1	12.548771	2.786526	2025-06-08 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Efectivo	0	0
7116	127	1	10.268837	2.982500	2025-06-22 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
7117	127	1	10.268837	2.982500	2025-05-29 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Transferencia	0	0
7118	128	1	12.548771	2.786526	2025-06-11 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7119	128	1	12.548771	2.786526	2025-06-19 18:17:53.605635	26	0.00	0.00	38	37	\N	\N	Efectivo	0	0
7120	129	1	12.889444	2.817832	2025-06-20 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
7121	129	1	12.889444	2.817832	2025-06-17 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Transferencia	0	0
7122	128	1	12.548771	2.786526	2025-05-27 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7123	128	1	12.548771	2.786526	2025-06-16 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7124	129	1	12.889444	2.817832	2025-06-11 18:17:53.605635	26	0.00	0.00	42	37	\N	\N	Efectivo	0	0
7125	129	1	12.889444	2.817832	2025-06-16 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7126	128	1	12.548771	2.786526	2025-06-01 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Tarjeta	0	0
7127	127	1	10.268837	2.982500	2025-05-30 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7128	127	2	20.537675	5.965000	2025-06-12 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7129	129	2	25.778888	5.635663	2025-06-15 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Tarjeta	0	0
7130	129	1	12.889444	2.817832	2025-06-04 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Transferencia	0	0
7131	128	5	62.743854	13.932628	2025-06-23 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
4309	82	1	5.000000	1.972010	2026-01-11 18:56:32.979353	3	0.00	0.00	\N	\N	\N	\N	Efectivo	0	0
4296	13	2	9.000000	4.120000	2025-12-23 05:14:27.578652	10	0.00	0.00	\N	13	c3fb22e8		Efectivo	0.0	0.0
4297	14	1	4.500000	2.060000	2025-12-23 05:14:27.578652	10	0.00	0.00	\N	13	c3fb22e8		Efectivo	0.0	0.0
4363	12	1	5.000000	2.060000	2026-01-18 11:31:16.889	10	0.00	0.00	\N	17	bd1da404		Tarjeta	0.0	0.0
7132	128	1	12.548771	2.786526	2025-06-17 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7133	129	1	12.889444	2.817832	2025-05-27 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7134	129	2	25.778888	5.635663	2025-06-08 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7135	127	1	10.268837	2.982500	2025-05-30 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7136	129	1	12.889444	2.817832	2025-06-21 18:17:53.605635	26	0.00	0.00	39	37	\N	\N	Efectivo	0	0
7137	128	1	12.548771	2.786526	2025-06-22 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Transferencia	0	0
7138	127	1	10.268837	2.982500	2025-06-04 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7139	128	2	25.097542	5.573051	2025-06-03 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7140	127	1	10.268837	2.982500	2025-06-22 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Transferencia	0	0
7141	127	1	10.268837	2.982500	2025-06-18 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Tarjeta	0	0
7142	129	1	12.889444	2.817832	2025-06-04 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7143	129	1	12.889444	2.817832	2025-06-17 18:17:53.605635	26	0.00	0.00	38	37	\N	\N	Efectivo	0	0
7144	128	5	62.743854	13.932628	2025-06-23 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7145	128	2	25.097542	5.573051	2025-06-22 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
7146	128	1	12.548771	2.786526	2025-06-15 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Transferencia	0	0
7147	127	1	10.268837	2.982500	2025-06-22 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Efectivo	0	0
7148	129	1	12.889444	2.817832	2025-06-16 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7149	128	1	12.548771	2.786526	2025-05-31 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7150	129	1	12.889444	2.817832	2025-06-09 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Tarjeta	0	0
7151	128	1	12.548771	2.786526	2025-05-29 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7152	127	1	10.268837	2.982500	2025-06-22 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7153	129	1	12.889444	2.817832	2025-06-04 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7154	127	1	10.268837	2.982500	2025-06-18 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7155	127	1	10.268837	2.982500	2025-06-16 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7156	128	1	12.548771	2.786526	2025-05-31 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7157	128	1	12.548771	2.786526	2025-06-17 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7158	129	1	12.889444	2.817832	2025-06-13 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7159	127	1	10.268837	2.982500	2025-06-06 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7160	127	1	10.268837	2.982500	2025-06-06 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
7161	129	1	12.889444	2.817832	2025-06-23 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7162	128	1	12.548771	2.786526	2025-05-27 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7163	128	1	12.548771	2.786526	2025-06-13 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Tarjeta	0	0
7164	128	1	12.548771	2.786526	2025-06-05 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7165	127	2	20.537675	5.965000	2025-06-04 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7166	128	1	12.548771	2.786526	2025-06-16 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Tarjeta	0	0
7167	129	1	12.889444	2.817832	2025-06-09 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7168	128	1	12.548771	2.786526	2025-06-13 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7169	127	1	10.268837	2.982500	2025-05-30 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7170	129	1	12.889444	2.817832	2025-05-27 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7171	128	1	12.548771	2.786526	2025-06-19 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Transferencia	0	0
7172	129	1	12.889444	2.817832	2025-06-16 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Transferencia	0	0
7173	128	1	12.548771	2.786526	2025-06-11 18:17:53.605635	26	0.00	0.00	40	37	\N	\N	Efectivo	0	0
7174	128	1	12.548771	2.786526	2025-05-27 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7175	129	1	12.889444	2.817832	2025-06-06 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7176	129	1	12.889444	2.817832	2025-06-22 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Efectivo	0	0
7177	128	1	12.548771	2.786526	2025-06-19 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7178	129	1	12.889444	2.817832	2025-05-29 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7179	127	2	20.537675	5.965000	2025-06-16 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Tarjeta	0	0
7180	128	1	12.548771	2.786526	2025-06-07 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Transferencia	0	0
7181	128	2	25.097542	5.573051	2025-06-08 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7182	129	1	12.889444	2.817832	2025-05-29 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7183	129	1	12.889444	2.817832	2025-07-13 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7184	129	1	12.889444	2.817832	2025-07-11 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7185	129	1	12.889444	2.817832	2025-07-01 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7186	128	1	12.548771	2.786526	2025-06-29 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7187	127	2	20.537675	5.965000	2025-06-29 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Transferencia	0	0
7188	129	2	25.778888	5.635663	2025-07-12 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7189	129	2	25.778888	5.635663	2025-07-08 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Transferencia	0	0
7190	129	2	25.778888	5.635663	2025-07-14 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7191	127	1	10.268837	2.982500	2025-06-28 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
7192	129	1	12.889444	2.817832	2025-06-26 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Transferencia	0	0
7193	129	1	12.889444	2.817832	2025-06-30 18:17:53.605635	26	0.00	0.00	40	37	\N	\N	Efectivo	0	0
7194	128	1	12.548771	2.786526	2025-07-20 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7195	127	1	10.268837	2.982500	2025-06-30 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7196	127	1	10.268837	2.982500	2025-07-02 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7197	129	1	12.889444	2.817832	2025-07-05 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
4310	108	1	25.000000	10.000000	2026-01-12 10:49:29.504	13	0.00	0.00	\N	6	9edc38fe		Transferencia	0.0	0.0
4311	103	1	5.600000	3.500000	2026-01-12 10:49:29.504	13	0.00	0.00	\N	6	9edc38fe		Transferencia	0.0	0.0
4364	13	9	45.000000	18.540000	2026-01-18 19:12:17.195578	10	0.00	0.00	\N	17	30b239fd		Tarjeta	0.0	0.0
4365	78	15	75.000000	0.000000	2026-01-18 19:12:17.195578	10	0.00	0.00	\N	17	30b239fd		Tarjeta	0.0	0.0
4366	12	11	55.000000	22.660000	2026-01-18 19:12:17.195578	10	0.00	0.00	\N	17	30b239fd		Tarjeta	0.0	0.0
4367	79	14	70.000000	0.000000	2026-01-18 19:12:17.195578	10	0.00	0.00	\N	17	30b239fd		Tarjeta	0.0	0.0
4368	14	7	35.000000	14.420000	2026-01-18 19:12:17.195578	10	0.00	0.00	\N	17	30b239fd		Tarjeta	0.0	0.0
7198	129	1	12.889444	2.817832	2025-07-06 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7199	129	1	12.889444	2.817832	2025-06-27 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Transferencia	0	0
7200	127	1	10.268837	2.982500	2025-06-30 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7201	127	1	10.268837	2.982500	2025-07-17 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Tarjeta	0	0
7202	129	1	12.889444	2.817832	2025-07-20 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Transferencia	0	0
7203	128	1	12.548771	2.786526	2025-07-06 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
7204	127	1	10.268837	2.982500	2025-07-18 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7205	127	1	10.268837	2.982500	2025-07-03 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7206	128	2	25.097542	5.573051	2025-07-13 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Tarjeta	0	0
7207	129	2	25.778888	5.635663	2025-07-08 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7208	128	1	12.548771	2.786526	2025-07-20 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7209	129	1	12.889444	2.817832	2025-06-26 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7210	129	1	12.889444	2.817832	2025-07-23 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7211	129	1	12.889444	2.817832	2025-07-02 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7212	129	1	12.889444	2.817832	2025-06-26 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7213	127	1	10.268837	2.982500	2025-06-30 18:17:53.605635	26	0.00	0.00	41	37	\N	\N	Efectivo	0	0
7214	128	5	62.743854	13.932628	2025-07-10 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
7215	127	1	10.268837	2.982500	2025-07-07 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Efectivo	0	0
7216	127	1	10.268837	2.982500	2025-07-03 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7217	129	2	25.778888	5.635663	2025-07-22 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7218	129	1	12.889444	2.817832	2025-07-07 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7219	129	1	12.889444	2.817832	2025-06-30 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7220	127	1	10.268837	2.982500	2025-07-01 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7221	128	1	12.548771	2.786526	2025-07-05 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
7222	127	1	10.268837	2.982500	2025-07-08 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Tarjeta	0	0
7223	129	1	12.889444	2.817832	2025-06-29 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7224	127	1	10.268837	2.982500	2025-07-07 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7225	128	2	25.097542	5.573051	2025-07-02 18:17:53.605635	26	0.00	0.00	41	37	\N	\N	Tarjeta	0	0
7226	128	1	12.548771	2.786526	2025-07-09 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Tarjeta	0	0
7227	127	1	10.268837	2.982500	2025-07-22 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7228	128	1	12.548771	2.786526	2025-07-05 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Transferencia	0	0
7229	128	1	12.548771	2.786526	2025-07-19 18:17:53.605635	26	0.00	0.00	40	37	\N	\N	Efectivo	0	0
7230	128	1	12.548771	2.786526	2025-06-26 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Tarjeta	0	0
7231	129	1	12.889444	2.817832	2025-07-03 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7232	127	1	10.268837	2.982500	2025-06-26 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Transferencia	0	0
7233	128	1	12.548771	2.786526	2025-07-12 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Tarjeta	0	0
7234	127	2	20.537675	5.965000	2025-07-15 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7235	128	1	12.548771	2.786526	2025-07-05 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7236	127	1	10.268837	2.982500	2025-07-02 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Transferencia	0	0
7237	127	1	10.268837	2.982500	2025-07-20 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Transferencia	0	0
7238	128	2	25.097542	5.573051	2025-07-17 18:17:53.605635	26	0.00	0.00	39	37	\N	\N	Tarjeta	0	0
7239	127	2	20.537675	5.965000	2025-07-12 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Transferencia	0	0
7240	128	5	62.743854	13.932628	2025-07-13 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7241	128	1	12.548771	2.786526	2025-07-13 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7242	128	2	25.097542	5.573051	2025-07-17 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7243	129	1	12.889444	2.817832	2025-07-03 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7244	127	1	10.268837	2.982500	2025-06-27 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
7245	129	1	12.889444	2.817832	2025-07-08 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Transferencia	0	0
7246	127	1	10.268837	2.982500	2025-06-28 18:17:53.605635	26	0.00	0.00	41	37	\N	\N	Efectivo	0	0
7247	128	1	12.548771	2.786526	2025-07-01 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7248	129	1	12.889444	2.817832	2025-07-20 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7249	128	1	12.548771	2.786526	2025-06-29 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7250	129	2	25.778888	5.635663	2025-06-26 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Tarjeta	0	0
7251	128	1	12.548771	2.786526	2025-06-28 18:17:53.605635	26	0.00	0.00	39	37	\N	\N	Transferencia	0	0
7252	127	2	20.537675	5.965000	2025-07-21 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Tarjeta	0	0
7253	127	2	20.537675	5.965000	2025-07-07 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7254	129	1	12.889444	2.817832	2025-06-28 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7255	128	1	12.548771	2.786526	2025-07-02 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
7256	128	1	12.548771	2.786526	2025-07-18 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7257	127	1	10.268837	2.982500	2025-07-09 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7258	127	1	10.268837	2.982500	2025-07-18 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Tarjeta	0	0
7259	127	1	10.268837	2.982500	2025-07-20 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
7260	129	1	12.889444	2.817832	2025-07-14 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
4312	112	5	62.500000	25.000000	2026-01-12 16:54:41.088305	13	0.00	0.00	\N	6	0dd22db3		Tarjeta	0.0	0.0
4369	103	1	5.600000	3.500000	2026-01-19 11:44:25.628406	13	0.00	0.00	\N	6	277908ae		Tarjeta	0.0	0.0
7261	129	2	25.778888	5.635663	2025-06-27 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7262	129	1	12.889444	2.817832	2025-07-17 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7263	128	1	12.548771	2.786526	2025-06-26 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Tarjeta	0	0
7264	127	1	10.268837	2.982500	2025-07-16 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7265	127	1	10.268837	2.982500	2025-06-29 18:17:53.605635	26	0.00	0.00	38	37	\N	\N	Transferencia	0	0
7266	129	1	12.889444	2.817832	2025-07-11 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Tarjeta	0	0
7267	128	5	62.743854	13.932628	2025-07-12 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Transferencia	0	0
7268	128	1	12.548771	2.786526	2025-07-13 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7269	128	2	25.097542	5.573051	2025-07-07 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
7270	127	1	10.268837	2.982500	2025-07-22 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7271	127	1	10.268837	2.982500	2025-06-26 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
7272	129	1	12.889444	2.817832	2025-07-12 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
7273	129	1	12.889444	2.817832	2025-07-10 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Tarjeta	0	0
7274	129	1	12.889444	2.817832	2025-07-02 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7275	128	1	12.548771	2.786526	2025-07-05 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7276	128	2	25.097542	5.573051	2025-07-06 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7277	127	1	10.268837	2.982500	2025-07-17 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Transferencia	0	0
7278	127	1	10.268837	2.982500	2025-07-09 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Tarjeta	0	0
7279	127	1	10.268837	2.982500	2025-07-16 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
7280	128	1	12.548771	2.786526	2025-07-18 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Tarjeta	0	0
7281	127	1	10.268837	2.982500	2025-07-15 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Tarjeta	0	0
7282	128	1	12.548771	2.786526	2025-07-05 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7283	128	2	25.097542	5.573051	2025-07-18 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7284	127	1	10.268837	2.982500	2025-07-08 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Transferencia	0	0
7285	128	5	62.743854	13.932628	2025-07-20 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7286	128	1	12.548771	2.786526	2025-08-18 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7287	128	1	12.548771	2.786526	2025-08-04 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7288	127	2	20.537675	5.965000	2025-08-12 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7289	129	1	12.889444	2.817832	2025-08-20 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7290	128	1	12.548771	2.786526	2025-08-17 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7291	127	1	10.268837	2.982500	2025-08-13 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7292	128	1	12.548771	2.786526	2025-08-15 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
7293	127	1	10.268837	2.982500	2025-08-02 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Transferencia	0	0
7294	127	1	10.268837	2.982500	2025-08-10 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
7295	129	1	12.889444	2.817832	2025-08-07 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Transferencia	0	0
7296	128	1	12.548771	2.786526	2025-08-03 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7297	127	5	51.344187	14.912500	2025-07-31 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7298	129	1	12.889444	2.817832	2025-07-26 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
7299	129	1	12.889444	2.817832	2025-08-06 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Efectivo	0	0
7300	128	1	12.548771	2.786526	2025-08-15 18:17:53.605635	26	0.00	0.00	42	37	\N	\N	Efectivo	0	0
7301	128	2	25.097542	5.573051	2025-08-20 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7302	128	2	25.097542	5.573051	2025-08-06 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Tarjeta	0	0
7303	127	1	10.268837	2.982500	2025-08-09 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7304	128	1	12.548771	2.786526	2025-08-14 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Tarjeta	0	0
7305	129	1	12.889444	2.817832	2025-08-14 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7306	129	1	12.889444	2.817832	2025-08-11 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7307	128	1	12.548771	2.786526	2025-08-20 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7308	128	1	12.548771	2.786526	2025-07-29 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7309	129	1	12.889444	2.817832	2025-08-07 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7310	128	1	12.548771	2.786526	2025-08-01 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
7311	129	1	12.889444	2.817832	2025-08-11 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Tarjeta	0	0
7312	128	1	12.548771	2.786526	2025-08-13 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
7313	128	2	25.097542	5.573051	2025-08-11 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7314	129	1	12.889444	2.817832	2025-08-14 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7315	127	1	10.268837	2.982500	2025-08-09 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Efectivo	0	0
7316	128	1	12.548771	2.786526	2025-08-15 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Efectivo	0	0
7317	127	1	10.268837	2.982500	2025-08-22 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7318	127	1	10.268837	2.982500	2025-07-31 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7319	129	1	12.889444	2.817832	2025-07-27 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Tarjeta	0	0
7320	128	1	12.548771	2.786526	2025-07-29 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7321	127	2	20.537675	5.965000	2025-07-26 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7322	129	1	12.889444	2.817832	2025-08-17 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7323	129	1	12.889444	2.817832	2025-08-01 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7324	128	1	12.548771	2.786526	2025-08-18 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7325	127	1	10.268837	2.982500	2025-08-06 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7326	127	2	20.537675	5.965000	2025-08-17 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7327	127	1	10.268837	2.982500	2025-08-09 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Transferencia	0	0
7328	128	2	25.097542	5.573051	2025-07-26 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
4313	14	9	40.500000	18.540000	2026-01-18 01:13:57.31433	10	0.00	0.00	\N	13	a4974565		Efectivo	0.0	0.0
4314	13	11	49.500000	22.660000	2026-01-18 01:13:57.31433	10	0.00	0.00	\N	13	a4974565		Efectivo	0.0	0.0
4315	78	2	9.000000	0.000000	2026-01-18 01:13:57.31433	10	0.00	0.00	\N	13	a4974565		Efectivo	0.0	0.0
4316	12	8	36.000000	16.480000	2026-01-18 01:13:57.31433	10	0.00	0.00	\N	13	a4974565		Efectivo	0.0	0.0
4317	79	12	54.000000	0.000000	2026-01-18 01:13:57.31433	10	0.00	0.00	\N	13	a4974565		Efectivo	0.0	0.0
7329	127	2	20.537675	5.965000	2025-08-06 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7330	127	1	10.268837	2.982500	2025-08-10 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7331	128	2	25.097542	5.573051	2025-07-26 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Tarjeta	0	0
7332	127	1	10.268837	2.982500	2025-07-29 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7333	127	1	10.268837	2.982500	2025-08-17 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7334	129	2	25.778888	5.635663	2025-07-28 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Transferencia	0	0
7335	128	1	12.548771	2.786526	2025-08-09 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7336	127	1	10.268837	2.982500	2025-07-31 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7337	127	2	20.537675	5.965000	2025-07-28 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7338	128	5	62.743854	13.932628	2025-07-29 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7339	127	1	10.268837	2.982500	2025-08-22 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7340	128	1	12.548771	2.786526	2025-08-20 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7341	128	1	12.548771	2.786526	2025-08-11 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7342	128	1	12.548771	2.786526	2025-08-05 18:17:53.605635	26	0.00	0.00	38	37	\N	\N	Transferencia	0	0
7343	129	1	12.889444	2.817832	2025-08-11 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7344	128	2	25.097542	5.573051	2025-08-20 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Tarjeta	0	0
7345	128	5	62.743854	13.932628	2025-08-09 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7346	128	1	12.548771	2.786526	2025-08-13 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7347	129	1	12.889444	2.817832	2025-08-14 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7348	127	1	10.268837	2.982500	2025-08-05 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Tarjeta	0	0
7349	128	1	12.548771	2.786526	2025-07-29 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7350	129	1	12.889444	2.817832	2025-07-30 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7351	127	1	10.268837	2.982500	2025-08-03 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7352	129	1	12.889444	2.817832	2025-08-13 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7353	127	1	10.268837	2.982500	2025-08-21 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Transferencia	0	0
7354	127	1	10.268837	2.982500	2025-08-16 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Tarjeta	0	0
7355	127	1	10.268837	2.982500	2025-08-13 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7356	128	2	25.097542	5.573051	2025-08-10 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Tarjeta	0	0
7357	128	1	12.548771	2.786526	2025-08-13 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
7358	127	1	10.268837	2.982500	2025-08-22 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7359	128	1	12.548771	2.786526	2025-08-21 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7360	128	1	12.548771	2.786526	2025-08-12 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7361	128	1	12.548771	2.786526	2025-08-05 18:17:53.605635	26	0.00	0.00	38	37	\N	\N	Efectivo	0	0
7362	127	1	10.268837	2.982500	2025-08-21 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7363	129	1	12.889444	2.817832	2025-08-01 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7364	129	1	12.889444	2.817832	2025-08-09 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7365	129	1	12.889444	2.817832	2025-08-15 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Tarjeta	0	0
7366	129	1	12.889444	2.817832	2025-07-26 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Tarjeta	0	0
7367	128	1	12.548771	2.786526	2025-08-18 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Transferencia	0	0
7368	127	1	10.268837	2.982500	2025-07-30 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7369	127	1	10.268837	2.982500	2025-07-30 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Transferencia	0	0
7370	129	1	12.889444	2.817832	2025-08-10 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7371	127	1	10.268837	2.982500	2025-09-09 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
7372	128	2	25.097542	5.573051	2025-09-20 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7373	127	1	10.268837	2.982500	2025-09-19 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7374	127	1	10.268837	2.982500	2025-09-08 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7375	129	1	12.889444	2.817832	2025-09-17 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Efectivo	0	0
7376	127	1	10.268837	2.982500	2025-09-03 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7377	128	1	12.548771	2.786526	2025-09-07 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7378	127	1	10.268837	2.982500	2025-09-19 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7379	128	1	12.548771	2.786526	2025-09-19 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Transferencia	0	0
7380	127	5	51.344187	14.912500	2025-08-26 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7381	127	1	10.268837	2.982500	2025-08-26 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Transferencia	0	0
7382	127	1	10.268837	2.982500	2025-09-20 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7383	128	1	12.548771	2.786526	2025-09-20 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7384	129	1	12.889444	2.817832	2025-08-29 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7385	129	1	12.889444	2.817832	2025-09-05 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7386	128	1	12.548771	2.786526	2025-09-10 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7387	127	1	10.268837	2.982500	2025-09-15 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Transferencia	0	0
7388	129	1	12.889444	2.817832	2025-09-03 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7389	127	1	10.268837	2.982500	2025-08-25 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7390	129	1	12.889444	2.817832	2025-09-13 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7391	129	2	25.778888	5.635663	2025-08-25 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7392	128	1	12.548771	2.786526	2025-09-21 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7393	129	1	12.889444	2.817832	2025-08-26 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
4258	104	5	15.000000	6.361100	2025-12-16 20:50:53.005011	13	0.00	0.53	\N	6	ca0944a2	Recargo Pago (3.5%): $0.53 [Absorbido]	Tarjeta	0.0	0.0
4318	13	5	25.000000	10.300000	2026-01-18 15:10:04.742794	10	0.00	0.00	\N	17	09c909c7		Tarjeta	0.0	0.0
4319	14	5	25.000000	10.300000	2026-01-18 15:10:04.742794	10	0.00	0.00	\N	17	09c909c7		Tarjeta	0.0	0.0
7394	127	1	10.268837	2.982500	2025-08-30 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7395	128	1	12.548771	2.786526	2025-08-25 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Efectivo	0	0
7396	129	1	12.889444	2.817832	2025-09-05 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7397	129	2	25.778888	5.635663	2025-09-05 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Tarjeta	0	0
7398	128	1	12.548771	2.786526	2025-08-26 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7399	129	1	12.889444	2.817832	2025-08-26 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
7400	129	1	12.889444	2.817832	2025-09-04 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Transferencia	0	0
7401	127	1	10.268837	2.982500	2025-09-13 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7402	128	1	12.548771	2.786526	2025-09-05 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7403	127	1	10.268837	2.982500	2025-09-09 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Tarjeta	0	0
7404	129	1	12.889444	2.817832	2025-09-13 18:17:53.605635	26	0.00	0.00	41	37	\N	\N	Transferencia	0	0
7405	129	1	12.889444	2.817832	2025-09-12 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7406	127	1	10.268837	2.982500	2025-09-11 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7407	127	1	10.268837	2.982500	2025-09-19 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Tarjeta	0	0
7408	129	1	12.889444	2.817832	2025-09-19 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
7409	129	1	12.889444	2.817832	2025-09-19 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7410	129	2	25.778888	5.635663	2025-09-06 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7411	128	1	12.548771	2.786526	2025-08-30 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7412	129	2	25.778888	5.635663	2025-09-17 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Transferencia	0	0
7413	127	1	10.268837	2.982500	2025-09-08 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7414	129	1	12.889444	2.817832	2025-08-31 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Efectivo	0	0
7415	129	1	12.889444	2.817832	2025-09-05 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7416	128	1	12.548771	2.786526	2025-08-29 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Transferencia	0	0
7417	128	1	12.548771	2.786526	2025-09-10 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
7418	128	1	12.548771	2.786526	2025-08-31 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7419	129	1	12.889444	2.817832	2025-08-31 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7420	129	1	12.889444	2.817832	2025-09-08 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7421	128	1	12.548771	2.786526	2025-09-21 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7422	128	1	12.548771	2.786526	2025-08-29 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7423	129	1	12.889444	2.817832	2025-09-17 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7424	129	2	25.778888	5.635663	2025-09-21 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Tarjeta	0	0
7425	128	2	25.097542	5.573051	2025-09-21 18:17:53.605635	26	0.00	0.00	39	37	\N	\N	Efectivo	0	0
7426	128	1	12.548771	2.786526	2025-09-07 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Transferencia	0	0
7427	128	1	12.548771	2.786526	2025-08-28 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7428	129	1	12.889444	2.817832	2025-09-09 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7429	128	2	25.097542	5.573051	2025-09-08 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Tarjeta	0	0
7430	127	1	10.268837	2.982500	2025-09-19 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7431	127	1	10.268837	2.982500	2025-09-10 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
7432	127	1	10.268837	2.982500	2025-09-14 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7433	127	1	10.268837	2.982500	2025-09-01 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7434	127	1	10.268837	2.982500	2025-08-26 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7435	129	2	25.778888	5.635663	2025-09-02 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7436	127	1	10.268837	2.982500	2025-09-14 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Transferencia	0	0
7437	129	2	25.778888	5.635663	2025-08-26 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Tarjeta	0	0
7438	129	1	12.889444	2.817832	2025-09-18 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7439	128	1	12.548771	2.786526	2025-09-11 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7440	129	1	12.889444	2.817832	2025-09-20 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7441	127	2	20.537675	5.965000	2025-09-02 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7442	129	1	12.889444	2.817832	2025-09-15 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7443	129	1	12.889444	2.817832	2025-09-04 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Tarjeta	0	0
7444	128	1	12.548771	2.786526	2025-09-12 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7445	128	1	12.548771	2.786526	2025-09-05 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Tarjeta	0	0
7446	128	1	12.548771	2.786526	2025-08-28 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Efectivo	0	0
7447	128	1	12.548771	2.786526	2025-09-08 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Efectivo	0	0
7448	128	1	12.548771	2.786526	2025-09-02 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Efectivo	0	0
3394	45	2	45.000000	20.000000	2025-11-25 21:49:17.488186	13	5.00	1.44	\N	6	2244b4cb	\N	Efectivo	0	0
3395	46	1	10.800000	7.000000	2025-11-25 21:49:17.488186	13	1.20	0.35	\N	6	2244b4cb	\N	Efectivo	0	0
3396	41	1	4.500000	2.000000	2025-11-25 21:49:17.488186	13	0.50	0.14	\N	6	2244b4cb	\N	Efectivo	0	0
3761	46	1	11.900000	7.000000	2025-05-25 00:00:00	13	0.10	0.88	9	8	IMP-845b16d2	\N	Efectivo	0	0
3762	43	1	8.000000	2.000000	2025-05-25 00:00:00	13	0.00	0.36	9	8	IMP-845b16d2	\N	Efectivo	0	0
3763	44	1	40.000000	15.000000	2025-05-26 00:00:00	13	0.00	1.79	5	5	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3764	42	1	45.000000	10.000000	2025-05-27 00:00:00	13	0.00	1.32	6	7	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3765	44	1	39.950000	15.000000	2025-05-27 00:00:00	13	0.05	2.73	9	4	IMP-845b16d2	\N	Efectivo	0	0
3766	74	2	0.000000	2.000000	2025-05-28 00:00:00	13	0.00	1.81	8	6	IMP-845b16d2	\N	Efectivo	0	0
3767	46	1	12.000000	7.000000	2025-05-29 00:00:00	13	0.00	0.52	7	5	IMP-845b16d2	\N	Efectivo	0	0
3768	74	1	0.000000	1.000000	2025-05-29 00:00:00	13	0.00	1.73	8	5	IMP-845b16d2	\N	Efectivo	0	0
3769	46	1	12.000000	7.000000	2025-05-30 00:00:00	13	0.00	0.52	8	4	IMP-845b16d2	\N	Efectivo	0	0
4320	79	1	5.000000	0.000000	2026-01-18 09:10:04.351	10	0.00	0.00	\N	17	836dc222		Efectivo	0.0	0.0
3770	76	1	3.950000	3.000000	2025-05-31 00:00:00	13	0.05	0.21	5	8	IMP-845b16d2	\N	Efectivo	0	0
3771	74	2	0.000000	2.000000	2025-05-31 00:00:00	13	0.00	4.06	7	6	IMP-845b16d2	\N	Efectivo	0	0
3772	76	1	4.000000	3.000000	2025-06-01 00:00:00	13	0.00	0.19	8	3	IMP-845b16d2	\N	Efectivo	0	0
3773	46	1	12.000000	7.000000	2025-06-02 00:00:00	13	0.00	0.86	6	6	IMP-845b16d2	\N	Efectivo	0	0
3774	46	1	12.000000	7.000000	2025-06-02 00:00:00	13	0.00	0.64	6	8	IMP-845b16d2	\N	Efectivo	0	0
3775	76	1	4.000000	3.000000	2025-06-03 00:00:00	13	0.00	0.14	5	5	IMP-845b16d2	\N	Efectivo	0	0
3776	43	1	8.000000	2.000000	2025-06-03 00:00:00	13	0.00	0.13	5	8	IMP-845b16d2	\N	Efectivo	0	0
3777	74	1	0.000000	1.000000	2025-06-04 00:00:00	13	0.00	1.09	4	6	IMP-845b16d2	\N	Efectivo	0	0
3778	42	1	45.000000	10.000000	2025-06-05 00:00:00	13	0.00	1.31	9	8	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3779	46	1	12.000000	7.000000	2025-06-05 00:00:00	13	0.00	0.76	6	6	IMP-845b16d2	\N	Efectivo	0	0
3780	76	2	7.950000	6.000000	2025-06-06 00:00:00	13	0.05	0.10	4	6	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3781	42	1	44.950000	10.000000	2025-06-06 00:00:00	13	0.05	1.38	8	8	IMP-845b16d2	\N	Efectivo	0	0
3782	42	1	45.000000	10.000000	2025-06-07 00:00:00	13	0.00	1.13	5	4	IMP-845b16d2	\N	Efectivo	0	0
3783	42	2	90.000000	20.000000	2025-06-07 00:00:00	13	0.00	1.08	7	7	IMP-845b16d2	\N	Efectivo	0	0
3784	76	1	4.000000	3.000000	2025-06-07 00:00:00	13	0.00	0.06	5	5	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3785	43	1	7.900000	2.000000	2025-06-08 00:00:00	13	0.10	0.19	4	8	IMP-845b16d2	\N	Efectivo	0	0
3786	43	1	8.000000	2.000000	2025-06-08 00:00:00	13	0.00	0.32	7	8	IMP-845b16d2	\N	Efectivo	0	0
3787	74	1	0.000000	1.000000	2025-06-08 00:00:00	13	0.00	2.94	9	3	IMP-845b16d2	\N	Efectivo	0	0
3788	43	1	7.900000	2.000000	2025-06-08 00:00:00	13	0.10	0.37	6	8	IMP-845b16d2	\N	Efectivo	0	0
3789	42	1	45.000000	10.000000	2025-06-08 00:00:00	13	0.00	0.46	5	7	IMP-845b16d2	\N	Efectivo	0	0
3790	44	1	40.000000	15.000000	2025-06-09 00:00:00	13	0.00	2.42	4	4	IMP-845b16d2	\N	Efectivo	0	0
3791	46	1	12.000000	7.000000	2025-06-09 00:00:00	13	0.00	0.36	6	8	IMP-845b16d2	\N	Efectivo	0	0
3792	46	1	12.000000	7.000000	2025-06-10 00:00:00	13	0.00	0.60	7	7	IMP-845b16d2	\N	Efectivo	0	0
3793	76	1	3.950000	3.000000	2025-06-10 00:00:00	13	0.05	0.14	8	4	IMP-845b16d2	\N	Efectivo	0	0
3794	46	1	12.000000	7.000000	2025-06-10 00:00:00	13	0.00	1.22	5	5	IMP-845b16d2	\N	Efectivo	0	0
3795	43	1	7.950000	2.000000	2025-06-10 00:00:00	13	0.05	0.32	9	4	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3796	44	1	40.000000	15.000000	2025-06-10 00:00:00	13	0.00	0.80	4	4	IMP-845b16d2	\N	Efectivo	0	0
3797	46	1	12.000000	7.000000	2025-06-11 00:00:00	13	0.00	0.87	4	8	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3798	44	1	40.000000	15.000000	2025-06-11 00:00:00	13	0.00	1.54	9	5	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3799	74	1	0.000000	1.000000	2025-06-12 00:00:00	13	0.00	0.88	9	8	IMP-845b16d2	\N	Efectivo	0	0
3800	44	1	40.000000	15.000000	2025-06-12 00:00:00	13	0.00	1.31	9	7	IMP-845b16d2	\N	Efectivo	0	0
3801	74	1	0.000000	1.000000	2025-06-13 00:00:00	13	0.00	1.60	6	3	IMP-845b16d2	\N	Efectivo	0	0
3802	46	1	11.900000	7.000000	2025-06-13 00:00:00	13	0.10	0.90	4	7	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3803	42	1	45.000000	10.000000	2025-06-14 00:00:00	13	0.00	1.75	8	7	IMP-845b16d2	\N	Efectivo	0	0
3804	74	1	0.000000	1.000000	2025-06-14 00:00:00	13	0.00	3.28	9	4	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3805	74	1	0.000000	1.000000	2025-06-14 00:00:00	13	0.05	1.66	7	6	IMP-845b16d2	\N	Efectivo	0	0
3806	43	1	7.900000	2.000000	2025-06-14 00:00:00	13	0.10	0.33	8	4	IMP-845b16d2	\N	Efectivo	0	0
3807	44	1	39.950000	15.000000	2025-06-15 00:00:00	13	0.05	2.04	9	3	IMP-845b16d2	\N	Efectivo	0	0
3808	43	1	8.000000	2.000000	2025-06-16 00:00:00	13	0.00	0.19	8	7	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3809	44	1	40.000000	15.000000	2025-06-16 00:00:00	13	0.00	1.37	8	3	IMP-845b16d2	\N	Efectivo	0	0
3810	76	1	4.000000	3.000000	2025-06-16 00:00:00	13	0.00	0.09	9	8	IMP-845b16d2	\N	Efectivo	0	0
3811	44	1	40.000000	15.000000	2025-06-19 00:00:00	13	0.00	1.51	9	4	IMP-845b16d2	\N	Efectivo	0	0
3812	44	3	120.000000	45.000000	2025-06-19 00:00:00	13	0.00	3.71	4	5	IMP-845b16d2	\N	Efectivo	0	0
3813	76	1	4.000000	3.000000	2025-06-19 00:00:00	13	0.00	0.13	9	7	IMP-845b16d2	\N	Efectivo	0	0
3814	46	1	12.000000	7.000000	2025-06-19 00:00:00	13	0.00	0.52	6	8	IMP-845b16d2	\N	Efectivo	0	0
3815	42	1	45.000000	10.000000	2025-06-20 00:00:00	13	0.00	1.77	4	4	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3816	44	1	40.000000	15.000000	2025-06-20 00:00:00	13	0.00	2.35	9	5	IMP-845b16d2	\N	Efectivo	0	0
3817	42	1	45.000000	10.000000	2025-06-22 00:00:00	13	0.00	0.96	9	8	IMP-845b16d2	\N	Efectivo	0	0
3818	76	2	8.000000	6.000000	2025-06-22 00:00:00	13	0.00	0.26	9	7	IMP-845b16d2	\N	Efectivo	0	0
3819	74	1	0.000000	1.000000	2025-06-22 00:00:00	13	0.00	1.88	6	5	IMP-845b16d2	\N	Efectivo	0	0
3820	76	1	3.950000	3.000000	2025-06-23 00:00:00	13	0.05	0.17	9	8	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3821	44	1	40.000000	15.000000	2025-06-26 00:00:00	13	0.00	2.28	8	6	IMP-845b16d2	\N	Efectivo	0	0
3822	43	1	7.950000	2.000000	2025-06-26 00:00:00	13	0.05	0.20	5	6	IMP-845b16d2	\N	Efectivo	0	0
3823	76	1	4.000000	3.000000	2025-06-28 00:00:00	13	0.00	0.06	8	7	IMP-845b16d2	\N	Efectivo	0	0
3824	46	1	11.900000	7.000000	2025-06-28 00:00:00	13	0.10	0.80	7	6	IMP-845b16d2	\N	Efectivo	0	0
3825	44	1	39.950000	15.000000	2025-06-28 00:00:00	13	0.05	1.17	8	5	IMP-845b16d2	\N	Efectivo	0	0
3826	74	2	0.000000	2.000000	2025-06-29 00:00:00	13	0.05	1.57	7	7	IMP-845b16d2	\N	Efectivo	0	0
3827	76	1	3.900000	3.000000	2025-06-29 00:00:00	13	0.10	0.14	8	4	IMP-845b16d2	\N	Efectivo	0	0
3828	76	1	4.000000	3.000000	2025-06-29 00:00:00	13	0.00	0.15	4	5	IMP-845b16d2	\N	Efectivo	0	0
3829	42	1	45.000000	10.000000	2025-06-30 00:00:00	13	0.00	2.25	6	7	IMP-845b16d2	\N	Efectivo	0	0
3830	42	1	44.950000	10.000000	2025-07-01 00:00:00	13	0.05	1.53	6	4	IMP-845b16d2	\N	Efectivo	0	0
3831	42	1	45.000000	10.000000	2025-07-01 00:00:00	13	0.00	1.91	4	6	IMP-845b16d2	\N	Efectivo	0	0
3832	76	1	3.950000	3.000000	2025-07-01 00:00:00	13	0.05	0.07	8	6	IMP-845b16d2	\N	Efectivo	0	0
3833	74	1	0.000000	1.000000	2025-07-04 00:00:00	13	0.00	3.56	4	6	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3834	76	1	4.000000	3.000000	2025-07-05 00:00:00	13	0.00	0.15	8	3	IMP-845b16d2	\N	Efectivo	0	0
3835	46	1	12.000000	7.000000	2025-07-05 00:00:00	13	0.00	0.81	7	7	IMP-845b16d2	\N	Efectivo	0	0
3836	76	1	4.000000	3.000000	2025-07-05 00:00:00	13	0.00	0.17	6	7	IMP-845b16d2	\N	Efectivo	0	0
3837	44	1	40.000000	15.000000	2025-07-07 00:00:00	13	0.00	0.67	4	4	IMP-845b16d2	\N	Efectivo	0	0
3838	46	1	11.950000	7.000000	2025-07-08 00:00:00	13	0.05	1.22	8	3	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3839	76	3	12.000000	9.000000	2025-07-09 00:00:00	13	0.00	0.31	7	7	IMP-845b16d2	\N	Efectivo	0	0
3840	76	1	4.000000	3.000000	2025-07-10 00:00:00	13	0.00	0.17	4	4	IMP-845b16d2	\N	Efectivo	0	0
3841	42	1	44.900000	10.000000	2025-07-10 00:00:00	13	0.10	2.07	9	8	IMP-845b16d2	\N	Efectivo	0	0
3842	44	1	40.000000	15.000000	2025-07-10 00:00:00	13	0.00	0.91	8	3	IMP-845b16d2	\N	Efectivo	0	0
3398	45	1	25.000000	10.000000	2025-11-25 22:23:26.60128	13	0.00	0.00	11	10	948bcf41	\N	Efectivo	0	0
3843	42	1	45.000000	10.000000	2025-07-12 00:00:00	13	0.00	1.97	5	7	IMP-845b16d2	\N	Efectivo	0	0
3844	42	1	45.000000	10.000000	2025-07-12 00:00:00	13	0.00	0.90	5	6	IMP-845b16d2	\N	Efectivo	0	0
3845	46	2	24.000000	14.000000	2025-07-13 00:00:00	13	0.00	0.98	9	6	IMP-845b16d2	\N	Efectivo	0	0
3846	44	1	40.000000	15.000000	2025-07-13 00:00:00	13	0.00	2.62	4	6	IMP-845b16d2	\N	Efectivo	0	0
3847	42	1	45.000000	10.000000	2025-07-13 00:00:00	13	0.00	2.13	6	7	IMP-845b16d2	\N	Efectivo	0	0
3848	76	1	4.000000	3.000000	2025-07-13 00:00:00	13	0.00	0.11	4	4	IMP-845b16d2	\N	Efectivo	0	0
3849	74	1	0.000000	1.000000	2025-07-14 00:00:00	13	0.10	2.82	6	7	IMP-845b16d2	\N	Efectivo	0	0
3850	42	1	44.900000	10.000000	2025-07-14 00:00:00	13	0.10	1.65	8	3	IMP-845b16d2	\N	Efectivo	0	0
3851	76	1	4.000000	3.000000	2025-07-15 00:00:00	13	0.00	0.22	7	7	IMP-845b16d2	\N	Efectivo	0	0
3852	42	1	44.950000	10.000000	2025-07-15 00:00:00	13	0.05	1.08	9	5	IMP-845b16d2	\N	Efectivo	0	0
3853	43	1	8.000000	2.000000	2025-07-16 00:00:00	13	0.00	0.15	7	3	IMP-845b16d2	\N	Efectivo	0	0
3854	76	1	4.000000	3.000000	2025-07-17 00:00:00	13	0.00	0.14	8	6	IMP-845b16d2	\N	Efectivo	0	0
3855	46	1	12.000000	7.000000	2025-07-17 00:00:00	13	0.00	0.78	6	4	IMP-845b16d2	\N	Efectivo	0	0
3856	44	1	39.900000	15.000000	2025-07-17 00:00:00	13	0.10	1.90	5	6	IMP-845b16d2	\N	Efectivo	0	0
3857	44	1	39.950000	15.000000	2025-07-17 00:00:00	13	0.05	0.94	6	7	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3858	44	2	79.900000	30.000000	2025-07-17 00:00:00	13	0.10	1.89	6	6	IMP-845b16d2	\N	Efectivo	0	0
3859	43	1	8.000000	2.000000	2025-07-17 00:00:00	13	0.00	0.36	9	4	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3860	44	1	40.000000	15.000000	2025-07-18 00:00:00	13	0.00	1.49	6	4	IMP-845b16d2	\N	Efectivo	0	0
3861	42	3	135.000000	30.000000	2025-07-19 00:00:00	13	0.00	3.13	8	7	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3862	46	1	11.900000	7.000000	2025-07-21 00:00:00	13	0.10	0.49	4	5	IMP-845b16d2	\N	Efectivo	0	0
3863	46	1	11.950000	7.000000	2025-07-22 00:00:00	13	0.05	1.20	6	7	IMP-845b16d2	\N	Efectivo	0	0
3864	46	1	11.950000	7.000000	2025-07-23 00:00:00	13	0.05	0.75	4	8	IMP-845b16d2	\N	Efectivo	0	0
3865	74	1	0.000000	1.000000	2025-07-23 00:00:00	13	0.00	3.10	7	4	IMP-845b16d2	\N	Efectivo	0	0
3866	44	1	40.000000	15.000000	2025-07-23 00:00:00	13	0.00	0.65	9	5	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3867	76	3	11.950000	9.000000	2025-07-23 00:00:00	13	0.05	0.53	5	7	IMP-845b16d2	\N	Efectivo	0	0
3868	76	1	4.000000	3.000000	2025-07-23 00:00:00	13	0.00	0.14	6	3	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3869	46	1	12.000000	7.000000	2025-07-24 00:00:00	13	0.00	0.43	5	4	IMP-845b16d2	\N	Efectivo	0	0
3870	46	1	12.000000	7.000000	2025-07-24 00:00:00	13	0.00	0.79	9	8	IMP-845b16d2	\N	Efectivo	0	0
3871	44	1	39.950000	15.000000	2025-07-24 00:00:00	13	0.05	1.09	5	8	IMP-845b16d2	\N	Efectivo	0	0
3872	76	1	4.000000	3.000000	2025-07-25 00:00:00	13	0.00	0.07	9	3	IMP-845b16d2	\N	Efectivo	0	0
3873	42	1	44.950000	10.000000	2025-07-25 00:00:00	13	0.05	1.32	4	4	IMP-845b16d2	\N	Efectivo	0	0
3874	74	3	0.000000	3.000000	2025-07-26 00:00:00	13	0.05	2.45	8	4	IMP-845b16d2	\N	Efectivo	0	0
3875	42	1	44.950000	10.000000	2025-07-26 00:00:00	13	0.05	2.15	8	4	IMP-845b16d2	\N	Efectivo	0	0
3876	76	1	4.000000	3.000000	2025-07-26 00:00:00	13	0.00	0.22	6	7	IMP-845b16d2	\N	Efectivo	0	0
3877	42	1	45.000000	10.000000	2025-07-26 00:00:00	13	0.00	1.96	4	6	IMP-845b16d2	\N	Efectivo	0	0
3878	46	1	11.900000	7.000000	2025-07-26 00:00:00	13	0.10	0.80	8	3	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3879	43	1	7.950000	2.000000	2025-07-26 00:00:00	13	0.05	0.14	9	8	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3880	43	1	8.000000	2.000000	2025-07-27 00:00:00	13	0.00	0.17	9	3	IMP-845b16d2	\N	Efectivo	0	0
3881	74	1	0.000000	1.000000	2025-07-27 00:00:00	13	0.05	2.58	9	5	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3882	46	1	12.000000	7.000000	2025-07-27 00:00:00	13	0.00	0.47	8	5	IMP-845b16d2	\N	Efectivo	0	0
3883	76	1	4.000000	3.000000	2025-07-27 00:00:00	13	0.00	0.20	4	5	IMP-845b16d2	\N	Efectivo	0	0
3884	76	1	4.000000	3.000000	2025-07-28 00:00:00	13	0.00	0.05	5	8	IMP-845b16d2	\N	Efectivo	0	0
3885	42	1	44.950000	10.000000	2025-07-28 00:00:00	13	0.05	1.00	7	4	IMP-845b16d2	\N	Efectivo	0	0
3886	44	3	120.000000	45.000000	2025-07-28 00:00:00	13	0.00	4.72	4	7	IMP-845b16d2	\N	Efectivo	0	0
3887	43	1	7.950000	2.000000	2025-07-28 00:00:00	13	0.05	0.21	7	5	IMP-845b16d2	\N	Efectivo	0	0
3888	74	1	0.000000	1.000000	2025-07-29 00:00:00	13	0.00	1.99	6	8	IMP-845b16d2	\N	Efectivo	0	0
3889	42	1	44.950000	10.000000	2025-07-29 00:00:00	13	0.05	2.03	9	3	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3890	43	1	8.000000	2.000000	2025-07-29 00:00:00	13	0.00	0.12	9	5	IMP-845b16d2	\N	Efectivo	0	0
3891	76	1	4.000000	3.000000	2025-07-29 00:00:00	13	0.00	0.08	8	8	IMP-845b16d2	\N	Efectivo	0	0
3892	42	1	45.000000	10.000000	2025-07-29 00:00:00	13	0.00	1.65	9	5	IMP-845b16d2	\N	Efectivo	0	0
3893	42	1	45.000000	10.000000	2025-07-30 00:00:00	13	0.00	1.46	5	7	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3894	44	1	40.000000	15.000000	2025-08-01 00:00:00	13	0.00	0.92	6	7	IMP-845b16d2	\N	Efectivo	0	0
3895	42	1	45.000000	10.000000	2025-08-01 00:00:00	13	0.00	0.62	9	7	IMP-845b16d2	\N	Efectivo	0	0
3896	43	1	8.000000	2.000000	2025-08-01 00:00:00	13	0.00	0.11	4	6	IMP-845b16d2	\N	Efectivo	0	0
3897	42	2	90.000000	20.000000	2025-08-01 00:00:00	13	0.00	1.21	8	7	IMP-845b16d2	\N	Efectivo	0	0
3898	43	1	7.950000	2.000000	2025-08-02 00:00:00	13	0.05	0.33	4	5	IMP-845b16d2	\N	Efectivo	0	0
3899	44	1	39.900000	15.000000	2025-08-03 00:00:00	13	0.10	1.53	7	3	IMP-845b16d2	\N	Efectivo	0	0
3900	74	1	0.000000	1.000000	2025-08-03 00:00:00	13	0.00	3.48	7	3	IMP-845b16d2	\N	Efectivo	0	0
3901	42	1	44.900000	10.000000	2025-08-04 00:00:00	13	0.10	1.20	4	3	IMP-845b16d2	\N	Efectivo	0	0
3902	76	1	4.000000	3.000000	2025-08-04 00:00:00	13	0.00	0.16	6	6	IMP-845b16d2	\N	Efectivo	0	0
3903	44	1	40.000000	15.000000	2025-08-04 00:00:00	13	0.00	0.71	4	6	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3904	74	1	0.000000	1.000000	2025-08-05 00:00:00	13	0.00	1.28	7	4	IMP-845b16d2	\N	Efectivo	0	0
3905	42	1	44.950000	10.000000	2025-08-05 00:00:00	13	0.05	1.96	8	4	IMP-845b16d2	\N	Efectivo	0	0
3906	76	1	3.950000	3.000000	2025-08-05 00:00:00	13	0.05	0.10	9	8	IMP-845b16d2	\N	Efectivo	0	0
3907	74	1	0.000000	1.000000	2025-08-05 00:00:00	13	0.00	2.08	8	6	IMP-845b16d2	\N	Efectivo	0	0
3908	76	1	3.900000	3.000000	2025-08-06 00:00:00	13	0.10	0.06	6	8	IMP-845b16d2	\N	Efectivo	0	0
3909	74	1	0.000000	1.000000	2025-08-06 00:00:00	13	0.00	2.77	5	6	IMP-845b16d2	\N	Efectivo	0	0
3910	44	1	39.950000	15.000000	2025-08-06 00:00:00	13	0.05	2.45	8	3	IMP-845b16d2	\N	Efectivo	0	0
3911	74	1	0.000000	1.000000	2025-08-06 00:00:00	13	0.00	3.40	7	7	IMP-845b16d2	\N	Efectivo	0	0
3912	42	1	45.000000	10.000000	2025-08-07 00:00:00	13	0.00	1.96	8	6	IMP-845b16d2	\N	Efectivo	0	0
3913	44	1	40.000000	15.000000	2025-08-07 00:00:00	13	0.00	2.47	7	6	IMP-845b16d2	\N	Efectivo	0	0
3914	42	1	45.000000	10.000000	2025-08-08 00:00:00	13	0.00	1.15	4	3	IMP-845b16d2	\N	Efectivo	0	0
3915	42	1	44.950000	10.000000	2025-08-09 00:00:00	13	0.05	1.41	8	7	IMP-845b16d2	\N	Efectivo	0	0
3399	46	1	7.700000	7.000000	2025-11-28 18:32:59.119497	13	5.00	0.70	5	6	b9b165be	\N	Efectivo	0	0
3916	43	1	7.950000	2.000000	2025-08-09 00:00:00	13	0.05	0.17	5	7	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3917	43	1	8.000000	2.000000	2025-08-09 00:00:00	13	0.00	0.09	8	4	IMP-845b16d2	\N	Efectivo	0	0
3918	42	1	45.000000	10.000000	2025-08-10 00:00:00	13	0.00	1.84	8	3	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3919	76	1	4.000000	3.000000	2025-08-10 00:00:00	13	0.00	0.11	8	6	IMP-845b16d2	\N	Efectivo	0	0
3920	74	1	0.000000	1.000000	2025-08-10 00:00:00	13	0.00	3.18	4	6	IMP-845b16d2	\N	Efectivo	0	0
3921	74	1	0.000000	1.000000	2025-08-11 00:00:00	13	0.05	1.48	8	5	IMP-845b16d2	\N	Efectivo	0	0
3922	74	1	0.000000	1.000000	2025-08-12 00:00:00	13	0.05	3.39	5	7	IMP-845b16d2	\N	Efectivo	0	0
3923	43	1	8.000000	2.000000	2025-08-12 00:00:00	13	0.00	0.12	9	8	IMP-845b16d2	\N	Efectivo	0	0
3924	42	1	45.000000	10.000000	2025-08-12 00:00:00	13	0.00	0.79	7	3	IMP-845b16d2	\N	Efectivo	0	0
3925	43	1	7.950000	2.000000	2025-08-13 00:00:00	13	0.05	0.18	4	4	IMP-845b16d2	\N	Efectivo	0	0
3926	46	1	12.000000	7.000000	2025-08-13 00:00:00	13	0.00	1.09	9	8	IMP-845b16d2	\N	Efectivo	0	0
3927	43	1	8.000000	2.000000	2025-08-14 00:00:00	13	0.00	0.31	9	3	IMP-845b16d2	\N	Efectivo	0	0
3928	74	1	0.000000	1.000000	2025-08-14 00:00:00	13	0.05	2.27	9	4	IMP-845b16d2	\N	Efectivo	0	0
3929	44	1	40.000000	15.000000	2025-08-15 00:00:00	13	0.00	0.61	4	5	IMP-845b16d2	\N	Efectivo	0	0
3930	43	1	8.000000	2.000000	2025-08-15 00:00:00	13	0.00	0.20	8	3	IMP-845b16d2	\N	Efectivo	0	0
3931	42	1	44.950000	10.000000	2025-08-15 00:00:00	13	0.05	1.07	4	6	IMP-845b16d2	\N	Efectivo	0	0
3932	76	1	4.000000	3.000000	2025-08-16 00:00:00	13	0.00	0.07	7	3	IMP-845b16d2	\N	Efectivo	0	0
3933	76	1	3.900000	3.000000	2025-08-17 00:00:00	13	0.10	0.12	6	6	IMP-845b16d2	\N	Efectivo	0	0
3934	43	1	8.000000	2.000000	2025-08-17 00:00:00	13	0.00	0.32	9	7	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3935	44	2	79.950000	30.000000	2025-08-18 00:00:00	13	0.05	2.82	6	7	IMP-845b16d2	\N	Efectivo	0	0
3936	74	1	0.000000	1.000000	2025-08-19 00:00:00	13	0.05	1.26	5	8	IMP-845b16d2	\N	Efectivo	0	0
3937	76	1	4.000000	3.000000	2025-08-19 00:00:00	13	0.00	0.18	7	7	IMP-845b16d2	\N	Efectivo	0	0
3938	43	1	8.000000	2.000000	2025-08-20 00:00:00	13	0.00	0.36	5	3	IMP-845b16d2	\N	Efectivo	0	0
3939	44	1	40.000000	15.000000	2025-08-20 00:00:00	13	0.00	1.57	8	7	IMP-845b16d2	\N	Efectivo	0	0
3940	43	1	7.900000	2.000000	2025-08-21 00:00:00	13	0.10	0.08	5	4	IMP-845b16d2	\N	Efectivo	0	0
3941	42	1	44.900000	10.000000	2025-08-21 00:00:00	13	0.10	1.34	4	7	IMP-845b16d2	\N	Efectivo	0	0
3942	46	2	24.000000	14.000000	2025-08-21 00:00:00	13	0.00	0.57	9	5	IMP-845b16d2	\N	Efectivo	0	0
3943	46	1	12.000000	7.000000	2025-08-21 00:00:00	13	0.00	0.78	9	7	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3944	43	1	7.900000	2.000000	2025-08-22 00:00:00	13	0.10	0.15	5	6	IMP-845b16d2	\N	Efectivo	0	0
3945	76	1	4.000000	3.000000	2025-08-22 00:00:00	13	0.00	0.12	6	8	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3946	44	1	40.000000	15.000000	2025-08-22 00:00:00	13	0.00	0.88	9	6	IMP-845b16d2	\N	Efectivo	0	0
3947	42	2	90.000000	20.000000	2025-08-23 00:00:00	13	0.00	2.00	6	6	IMP-845b16d2	\N	Efectivo	0	0
3948	76	1	3.950000	3.000000	2025-08-23 00:00:00	13	0.05	0.16	6	8	IMP-845b16d2	\N	Efectivo	0	0
3949	74	1	0.000000	1.000000	2025-08-24 00:00:00	13	0.05	3.16	9	6	IMP-845b16d2	\N	Efectivo	0	0
3950	46	1	12.000000	7.000000	2025-08-24 00:00:00	13	0.00	0.30	4	4	IMP-845b16d2	\N	Efectivo	0	0
3951	74	1	0.000000	1.000000	2025-08-24 00:00:00	13	0.00	2.24	6	4	IMP-845b16d2	\N	Efectivo	0	0
3952	74	2	0.000000	2.000000	2025-08-25 00:00:00	13	0.00	6.21	5	5	IMP-845b16d2	\N	Efectivo	0	0
3953	44	1	40.000000	15.000000	2025-08-25 00:00:00	13	0.00	0.70	4	5	IMP-845b16d2	\N	Efectivo	0	0
3954	74	3	0.000000	3.000000	2025-08-26 00:00:00	13	0.00	4.25	9	6	IMP-845b16d2	\N	Efectivo	0	0
3955	42	1	44.900000	10.000000	2025-08-26 00:00:00	13	0.10	1.13	9	6	IMP-845b16d2	\N	Efectivo	0	0
3956	44	1	39.950000	15.000000	2025-08-27 00:00:00	13	0.05	2.67	4	6	IMP-845b16d2	\N	Efectivo	0	0
3957	46	1	12.000000	7.000000	2025-08-28 00:00:00	13	0.00	1.22	8	4	IMP-845b16d2	\N	Efectivo	0	0
3958	42	1	44.950000	10.000000	2025-08-30 00:00:00	13	0.05	0.54	4	7	IMP-845b16d2	\N	Efectivo	0	0
3959	46	1	12.000000	7.000000	2025-08-31 00:00:00	13	0.00	0.31	5	6	IMP-845b16d2	\N	Efectivo	0	0
3960	42	1	45.000000	10.000000	2025-09-01 00:00:00	13	0.00	1.00	8	5	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3961	43	1	7.950000	2.000000	2025-09-01 00:00:00	13	0.05	0.31	9	3	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3962	46	1	11.950000	7.000000	2025-09-02 00:00:00	13	0.05	0.31	8	4	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3963	44	1	39.900000	15.000000	2025-09-03 00:00:00	13	0.10	1.82	4	3	IMP-845b16d2	\N	Efectivo	0	0
3964	46	1	12.000000	7.000000	2025-09-03 00:00:00	13	0.00	0.83	5	6	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3965	76	1	4.000000	3.000000	2025-09-03 00:00:00	13	0.00	0.20	5	3	IMP-845b16d2	\N	Efectivo	0	0
3966	76	1	3.950000	3.000000	2025-09-03 00:00:00	13	0.05	0.11	7	6	IMP-845b16d2	\N	Efectivo	0	0
3967	43	1	8.000000	2.000000	2025-09-03 00:00:00	13	0.00	0.28	5	3	IMP-845b16d2	\N	Efectivo	0	0
3968	46	1	12.000000	7.000000	2025-09-03 00:00:00	13	0.00	0.57	6	5	IMP-845b16d2	\N	Efectivo	0	0
3969	44	1	40.000000	15.000000	2025-09-04 00:00:00	13	0.00	2.10	5	8	IMP-845b16d2	\N	Efectivo	0	0
3970	76	1	4.000000	3.000000	2025-09-05 00:00:00	13	0.00	0.17	4	6	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3971	74	1	0.000000	1.000000	2025-09-05 00:00:00	13	0.00	0.76	4	7	IMP-845b16d2	\N	Efectivo	0	0
3972	46	1	11.900000	7.000000	2025-09-06 00:00:00	13	0.10	0.49	7	8	IMP-845b16d2	\N	Efectivo	0	0
3973	42	1	45.000000	10.000000	2025-09-08 00:00:00	13	0.00	0.71	9	4	IMP-845b16d2	\N	Efectivo	0	0
3974	46	2	23.950000	14.000000	2025-09-09 00:00:00	13	0.05	0.74	8	6	IMP-845b16d2	\N	Efectivo	0	0
3975	44	1	40.000000	15.000000	2025-09-10 00:00:00	13	0.00	1.75	8	3	IMP-845b16d2	\N	Efectivo	0	0
3976	44	1	40.000000	15.000000	2025-09-10 00:00:00	13	0.00	0.85	9	8	IMP-845b16d2	\N	Efectivo	0	0
3977	76	1	3.950000	3.000000	2025-09-10 00:00:00	13	0.05	0.10	6	3	IMP-845b16d2	\N	Efectivo	0	0
3978	74	1	0.000000	1.000000	2025-09-11 00:00:00	13	0.00	1.92	9	3	IMP-845b16d2	\N	Efectivo	0	0
3979	74	1	0.000000	1.000000	2025-09-11 00:00:00	13	0.00	0.79	7	4	IMP-845b16d2	\N	Efectivo	0	0
3980	76	1	3.950000	3.000000	2025-09-11 00:00:00	13	0.05	0.21	4	8	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3981	42	1	45.000000	10.000000	2025-09-13 00:00:00	13	0.00	2.05	7	7	IMP-845b16d2	\N	Efectivo	0	0
3982	43	2	16.000000	4.000000	2025-09-15 00:00:00	13	0.00	0.44	8	6	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3983	76	1	4.000000	3.000000	2025-09-15 00:00:00	13	0.00	0.14	9	4	IMP-845b16d2	\N	Efectivo	0	0
3984	43	1	7.950000	2.000000	2025-09-17 00:00:00	13	0.05	0.09	4	5	IMP-845b16d2	\N	Efectivo	0	0
3985	43	1	8.000000	2.000000	2025-09-18 00:00:00	13	0.00	0.10	9	7	IMP-845b16d2	\N	Efectivo	0	0
3986	43	1	8.000000	2.000000	2025-09-18 00:00:00	13	0.00	0.10	6	6	IMP-845b16d2	\N	Efectivo	0	0
3987	44	1	39.950000	15.000000	2025-09-18 00:00:00	13	0.05	1.04	6	4	IMP-845b16d2	\N	Efectivo	0	0
3988	42	1	44.900000	10.000000	2025-09-18 00:00:00	13	0.10	1.70	8	5	IMP-845b16d2	\N	Efectivo	0	0
3400	45	1	27.360000	10.000000	2025-11-28 18:36:00.445567	13	1.00	3.36	8	6	bc8afdc9	\N	Efectivo	0	0
3989	76	1	3.950000	3.000000	2025-09-18 00:00:00	13	0.05	0.20	5	5	IMP-845b16d2	\N	Efectivo	0	0
3990	43	1	7.950000	2.000000	2025-09-19 00:00:00	13	0.05	0.14	6	6	IMP-845b16d2	\N	Efectivo	0	0
3991	44	1	39.900000	15.000000	2025-09-19 00:00:00	13	0.10	1.43	8	7	IMP-845b16d2	\N	Efectivo	0	0
3992	76	1	4.000000	3.000000	2025-09-19 00:00:00	13	0.00	0.15	7	4	IMP-845b16d2	\N	Efectivo	0	0
3993	42	1	45.000000	10.000000	2025-09-20 00:00:00	13	0.00	1.37	7	5	IMP-845b16d2	\N	Efectivo	0	0
3994	74	1	0.000000	1.000000	2025-09-20 00:00:00	13	0.00	1.35	7	8	IMP-845b16d2	\N	Efectivo	0	0
3995	76	1	4.000000	3.000000	2025-09-20 00:00:00	13	0.00	0.12	5	5	IMP-845b16d2	\N	Efectivo	0	0
3996	43	1	7.950000	2.000000	2025-09-21 00:00:00	13	0.05	0.39	8	7	IMP-845b16d2	\N	Efectivo	0	0
3997	43	1	8.000000	2.000000	2025-09-22 00:00:00	13	0.00	0.28	4	5	IMP-845b16d2	\N	Efectivo	0	0
3998	43	1	7.950000	2.000000	2025-09-22 00:00:00	13	0.05	0.19	6	6	IMP-845b16d2	\N	Efectivo	0	0
3999	43	1	8.000000	2.000000	2025-09-23 00:00:00	13	0.00	0.26	6	6	IMP-845b16d2	\N	Efectivo	0	0
4000	46	3	35.950000	21.000000	2025-09-23 00:00:00	13	0.05	3.63	7	3	IMP-845b16d2	\N	Efectivo	0	0
4001	43	1	8.000000	2.000000	2025-09-23 00:00:00	13	0.00	0.25	4	5	IMP-845b16d2	\N	Efectivo	0	0
4002	76	1	4.000000	3.000000	2025-09-23 00:00:00	13	0.00	0.12	4	8	IMP-845b16d2	\N	Efectivo	0	0
4003	74	1	0.000000	1.000000	2025-09-23 00:00:00	13	0.00	0.85	8	3	IMP-845b16d2	\N	Efectivo	0	0
4004	43	1	8.000000	2.000000	2025-09-23 00:00:00	13	0.00	0.19	9	8	IMP-845b16d2	\N	Efectivo	0	0
4005	76	1	4.000000	3.000000	2025-09-24 00:00:00	13	0.00	0.05	4	8	IMP-845b16d2	\N	Efectivo	0	0
4006	46	1	12.000000	7.000000	2025-09-25 00:00:00	13	0.00	0.92	5	4	IMP-845b16d2	Envío prioritario	Efectivo	0	0
4007	43	1	7.900000	2.000000	2025-09-25 00:00:00	13	0.10	0.21	5	7	IMP-845b16d2	\N	Efectivo	0	0
4008	44	1	40.000000	15.000000	2025-09-25 00:00:00	13	0.00	1.45	8	6	IMP-845b16d2	Envío prioritario	Efectivo	0	0
4009	46	1	11.950000	7.000000	2025-09-26 00:00:00	13	0.05	0.76	8	5	IMP-845b16d2	\N	Efectivo	0	0
4010	44	1	40.000000	15.000000	2025-09-27 00:00:00	13	0.00	1.94	4	6	IMP-845b16d2	\N	Efectivo	0	0
4011	43	1	7.950000	2.000000	2025-09-27 00:00:00	13	0.05	0.10	7	5	IMP-845b16d2	\N	Efectivo	0	0
4012	44	1	39.950000	15.000000	2025-09-29 00:00:00	13	0.05	1.11	9	3	IMP-845b16d2	\N	Efectivo	0	0
4013	44	1	40.000000	15.000000	2025-09-29 00:00:00	13	0.00	2.61	7	7	IMP-845b16d2	\N	Efectivo	0	0
4014	76	2	7.950000	6.000000	2025-09-29 00:00:00	13	0.05	0.29	6	5	IMP-845b16d2	\N	Efectivo	0	0
4015	44	1	39.950000	15.000000	2025-09-30 00:00:00	13	0.05	1.94	8	3	IMP-845b16d2	\N	Efectivo	0	0
4016	43	1	8.000000	2.000000	2025-10-02 00:00:00	13	0.00	0.36	9	3	IMP-845b16d2	\N	Efectivo	0	0
4017	76	1	3.950000	3.000000	2025-10-02 00:00:00	13	0.05	0.12	6	7	IMP-845b16d2	\N	Efectivo	0	0
4018	76	1	4.000000	3.000000	2025-10-03 00:00:00	13	0.00	0.20	7	4	IMP-845b16d2	\N	Efectivo	0	0
4019	46	1	12.000000	7.000000	2025-10-03 00:00:00	13	0.00	1.13	8	3	IMP-845b16d2	Envío prioritario	Efectivo	0	0
4020	43	2	15.950000	4.000000	2025-10-04 00:00:00	13	0.05	0.21	8	3	IMP-845b16d2	\N	Efectivo	0	0
4021	46	3	36.000000	21.000000	2025-10-04 00:00:00	13	0.00	1.38	7	4	IMP-845b16d2	\N	Efectivo	0	0
4022	44	1	39.950000	15.000000	2025-10-05 00:00:00	13	0.05	1.32	8	4	IMP-845b16d2	\N	Efectivo	0	0
4023	42	1	44.900000	10.000000	2025-10-05 00:00:00	13	0.10	1.58	8	8	IMP-845b16d2	\N	Efectivo	0	0
4024	74	1	0.000000	1.000000	2025-10-07 00:00:00	13	0.00	1.88	6	4	IMP-845b16d2	\N	Efectivo	0	0
4025	42	2	90.000000	20.000000	2025-10-08 00:00:00	13	0.00	4.01	5	7	IMP-845b16d2	\N	Efectivo	0	0
4026	46	1	12.000000	7.000000	2025-10-08 00:00:00	13	0.00	1.20	6	8	IMP-845b16d2	\N	Efectivo	0	0
4027	46	1	11.950000	7.000000	2025-10-09 00:00:00	13	0.05	0.50	9	3	IMP-845b16d2	\N	Efectivo	0	0
4028	43	1	8.000000	2.000000	2025-10-10 00:00:00	13	0.00	0.38	8	6	IMP-845b16d2	\N	Efectivo	0	0
4029	43	1	8.000000	2.000000	2025-10-11 00:00:00	13	0.00	0.25	6	7	IMP-845b16d2	\N	Efectivo	0	0
4030	46	1	12.000000	7.000000	2025-10-11 00:00:00	13	0.00	0.29	9	7	IMP-845b16d2	\N	Efectivo	0	0
4031	42	1	45.000000	10.000000	2025-10-11 00:00:00	13	0.00	0.75	9	7	IMP-845b16d2	\N	Efectivo	0	0
4032	42	1	44.950000	10.000000	2025-10-12 00:00:00	13	0.05	1.22	4	5	IMP-845b16d2	\N	Efectivo	0	0
4033	46	1	12.000000	7.000000	2025-10-12 00:00:00	13	0.00	0.64	9	5	IMP-845b16d2	\N	Efectivo	0	0
4034	76	1	4.000000	3.000000	2025-10-13 00:00:00	13	0.00	0.13	5	6	IMP-845b16d2	\N	Efectivo	0	0
4035	76	1	4.000000	3.000000	2025-10-13 00:00:00	13	0.00	0.10	6	5	IMP-845b16d2	\N	Efectivo	0	0
4036	44	1	39.900000	15.000000	2025-10-13 00:00:00	13	0.10	1.69	5	4	IMP-845b16d2	\N	Efectivo	0	0
4037	46	1	12.000000	7.000000	2025-10-13 00:00:00	13	0.00	1.07	7	5	IMP-845b16d2	\N	Efectivo	0	0
4038	76	1	3.950000	3.000000	2025-10-13 00:00:00	13	0.05	0.15	6	8	IMP-845b16d2	\N	Efectivo	0	0
4039	46	1	12.000000	7.000000	2025-10-14 00:00:00	13	0.00	0.29	6	8	IMP-845b16d2	\N	Efectivo	0	0
4040	42	1	45.000000	10.000000	2025-10-14 00:00:00	13	0.00	0.76	4	3	IMP-845b16d2	\N	Efectivo	0	0
4041	43	1	8.000000	2.000000	2025-10-14 00:00:00	13	0.00	0.10	9	3	IMP-845b16d2	\N	Efectivo	0	0
4042	43	1	8.000000	2.000000	2025-10-15 00:00:00	13	0.00	0.10	4	4	IMP-845b16d2	\N	Efectivo	0	0
4043	44	1	40.000000	15.000000	2025-10-15 00:00:00	13	0.00	2.62	7	4	IMP-845b16d2	\N	Efectivo	0	0
4044	42	1	45.000000	10.000000	2025-10-16 00:00:00	13	0.00	0.94	7	6	IMP-845b16d2	\N	Efectivo	0	0
4045	46	1	11.950000	7.000000	2025-10-16 00:00:00	13	0.05	0.89	7	6	IMP-845b16d2	\N	Efectivo	0	0
4046	46	1	12.000000	7.000000	2025-10-17 00:00:00	13	0.00	0.79	8	4	IMP-845b16d2	\N	Efectivo	0	0
4047	44	1	40.000000	15.000000	2025-10-17 00:00:00	13	0.00	0.68	8	8	IMP-845b16d2	\N	Efectivo	0	0
4048	76	1	4.000000	3.000000	2025-10-18 00:00:00	13	0.00	0.06	7	6	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
4049	46	3	35.950000	21.000000	2025-10-18 00:00:00	13	0.05	3.55	5	5	IMP-845b16d2	\N	Efectivo	0	0
4050	76	1	4.000000	3.000000	2025-10-19 00:00:00	13	0.00	0.22	5	3	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
4051	46	1	11.950000	7.000000	2025-10-19 00:00:00	13	0.05	0.44	8	7	IMP-845b16d2	\N	Efectivo	0	0
4052	74	1	0.000000	1.000000	2025-10-20 00:00:00	13	0.05	3.03	8	3	IMP-845b16d2	\N	Efectivo	0	0
4053	74	1	0.000000	1.000000	2025-10-20 00:00:00	13	0.00	2.20	8	8	IMP-845b16d2	\N	Efectivo	0	0
4054	43	1	8.000000	2.000000	2025-10-21 00:00:00	13	0.00	0.36	5	5	IMP-845b16d2	\N	Efectivo	0	0
4055	76	1	3.900000	3.000000	2025-10-21 00:00:00	13	0.10	0.05	8	7	IMP-845b16d2	Envío prioritario	Efectivo	0	0
4056	44	1	40.000000	15.000000	2025-10-22 00:00:00	13	0.00	1.66	5	3	IMP-845b16d2	\N	Efectivo	0	0
4057	43	1	8.000000	2.000000	2025-10-22 00:00:00	13	0.00	0.35	8	3	IMP-845b16d2	\N	Efectivo	0	0
4058	44	1	39.950000	15.000000	2025-10-22 00:00:00	13	0.05	1.89	7	5	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
4059	42	1	45.000000	10.000000	2025-10-23 00:00:00	13	0.00	1.47	5	5	IMP-845b16d2	\N	Efectivo	0	0
4060	46	1	12.000000	7.000000	2025-10-23 00:00:00	13	0.00	0.89	7	4	IMP-845b16d2	\N	Efectivo	0	0
4061	46	1	12.000000	7.000000	2025-10-24 00:00:00	13	0.00	0.90	9	8	IMP-845b16d2	\N	Efectivo	0	0
4062	42	1	44.900000	10.000000	2025-10-24 00:00:00	13	0.10	1.12	6	8	IMP-845b16d2	\N	Efectivo	0	0
4321	14	1	5.000000	2.060000	2026-01-18 09:10:04.351	10	0.00	0.00	\N	17	836dc222		Efectivo	0.0	0.0
7449	129	1	12.889444	2.817832	2025-09-13 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
3401	76	1	4.000000	3.000000	2024-11-23 00:00:00	13	0.00	0.09	7	4	IMP-845b16d2	\N	Efectivo	0	0
7450	127	1	10.268837	2.982500	2025-09-15 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Transferencia	0	0
7451	128	1	12.548771	2.786526	2025-08-25 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7452	128	1	12.548771	2.786526	2025-08-31 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
3402	76	1	3.900000	3.000000	2024-11-23 00:00:00	13	0.10	0.12	6	3	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3403	43	1	7.950000	2.000000	2024-11-24 00:00:00	13	0.05	0.24	5	5	IMP-845b16d2	\N	Efectivo	0	0
7453	129	1	12.889444	2.817832	2025-08-29 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7454	127	1	10.268837	2.982500	2025-09-08 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7455	128	1	12.548771	2.786526	2025-09-18 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7456	128	5	62.743854	13.932628	2025-09-06 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Tarjeta	0	0
7457	127	1	10.268837	2.982500	2025-09-18 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Tarjeta	0	0
7458	128	1	12.548771	2.786526	2025-09-10 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7459	128	5	62.743854	13.932628	2025-08-30 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7460	129	1	12.889444	2.817832	2025-09-21 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
7461	127	1	10.268837	2.982500	2025-08-25 18:17:53.605635	26	0.00	0.00	42	37	\N	\N	Efectivo	0	0
7462	128	1	12.548771	2.786526	2025-08-26 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7463	128	2	25.097542	5.573051	2025-09-14 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7464	128	1	12.548771	2.786526	2025-09-13 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7465	128	1	12.548771	2.786526	2025-08-26 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
3404	43	1	7.900000	2.000000	2024-11-24 00:00:00	13	0.10	0.39	4	5	IMP-845b16d2	\N	Efectivo	0	0
3405	74	1	0.000000	1.000000	2024-11-25 00:00:00	13	0.05	2.54	5	4	IMP-845b16d2	\N	Efectivo	0	0
3406	46	1	11.950000	7.000000	2024-11-26 00:00:00	13	0.05	0.47	7	6	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3407	76	1	4.000000	3.000000	2024-11-26 00:00:00	13	0.00	0.17	5	8	IMP-845b16d2	\N	Efectivo	0	0
3408	44	1	40.000000	15.000000	2024-11-26 00:00:00	13	0.00	1.16	9	8	IMP-845b16d2	\N	Efectivo	0	0
3409	46	1	12.000000	7.000000	2024-11-27 00:00:00	13	0.00	0.37	4	5	IMP-845b16d2	\N	Efectivo	0	0
3410	42	3	135.000000	30.000000	2024-11-28 00:00:00	13	0.00	5.47	5	6	IMP-845b16d2	\N	Efectivo	0	0
3411	43	1	8.000000	2.000000	2024-11-29 00:00:00	13	0.00	0.19	7	4	IMP-845b16d2	\N	Efectivo	0	0
3412	74	1	0.000000	1.000000	2024-11-29 00:00:00	13	0.00	2.71	9	4	IMP-845b16d2	\N	Efectivo	0	0
3413	44	1	39.950000	15.000000	2024-11-29 00:00:00	13	0.05	0.60	9	3	IMP-845b16d2	\N	Efectivo	0	0
3414	44	1	39.950000	15.000000	2024-11-30 00:00:00	13	0.05	1.42	9	3	IMP-845b16d2	\N	Efectivo	0	0
3415	74	1	0.000000	1.000000	2024-12-01 00:00:00	13	0.05	2.46	4	4	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3416	46	1	11.900000	7.000000	2024-12-01 00:00:00	13	0.10	0.76	8	7	IMP-845b16d2	\N	Efectivo	0	0
3417	76	1	4.000000	3.000000	2024-12-02 00:00:00	13	0.00	0.11	6	6	IMP-845b16d2	\N	Efectivo	0	0
3418	76	1	4.000000	3.000000	2024-12-02 00:00:00	13	0.00	0.16	7	7	IMP-845b16d2	\N	Efectivo	0	0
3419	76	1	3.900000	3.000000	2024-12-02 00:00:00	13	0.10	0.18	9	5	IMP-845b16d2	\N	Efectivo	0	0
3420	76	3	11.900000	9.000000	2024-12-03 00:00:00	13	0.10	0.58	9	4	IMP-845b16d2	\N	Efectivo	0	0
3421	43	1	8.000000	2.000000	2024-12-03 00:00:00	13	0.00	0.15	6	3	IMP-845b16d2	\N	Efectivo	0	0
3422	42	1	45.000000	10.000000	2024-12-03 00:00:00	13	0.00	1.78	6	4	IMP-845b16d2	\N	Efectivo	0	0
3423	44	1	40.000000	15.000000	2024-12-05 00:00:00	13	0.00	1.02	6	8	IMP-845b16d2	\N	Efectivo	0	0
3424	44	1	39.950000	15.000000	2024-12-06 00:00:00	13	0.05	1.21	9	7	IMP-845b16d2	\N	Efectivo	0	0
3425	43	2	16.000000	4.000000	2024-12-06 00:00:00	13	0.00	0.33	6	4	IMP-845b16d2	\N	Efectivo	0	0
3426	44	1	40.000000	15.000000	2024-12-07 00:00:00	13	0.00	0.57	6	8	IMP-845b16d2	\N	Efectivo	0	0
3427	43	1	7.900000	2.000000	2024-12-07 00:00:00	13	0.10	0.32	7	4	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3428	74	1	0.000000	1.000000	2024-12-07 00:00:00	13	0.00	2.54	5	8	IMP-845b16d2	\N	Efectivo	0	0
3429	43	1	7.900000	2.000000	2024-12-07 00:00:00	13	0.10	0.38	7	4	IMP-845b16d2	\N	Efectivo	0	0
3430	42	1	44.900000	10.000000	2024-12-09 00:00:00	13	0.10	1.79	4	8	IMP-845b16d2	\N	Efectivo	0	0
3431	76	1	4.000000	3.000000	2024-12-09 00:00:00	13	0.00	0.17	4	3	IMP-845b16d2	\N	Efectivo	0	0
3432	44	1	40.000000	15.000000	2024-12-10 00:00:00	13	0.00	2.01	4	5	IMP-845b16d2	\N	Efectivo	0	0
3433	44	2	79.950000	30.000000	2024-12-10 00:00:00	13	0.05	3.49	7	3	IMP-845b16d2	\N	Efectivo	0	0
3434	42	1	45.000000	10.000000	2024-12-12 00:00:00	13	0.00	1.63	9	7	IMP-845b16d2	\N	Efectivo	0	0
3435	43	3	24.000000	6.000000	2024-12-13 00:00:00	13	0.00	0.85	5	5	IMP-845b16d2	\N	Efectivo	0	0
3436	74	1	0.000000	1.000000	2024-12-14 00:00:00	13	0.00	2.56	4	4	IMP-845b16d2	\N	Efectivo	0	0
3437	44	1	40.000000	15.000000	2024-12-14 00:00:00	13	0.00	1.83	5	5	IMP-845b16d2	\N	Efectivo	0	0
3438	44	1	39.950000	15.000000	2024-12-14 00:00:00	13	0.05	1.88	5	3	IMP-845b16d2	\N	Efectivo	0	0
3439	74	1	0.000000	1.000000	2024-12-16 00:00:00	13	0.10	0.84	6	5	IMP-845b16d2	\N	Efectivo	0	0
3440	76	1	4.000000	3.000000	2024-12-17 00:00:00	13	0.00	0.11	7	8	IMP-845b16d2	\N	Efectivo	0	0
3441	42	1	44.900000	10.000000	2024-12-17 00:00:00	13	0.10	0.94	5	5	IMP-845b16d2	\N	Efectivo	0	0
3442	43	1	7.900000	2.000000	2024-12-20 00:00:00	13	0.10	0.30	7	3	IMP-845b16d2	\N	Efectivo	0	0
3443	46	1	11.950000	7.000000	2024-12-20 00:00:00	13	0.05	0.97	9	6	IMP-845b16d2	\N	Efectivo	0	0
3444	74	1	0.000000	1.000000	2024-12-21 00:00:00	13	0.00	2.05	8	8	IMP-845b16d2	\N	Efectivo	0	0
3445	76	1	4.000000	3.000000	2024-12-21 00:00:00	13	0.00	0.22	7	4	IMP-845b16d2	\N	Efectivo	0	0
3446	46	1	11.900000	7.000000	2024-12-22 00:00:00	13	0.10	1.21	8	8	IMP-845b16d2	\N	Efectivo	0	0
3447	44	1	40.000000	15.000000	2024-12-22 00:00:00	13	0.00	0.81	7	8	IMP-845b16d2	\N	Efectivo	0	0
3448	42	1	45.000000	10.000000	2024-12-23 00:00:00	13	0.00	1.73	4	8	IMP-845b16d2	\N	Efectivo	0	0
3449	46	2	24.000000	14.000000	2024-12-23 00:00:00	13	0.00	2.33	7	5	IMP-845b16d2	\N	Efectivo	0	0
3450	43	1	8.000000	2.000000	2024-12-26 00:00:00	13	0.00	0.34	8	7	IMP-845b16d2	\N	Efectivo	0	0
3451	76	1	4.000000	3.000000	2024-12-26 00:00:00	13	0.00	0.12	4	6	IMP-845b16d2	\N	Efectivo	0	0
3452	46	1	12.000000	7.000000	2024-12-26 00:00:00	13	0.00	0.75	4	6	IMP-845b16d2	\N	Efectivo	0	0
3453	46	1	12.000000	7.000000	2024-12-27 00:00:00	13	0.00	1.09	9	6	IMP-845b16d2	\N	Efectivo	0	0
3454	76	1	4.000000	3.000000	2024-12-27 00:00:00	13	0.00	0.17	6	7	IMP-845b16d2	\N	Efectivo	0	0
3455	74	1	0.000000	1.000000	2024-12-27 00:00:00	13	0.05	2.52	4	5	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3456	43	1	8.000000	2.000000	2024-12-27 00:00:00	13	0.00	0.30	4	4	IMP-845b16d2	\N	Efectivo	0	0
3457	42	1	44.900000	10.000000	2024-12-28 00:00:00	13	0.10	0.72	4	6	IMP-845b16d2	\N	Efectivo	0	0
3458	44	1	40.000000	15.000000	2024-12-28 00:00:00	13	0.00	1.76	9	8	IMP-845b16d2	\N	Efectivo	0	0
3459	74	2	0.000000	2.000000	2024-12-29 00:00:00	13	0.05	5.86	7	6	IMP-845b16d2	\N	Efectivo	0	0
3460	46	1	12.000000	7.000000	2024-12-29 00:00:00	13	0.00	0.26	4	4	IMP-845b16d2	\N	Efectivo	0	0
3461	76	1	3.900000	3.000000	2024-12-29 00:00:00	13	0.10	0.17	6	8	IMP-845b16d2	\N	Efectivo	0	0
3462	42	1	44.950000	10.000000	2024-12-29 00:00:00	13	0.05	0.86	7	3	IMP-845b16d2	\N	Efectivo	0	0
3463	44	1	40.000000	15.000000	2024-12-30 00:00:00	13	0.00	2.23	9	6	IMP-845b16d2	\N	Efectivo	0	0
3464	42	1	45.000000	10.000000	2025-01-01 00:00:00	13	0.00	0.70	7	7	IMP-845b16d2	\N	Efectivo	0	0
3465	44	1	39.950000	15.000000	2025-01-01 00:00:00	13	0.05	1.56	5	4	IMP-845b16d2	\N	Efectivo	0	0
3466	46	1	11.950000	7.000000	2025-01-01 00:00:00	13	0.05	0.47	4	3	IMP-845b16d2	\N	Efectivo	0	0
3467	43	1	8.000000	2.000000	2025-01-01 00:00:00	13	0.00	0.13	8	3	IMP-845b16d2	\N	Efectivo	0	0
3468	42	1	44.900000	10.000000	2025-01-02 00:00:00	13	0.10	0.86	5	5	IMP-845b16d2	\N	Efectivo	0	0
3469	44	1	39.950000	15.000000	2025-01-02 00:00:00	13	0.05	2.19	5	4	IMP-845b16d2	\N	Efectivo	0	0
3470	44	1	39.950000	15.000000	2025-01-02 00:00:00	13	0.05	1.58	6	7	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3471	43	1	8.000000	2.000000	2025-01-03 00:00:00	13	0.00	0.18	5	8	IMP-845b16d2	\N	Efectivo	0	0
3472	43	1	8.000000	2.000000	2025-01-04 00:00:00	13	0.00	0.15	7	5	IMP-845b16d2	\N	Efectivo	0	0
3473	74	1	0.000000	1.000000	2025-01-04 00:00:00	13	0.00	0.91	6	7	IMP-845b16d2	\N	Efectivo	0	0
3474	76	1	3.950000	3.000000	2025-01-04 00:00:00	13	0.05	0.05	7	3	IMP-845b16d2	\N	Efectivo	0	0
3475	76	1	3.950000	3.000000	2025-01-05 00:00:00	13	0.05	0.22	4	7	IMP-845b16d2	\N	Efectivo	0	0
3476	43	3	23.900000	6.000000	2025-01-06 00:00:00	13	0.10	0.49	8	3	IMP-845b16d2	\N	Efectivo	0	0
3477	76	3	11.950000	9.000000	2025-01-06 00:00:00	13	0.05	0.38	7	4	IMP-845b16d2	\N	Efectivo	0	0
3478	44	3	119.900000	45.000000	2025-01-06 00:00:00	13	0.10	3.64	4	8	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3479	44	1	40.000000	15.000000	2025-01-08 00:00:00	13	0.00	1.36	4	6	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3480	46	3	36.000000	21.000000	2025-01-08 00:00:00	13	0.00	2.32	6	6	IMP-845b16d2	\N	Efectivo	0	0
3481	74	1	0.000000	1.000000	2025-01-08 00:00:00	13	0.00	2.09	8	6	IMP-845b16d2	\N	Efectivo	0	0
3482	43	1	7.950000	2.000000	2025-01-09 00:00:00	13	0.05	0.14	4	7	IMP-845b16d2	\N	Efectivo	0	0
3483	44	1	40.000000	15.000000	2025-01-10 00:00:00	13	0.00	2.32	8	7	IMP-845b16d2	\N	Efectivo	0	0
3484	76	1	4.000000	3.000000	2025-01-10 00:00:00	13	0.00	0.22	8	8	IMP-845b16d2	\N	Efectivo	0	0
3485	43	1	8.000000	2.000000	2025-01-10 00:00:00	13	0.00	0.35	9	6	IMP-845b16d2	\N	Efectivo	0	0
3486	42	1	45.000000	10.000000	2025-01-11 00:00:00	13	0.00	1.57	8	3	IMP-845b16d2	\N	Efectivo	0	0
3487	46	1	11.900000	7.000000	2025-01-11 00:00:00	13	0.10	0.38	8	6	IMP-845b16d2	\N	Efectivo	0	0
3488	44	1	40.000000	15.000000	2025-01-11 00:00:00	13	0.00	0.73	6	5	IMP-845b16d2	\N	Efectivo	0	0
3489	76	1	3.900000	3.000000	2025-01-12 00:00:00	13	0.10	0.13	5	6	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3490	74	1	0.000000	1.000000	2025-01-12 00:00:00	13	0.00	3.06	9	3	IMP-845b16d2	\N	Efectivo	0	0
3491	74	2	0.000000	2.000000	2025-01-12 00:00:00	13	0.00	4.91	5	8	IMP-845b16d2	\N	Efectivo	0	0
3492	46	1	11.950000	7.000000	2025-01-13 00:00:00	13	0.05	0.38	4	4	IMP-845b16d2	\N	Efectivo	0	0
3493	76	1	4.000000	3.000000	2025-01-14 00:00:00	13	0.00	0.21	9	7	IMP-845b16d2	\N	Efectivo	0	0
3494	46	3	36.000000	21.000000	2025-01-14 00:00:00	13	0.00	2.10	4	3	IMP-845b16d2	\N	Efectivo	0	0
3495	74	3	0.000000	3.000000	2025-01-15 00:00:00	13	0.00	7.29	7	5	IMP-845b16d2	\N	Efectivo	0	0
3496	46	1	11.950000	7.000000	2025-01-15 00:00:00	13	0.05	0.33	4	8	IMP-845b16d2	\N	Efectivo	0	0
3497	42	1	45.000000	10.000000	2025-01-16 00:00:00	13	0.00	0.92	6	8	IMP-845b16d2	\N	Efectivo	0	0
3498	46	1	12.000000	7.000000	2025-01-16 00:00:00	13	0.00	1.11	8	5	IMP-845b16d2	\N	Efectivo	0	0
3499	43	1	7.900000	2.000000	2025-01-17 00:00:00	13	0.10	0.10	6	5	IMP-845b16d2	\N	Efectivo	0	0
3500	46	1	12.000000	7.000000	2025-01-17 00:00:00	13	0.00	0.36	5	3	IMP-845b16d2	\N	Efectivo	0	0
3501	43	1	8.000000	2.000000	2025-01-17 00:00:00	13	0.00	0.34	6	4	IMP-845b16d2	\N	Efectivo	0	0
3502	74	1	0.000000	1.000000	2025-01-17 00:00:00	13	0.00	1.61	8	4	IMP-845b16d2	\N	Efectivo	0	0
3503	43	3	23.900000	6.000000	2025-01-18 00:00:00	13	0.10	1.05	4	3	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3504	74	1	0.000000	1.000000	2025-01-18 00:00:00	13	0.00	2.66	9	6	IMP-845b16d2	\N	Efectivo	0	0
3505	43	1	8.000000	2.000000	2025-01-18 00:00:00	13	0.00	0.26	5	5	IMP-845b16d2	\N	Efectivo	0	0
3506	44	1	40.000000	15.000000	2025-01-18 00:00:00	13	0.00	2.67	5	3	IMP-845b16d2	\N	Efectivo	0	0
3507	46	1	12.000000	7.000000	2025-01-19 00:00:00	13	0.00	0.62	4	6	IMP-845b16d2	\N	Efectivo	0	0
3508	44	1	40.000000	15.000000	2025-01-19 00:00:00	13	0.00	2.64	5	8	IMP-845b16d2	\N	Efectivo	0	0
3509	42	1	45.000000	10.000000	2025-01-20 00:00:00	13	0.00	1.32	6	7	IMP-845b16d2	\N	Efectivo	0	0
3510	43	1	7.950000	2.000000	2025-01-20 00:00:00	13	0.05	0.15	9	3	IMP-845b16d2	\N	Efectivo	0	0
3511	44	1	40.000000	15.000000	2025-01-20 00:00:00	13	0.00	1.70	9	3	IMP-845b16d2	\N	Efectivo	0	0
3512	76	1	4.000000	3.000000	2025-01-20 00:00:00	13	0.00	0.14	4	3	IMP-845b16d2	\N	Efectivo	0	0
3513	44	1	39.900000	15.000000	2025-01-21 00:00:00	13	0.10	1.87	8	6	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3514	74	1	0.000000	1.000000	2025-01-21 00:00:00	13	0.10	3.65	4	4	IMP-845b16d2	\N	Efectivo	0	0
3515	46	1	12.000000	7.000000	2025-01-21 00:00:00	13	0.00	0.70	8	3	IMP-845b16d2	\N	Efectivo	0	0
3516	46	1	11.950000	7.000000	2025-01-22 00:00:00	13	0.05	0.94	8	4	IMP-845b16d2	\N	Efectivo	0	0
3517	76	1	3.950000	3.000000	2025-01-22 00:00:00	13	0.05	0.13	4	6	IMP-845b16d2	\N	Efectivo	0	0
3518	44	1	39.950000	15.000000	2025-01-22 00:00:00	13	0.05	1.77	4	4	IMP-845b16d2	\N	Efectivo	0	0
3519	44	1	39.900000	15.000000	2025-01-22 00:00:00	13	0.10	1.57	4	8	IMP-845b16d2	\N	Efectivo	0	0
3520	42	1	45.000000	10.000000	2025-01-23 00:00:00	13	0.00	1.13	7	5	IMP-845b16d2	\N	Efectivo	0	0
3521	43	1	8.000000	2.000000	2025-01-23 00:00:00	13	0.00	0.17	7	8	IMP-845b16d2	\N	Efectivo	0	0
3522	76	1	3.950000	3.000000	2025-01-23 00:00:00	13	0.05	0.06	8	8	IMP-845b16d2	\N	Efectivo	0	0
3523	46	1	11.900000	7.000000	2025-01-24 00:00:00	13	0.10	1.16	9	6	IMP-845b16d2	\N	Efectivo	0	0
3524	42	2	90.000000	20.000000	2025-01-24 00:00:00	13	0.00	2.89	4	4	IMP-845b16d2	\N	Efectivo	0	0
3525	76	1	4.000000	3.000000	2025-01-25 00:00:00	13	0.00	0.13	6	6	IMP-845b16d2	\N	Efectivo	0	0
3526	43	2	16.000000	4.000000	2025-01-25 00:00:00	13	0.00	0.68	5	4	IMP-845b16d2	\N	Efectivo	0	0
3527	44	1	40.000000	15.000000	2025-01-26 00:00:00	13	0.00	1.53	6	4	IMP-845b16d2	\N	Efectivo	0	0
3528	76	1	4.000000	3.000000	2025-01-26 00:00:00	13	0.00	0.19	4	7	IMP-845b16d2	\N	Efectivo	0	0
3529	44	1	40.000000	15.000000	2025-01-27 00:00:00	13	0.00	1.39	4	5	IMP-845b16d2	\N	Efectivo	0	0
3530	74	3	0.000000	3.000000	2025-01-28 00:00:00	13	0.00	9.63	8	6	IMP-845b16d2	\N	Efectivo	0	0
3531	43	1	8.000000	2.000000	2025-01-28 00:00:00	13	0.00	0.20	9	6	IMP-845b16d2	\N	Efectivo	0	0
3532	76	1	4.000000	3.000000	2025-01-29 00:00:00	13	0.00	0.05	4	6	IMP-845b16d2	\N	Efectivo	0	0
3533	76	1	3.950000	3.000000	2025-01-29 00:00:00	13	0.05	0.09	8	4	IMP-845b16d2	\N	Efectivo	0	0
3534	74	1	0.000000	1.000000	2025-01-30 00:00:00	13	0.00	0.86	5	5	IMP-845b16d2	\N	Efectivo	0	0
3535	42	1	45.000000	10.000000	2025-01-30 00:00:00	13	0.00	1.59	4	7	IMP-845b16d2	\N	Efectivo	0	0
3536	74	1	0.000000	1.000000	2025-01-31 00:00:00	13	0.10	1.27	8	3	IMP-845b16d2	\N	Efectivo	0	0
3537	46	2	24.000000	14.000000	2025-01-31 00:00:00	13	0.00	1.80	4	8	IMP-845b16d2	\N	Efectivo	0	0
3538	42	1	44.950000	10.000000	2025-02-01 00:00:00	13	0.05	1.59	6	6	IMP-845b16d2	\N	Efectivo	0	0
3539	76	1	4.000000	3.000000	2025-02-02 00:00:00	13	0.00	0.14	9	3	IMP-845b16d2	\N	Efectivo	0	0
3540	42	1	44.950000	10.000000	2025-02-02 00:00:00	13	0.05	1.47	5	7	IMP-845b16d2	\N	Efectivo	0	0
3541	74	1	0.000000	1.000000	2025-02-03 00:00:00	13	0.00	1.13	8	7	IMP-845b16d2	\N	Efectivo	0	0
3542	43	1	7.950000	2.000000	2025-02-04 00:00:00	13	0.05	0.12	7	3	IMP-845b16d2	\N	Efectivo	0	0
3543	44	1	40.000000	15.000000	2025-02-04 00:00:00	13	0.00	1.14	6	8	IMP-845b16d2	\N	Efectivo	0	0
3544	74	1	0.000000	1.000000	2025-02-04 00:00:00	13	0.00	1.47	4	5	IMP-845b16d2	\N	Efectivo	0	0
3545	44	1	40.000000	15.000000	2025-02-04 00:00:00	13	0.00	0.85	6	6	IMP-845b16d2	\N	Efectivo	0	0
3546	43	1	7.900000	2.000000	2025-02-06 00:00:00	13	0.10	0.17	9	8	IMP-845b16d2	\N	Efectivo	0	0
3547	46	3	36.000000	21.000000	2025-02-06 00:00:00	13	0.00	1.26	6	3	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3548	74	1	0.000000	1.000000	2025-02-06 00:00:00	13	0.00	2.89	7	8	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3549	76	1	4.000000	3.000000	2025-02-07 00:00:00	13	0.00	0.11	6	4	IMP-845b16d2	\N	Efectivo	0	0
3550	76	3	12.000000	9.000000	2025-02-08 00:00:00	13	0.00	0.40	4	4	IMP-845b16d2	\N	Efectivo	0	0
3551	42	1	45.000000	10.000000	2025-02-09 00:00:00	13	0.00	2.10	4	8	IMP-845b16d2	\N	Efectivo	0	0
3552	46	2	24.000000	14.000000	2025-02-10 00:00:00	13	0.00	1.78	5	8	IMP-845b16d2	\N	Efectivo	0	0
3553	46	1	12.000000	7.000000	2025-02-10 00:00:00	13	0.00	0.29	4	8	IMP-845b16d2	\N	Efectivo	0	0
3554	44	1	39.950000	15.000000	2025-02-10 00:00:00	13	0.05	0.71	5	7	IMP-845b16d2	\N	Efectivo	0	0
3555	76	1	3.950000	3.000000	2025-02-10 00:00:00	13	0.05	0.20	9	3	IMP-845b16d2	\N	Efectivo	0	0
3556	76	1	4.000000	3.000000	2025-02-10 00:00:00	13	0.00	0.14	7	3	IMP-845b16d2	\N	Efectivo	0	0
3557	44	1	39.900000	15.000000	2025-02-11 00:00:00	13	0.10	2.71	9	6	IMP-845b16d2	\N	Efectivo	0	0
3558	43	1	7.900000	2.000000	2025-02-12 00:00:00	13	0.10	0.09	6	4	IMP-845b16d2	\N	Efectivo	0	0
3559	43	1	7.950000	2.000000	2025-02-12 00:00:00	13	0.05	0.25	9	4	IMP-845b16d2	\N	Efectivo	0	0
3560	43	1	8.000000	2.000000	2025-02-12 00:00:00	13	0.00	0.14	9	3	IMP-845b16d2	\N	Efectivo	0	0
3561	43	1	8.000000	2.000000	2025-02-12 00:00:00	13	0.00	0.23	7	4	IMP-845b16d2	\N	Efectivo	0	0
3562	42	1	44.950000	10.000000	2025-02-12 00:00:00	13	0.05	1.17	9	8	IMP-845b16d2	\N	Efectivo	0	0
3563	76	1	4.000000	3.000000	2025-02-12 00:00:00	13	0.00	0.09	6	4	IMP-845b16d2	\N	Efectivo	0	0
3564	42	1	45.000000	10.000000	2025-02-13 00:00:00	13	0.00	1.35	5	6	IMP-845b16d2	\N	Efectivo	0	0
3565	42	1	44.900000	10.000000	2025-02-13 00:00:00	13	0.10	1.71	8	4	IMP-845b16d2	\N	Efectivo	0	0
3566	43	1	8.000000	2.000000	2025-02-13 00:00:00	13	0.00	0.13	4	4	IMP-845b16d2	\N	Efectivo	0	0
3567	43	1	7.950000	2.000000	2025-02-13 00:00:00	13	0.05	0.22	8	3	IMP-845b16d2	\N	Efectivo	0	0
3568	74	1	0.000000	1.000000	2025-02-13 00:00:00	13	0.05	3.35	5	4	IMP-845b16d2	\N	Efectivo	0	0
3569	74	1	0.000000	1.000000	2025-02-15 00:00:00	13	0.00	1.39	7	6	IMP-845b16d2	\N	Efectivo	0	0
3570	43	1	8.000000	2.000000	2025-02-16 00:00:00	13	0.00	0.39	9	6	IMP-845b16d2	\N	Efectivo	0	0
3571	74	1	0.000000	1.000000	2025-02-17 00:00:00	13	0.05	1.29	8	6	IMP-845b16d2	\N	Efectivo	0	0
3572	43	1	7.900000	2.000000	2025-02-18 00:00:00	13	0.10	0.11	6	6	IMP-845b16d2	\N	Efectivo	0	0
3573	46	1	11.950000	7.000000	2025-02-21 00:00:00	13	0.05	0.41	6	6	IMP-845b16d2	\N	Efectivo	0	0
3574	46	1	12.000000	7.000000	2025-02-21 00:00:00	13	0.00	0.28	5	3	IMP-845b16d2	\N	Efectivo	0	0
3575	42	1	45.000000	10.000000	2025-02-21 00:00:00	13	0.00	0.66	5	7	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3576	43	1	8.000000	2.000000	2025-02-21 00:00:00	13	0.00	0.38	8	4	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3577	46	1	11.950000	7.000000	2025-02-21 00:00:00	13	0.05	0.98	6	3	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3578	44	1	39.950000	15.000000	2025-02-22 00:00:00	13	0.05	1.13	9	6	IMP-845b16d2	\N	Efectivo	0	0
3579	43	1	8.000000	2.000000	2025-02-22 00:00:00	13	0.00	0.16	7	7	IMP-845b16d2	\N	Efectivo	0	0
3580	74	1	0.000000	1.000000	2025-02-22 00:00:00	13	0.00	2.89	6	7	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3581	74	1	0.000000	1.000000	2025-02-22 00:00:00	13	0.00	2.71	5	4	IMP-845b16d2	\N	Efectivo	0	0
3582	76	1	4.000000	3.000000	2025-02-24 00:00:00	13	0.00	0.09	6	5	IMP-845b16d2	\N	Efectivo	0	0
3583	76	2	8.000000	6.000000	2025-02-24 00:00:00	13	0.00	0.38	6	3	IMP-845b16d2	\N	Efectivo	0	0
3584	44	1	39.950000	15.000000	2025-02-25 00:00:00	13	0.05	1.85	7	7	IMP-845b16d2	\N	Efectivo	0	0
3585	43	1	7.950000	2.000000	2025-02-25 00:00:00	13	0.05	0.32	4	6	IMP-845b16d2	\N	Efectivo	0	0
3586	42	1	45.000000	10.000000	2025-02-25 00:00:00	13	0.00	1.49	5	8	IMP-845b16d2	\N	Efectivo	0	0
3587	44	1	40.000000	15.000000	2025-02-26 00:00:00	13	0.00	1.67	4	8	IMP-845b16d2	\N	Efectivo	0	0
3588	74	1	0.000000	1.000000	2025-02-26 00:00:00	13	0.00	2.96	6	6	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3589	44	1	40.000000	15.000000	2025-02-26 00:00:00	13	0.00	1.89	6	8	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3590	42	1	45.000000	10.000000	2025-02-27 00:00:00	13	0.00	2.07	7	8	IMP-845b16d2	\N	Efectivo	0	0
3591	74	1	0.000000	1.000000	2025-03-01 00:00:00	13	0.00	3.05	6	5	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3592	76	1	4.000000	3.000000	2025-03-01 00:00:00	13	0.00	0.19	5	6	IMP-845b16d2	\N	Efectivo	0	0
3593	43	1	8.000000	2.000000	2025-03-01 00:00:00	13	0.00	0.09	6	7	IMP-845b16d2	\N	Efectivo	0	0
3594	43	1	8.000000	2.000000	2025-03-01 00:00:00	13	0.00	0.18	4	5	IMP-845b16d2	\N	Efectivo	0	0
3595	74	1	0.000000	1.000000	2025-03-02 00:00:00	13	0.05	2.41	8	5	IMP-845b16d2	\N	Efectivo	0	0
3596	42	1	45.000000	10.000000	2025-03-02 00:00:00	13	0.00	1.04	8	8	IMP-845b16d2	\N	Efectivo	0	0
3597	74	1	0.000000	1.000000	2025-03-02 00:00:00	13	0.00	2.19	9	7	IMP-845b16d2	\N	Efectivo	0	0
3598	46	2	24.000000	14.000000	2025-03-03 00:00:00	13	0.00	1.38	9	4	IMP-845b16d2	\N	Efectivo	0	0
3599	44	2	80.000000	30.000000	2025-03-04 00:00:00	13	0.00	4.38	8	8	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3600	46	1	11.900000	7.000000	2025-03-05 00:00:00	13	0.10	1.05	4	8	IMP-845b16d2	\N	Efectivo	0	0
3601	46	1	12.000000	7.000000	2025-03-06 00:00:00	13	0.00	0.88	4	3	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3602	44	1	39.900000	15.000000	2025-03-07 00:00:00	13	0.10	1.73	7	4	IMP-845b16d2	\N	Efectivo	0	0
3603	43	1	8.000000	2.000000	2025-03-07 00:00:00	13	0.00	0.38	6	6	IMP-845b16d2	\N	Efectivo	0	0
3604	42	1	45.000000	10.000000	2025-03-07 00:00:00	13	0.00	0.87	7	5	IMP-845b16d2	\N	Efectivo	0	0
3605	74	3	0.000000	3.000000	2025-03-08 00:00:00	13	0.00	8.02	8	7	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3606	46	2	24.000000	14.000000	2025-03-08 00:00:00	13	0.00	1.99	7	4	IMP-845b16d2	\N	Efectivo	0	0
3607	43	1	8.000000	2.000000	2025-03-08 00:00:00	13	0.00	0.13	8	6	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3608	44	1	40.000000	15.000000	2025-03-09 00:00:00	13	0.00	1.81	9	3	IMP-845b16d2	\N	Efectivo	0	0
3609	46	1	12.000000	7.000000	2025-03-09 00:00:00	13	0.00	0.92	6	7	IMP-845b16d2	\N	Efectivo	0	0
3610	44	1	40.000000	15.000000	2025-03-10 00:00:00	13	0.00	1.38	6	6	IMP-845b16d2	\N	Efectivo	0	0
3611	43	1	8.000000	2.000000	2025-03-11 00:00:00	13	0.00	0.29	9	4	IMP-845b16d2	\N	Efectivo	0	0
3612	44	1	40.000000	15.000000	2025-03-12 00:00:00	13	0.00	1.91	9	4	IMP-845b16d2	\N	Efectivo	0	0
3613	76	1	4.000000	3.000000	2025-03-12 00:00:00	13	0.00	0.09	5	5	IMP-845b16d2	\N	Efectivo	0	0
3614	43	1	8.000000	2.000000	2025-03-13 00:00:00	13	0.00	0.22	9	5	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3615	44	2	79.950000	30.000000	2025-03-14 00:00:00	13	0.05	4.15	6	8	IMP-845b16d2	\N	Efectivo	0	0
3616	76	1	4.000000	3.000000	2025-03-14 00:00:00	13	0.00	0.11	6	3	IMP-845b16d2	\N	Efectivo	0	0
3617	76	1	4.000000	3.000000	2025-03-15 00:00:00	13	0.00	0.19	4	4	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3618	76	1	4.000000	3.000000	2025-03-15 00:00:00	13	0.00	0.13	6	4	IMP-845b16d2	\N	Efectivo	0	0
3619	46	1	12.000000	7.000000	2025-03-15 00:00:00	13	0.00	0.48	4	6	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3620	46	1	12.000000	7.000000	2025-03-15 00:00:00	13	0.00	1.07	8	5	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3621	74	1	0.000000	1.000000	2025-03-16 00:00:00	13	0.05	3.38	7	3	IMP-845b16d2	\N	Efectivo	0	0
3622	76	2	8.000000	6.000000	2025-03-16 00:00:00	13	0.00	0.39	7	8	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3623	43	1	7.900000	2.000000	2025-03-16 00:00:00	13	0.10	0.38	7	5	IMP-845b16d2	\N	Efectivo	0	0
3624	74	1	0.000000	1.000000	2025-03-17 00:00:00	13	0.00	2.67	4	6	IMP-845b16d2	\N	Efectivo	0	0
3625	46	1	12.000000	7.000000	2025-03-17 00:00:00	13	0.00	0.99	9	3	IMP-845b16d2	\N	Efectivo	0	0
3626	74	1	0.000000	1.000000	2025-03-17 00:00:00	13	0.00	1.85	9	7	IMP-845b16d2	\N	Efectivo	0	0
3627	44	1	39.950000	15.000000	2025-03-18 00:00:00	13	0.05	1.23	8	3	IMP-845b16d2	\N	Efectivo	0	0
3628	76	1	4.000000	3.000000	2025-03-20 00:00:00	13	0.00	0.13	7	6	IMP-845b16d2	\N	Efectivo	0	0
3629	43	1	8.000000	2.000000	2025-03-21 00:00:00	13	0.00	0.39	5	6	IMP-845b16d2	\N	Efectivo	0	0
3630	46	1	11.950000	7.000000	2025-03-22 00:00:00	13	0.05	0.28	7	6	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3631	42	1	45.000000	10.000000	2025-03-22 00:00:00	13	0.00	1.31	8	7	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3632	74	1	0.000000	1.000000	2025-03-23 00:00:00	13	0.00	3.47	8	7	IMP-845b16d2	\N	Efectivo	0	0
3633	44	1	40.000000	15.000000	2025-03-23 00:00:00	13	0.00	1.13	9	4	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3634	44	1	39.950000	15.000000	2025-03-24 00:00:00	13	0.05	0.99	5	8	IMP-845b16d2	\N	Efectivo	0	0
3635	76	1	4.000000	3.000000	2025-03-24 00:00:00	13	0.00	0.22	9	8	IMP-845b16d2	\N	Efectivo	0	0
3636	46	1	12.000000	7.000000	2025-03-25 00:00:00	13	0.00	0.88	4	4	IMP-845b16d2	\N	Efectivo	0	0
3637	76	1	4.000000	3.000000	2025-03-25 00:00:00	13	0.00	0.07	9	4	IMP-845b16d2	\N	Efectivo	0	0
3638	43	1	7.950000	2.000000	2025-03-25 00:00:00	13	0.05	0.33	9	7	IMP-845b16d2	\N	Efectivo	0	0
3639	44	2	80.000000	30.000000	2025-03-26 00:00:00	13	0.00	4.11	5	3	IMP-845b16d2	\N	Efectivo	0	0
3640	46	1	12.000000	7.000000	2025-03-27 00:00:00	13	0.00	0.94	5	5	IMP-845b16d2	\N	Efectivo	0	0
3641	76	1	4.000000	3.000000	2025-03-27 00:00:00	13	0.00	0.12	5	6	IMP-845b16d2	\N	Efectivo	0	0
3642	76	3	12.000000	9.000000	2025-03-28 00:00:00	13	0.00	0.14	8	7	IMP-845b16d2	\N	Efectivo	0	0
3643	76	1	3.900000	3.000000	2025-03-29 00:00:00	13	0.10	0.21	5	8	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3644	43	1	7.950000	2.000000	2025-03-29 00:00:00	13	0.05	0.22	5	3	IMP-845b16d2	\N	Efectivo	0	0
3645	42	1	45.000000	10.000000	2025-03-29 00:00:00	13	0.00	0.85	9	5	IMP-845b16d2	\N	Efectivo	0	0
3646	74	1	0.000000	1.000000	2025-03-30 00:00:00	13	0.05	2.08	6	6	IMP-845b16d2	\N	Efectivo	0	0
3647	76	1	3.950000	3.000000	2025-03-31 00:00:00	13	0.05	0.10	9	4	IMP-845b16d2	\N	Efectivo	0	0
3648	74	1	0.000000	1.000000	2025-03-31 00:00:00	13	0.10	3.34	8	4	IMP-845b16d2	\N	Efectivo	0	0
3649	43	1	8.000000	2.000000	2025-03-31 00:00:00	13	0.00	0.09	7	4	IMP-845b16d2	\N	Efectivo	0	0
3650	76	3	12.000000	9.000000	2025-04-01 00:00:00	13	0.00	0.37	4	7	IMP-845b16d2	\N	Efectivo	0	0
3651	42	1	45.000000	10.000000	2025-04-01 00:00:00	13	0.00	1.93	5	8	IMP-845b16d2	\N	Efectivo	0	0
3652	74	1	0.000000	1.000000	2025-04-01 00:00:00	13	0.00	1.17	7	3	IMP-845b16d2	\N	Efectivo	0	0
3653	46	1	11.900000	7.000000	2025-04-02 00:00:00	13	0.10	1.10	5	8	IMP-845b16d2	\N	Efectivo	0	0
3654	74	1	0.000000	1.000000	2025-04-02 00:00:00	13	0.05	2.23	4	5	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3655	76	1	4.000000	3.000000	2025-04-03 00:00:00	13	0.00	0.17	6	8	IMP-845b16d2	\N	Efectivo	0	0
3656	76	1	4.000000	3.000000	2025-04-03 00:00:00	13	0.00	0.12	5	4	IMP-845b16d2	\N	Efectivo	0	0
3657	46	1	11.900000	7.000000	2025-04-03 00:00:00	13	0.10	0.72	4	3	IMP-845b16d2	\N	Efectivo	0	0
3658	44	1	40.000000	15.000000	2025-04-03 00:00:00	13	0.00	1.31	9	8	IMP-845b16d2	\N	Efectivo	0	0
3659	74	1	0.000000	1.000000	2025-04-04 00:00:00	13	0.05	3.75	7	6	IMP-845b16d2	\N	Efectivo	0	0
3660	42	1	45.000000	10.000000	2025-04-04 00:00:00	13	0.00	1.20	9	7	IMP-845b16d2	\N	Efectivo	0	0
3661	44	3	120.000000	45.000000	2025-04-05 00:00:00	13	0.00	6.81	7	8	IMP-845b16d2	\N	Efectivo	0	0
3662	46	1	12.000000	7.000000	2025-04-05 00:00:00	13	0.00	0.56	6	4	IMP-845b16d2	\N	Efectivo	0	0
3663	74	1	0.000000	1.000000	2025-04-05 00:00:00	13	0.00	0.96	7	3	IMP-845b16d2	\N	Efectivo	0	0
3664	46	1	12.000000	7.000000	2025-04-05 00:00:00	13	0.00	1.11	5	7	IMP-845b16d2	\N	Efectivo	0	0
3665	42	1	44.900000	10.000000	2025-04-05 00:00:00	13	0.10	2.11	7	3	IMP-845b16d2	\N	Efectivo	0	0
3666	44	1	39.950000	15.000000	2025-04-06 00:00:00	13	0.05	1.47	6	4	IMP-845b16d2	\N	Efectivo	0	0
3667	43	1	8.000000	2.000000	2025-04-07 00:00:00	13	0.00	0.16	9	8	IMP-845b16d2	\N	Efectivo	0	0
3668	43	2	15.950000	4.000000	2025-04-07 00:00:00	13	0.05	0.65	8	3	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3669	46	2	24.000000	14.000000	2025-04-07 00:00:00	13	0.00	2.21	6	7	IMP-845b16d2	\N	Efectivo	0	0
3670	44	1	39.900000	15.000000	2025-04-07 00:00:00	13	0.10	2.20	7	4	IMP-845b16d2	\N	Efectivo	0	0
3671	74	1	0.000000	1.000000	2025-04-07 00:00:00	13	0.10	3.50	8	7	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3672	46	1	12.000000	7.000000	2025-04-08 00:00:00	13	0.00	0.34	7	5	IMP-845b16d2	\N	Efectivo	0	0
3673	42	1	45.000000	10.000000	2025-04-08 00:00:00	13	0.00	1.96	8	6	IMP-845b16d2	\N	Efectivo	0	0
3674	44	1	40.000000	15.000000	2025-04-08 00:00:00	13	0.00	2.74	6	3	IMP-845b16d2	\N	Efectivo	0	0
3675	44	1	40.000000	15.000000	2025-04-09 00:00:00	13	0.00	2.63	5	5	IMP-845b16d2	\N	Efectivo	0	0
3676	44	1	40.000000	15.000000	2025-04-09 00:00:00	13	0.00	1.35	9	5	IMP-845b16d2	\N	Efectivo	0	0
3677	43	1	8.000000	2.000000	2025-04-10 00:00:00	13	0.00	0.12	4	7	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3678	76	1	4.000000	3.000000	2025-04-10 00:00:00	13	0.00	0.08	4	7	IMP-845b16d2	\N	Efectivo	0	0
3679	43	1	8.000000	2.000000	2025-04-11 00:00:00	13	0.00	0.17	6	8	IMP-845b16d2	\N	Efectivo	0	0
3680	42	1	45.000000	10.000000	2025-04-12 00:00:00	13	0.00	1.44	9	7	IMP-845b16d2	\N	Efectivo	0	0
3681	76	1	4.000000	3.000000	2025-04-12 00:00:00	13	0.00	0.12	8	5	IMP-845b16d2	\N	Efectivo	0	0
3682	43	1	8.000000	2.000000	2025-04-13 00:00:00	13	0.00	0.10	7	4	IMP-845b16d2	\N	Efectivo	0	0
3683	46	1	12.000000	7.000000	2025-04-14 00:00:00	13	0.00	0.80	8	3	IMP-845b16d2	\N	Efectivo	0	0
3684	76	1	4.000000	3.000000	2025-04-14 00:00:00	13	0.00	0.16	6	6	IMP-845b16d2	\N	Efectivo	0	0
3685	42	1	45.000000	10.000000	2025-04-14 00:00:00	13	0.00	2.03	5	8	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3686	44	1	40.000000	15.000000	2025-04-15 00:00:00	13	0.00	1.36	6	3	IMP-845b16d2	\N	Efectivo	0	0
3687	76	2	8.000000	6.000000	2025-04-15 00:00:00	13	0.00	0.40	4	7	IMP-845b16d2	\N	Efectivo	0	0
3688	76	1	4.000000	3.000000	2025-04-15 00:00:00	13	0.00	0.18	7	7	IMP-845b16d2	\N	Efectivo	0	0
3689	76	1	4.000000	3.000000	2025-04-16 00:00:00	13	0.00	0.12	5	7	IMP-845b16d2	\N	Efectivo	0	0
3690	42	1	44.950000	10.000000	2025-04-17 00:00:00	13	0.05	2.11	9	4	IMP-845b16d2	\N	Efectivo	0	0
3691	46	1	12.000000	7.000000	2025-04-17 00:00:00	13	0.00	0.89	7	7	IMP-845b16d2	\N	Efectivo	0	0
3692	46	1	12.000000	7.000000	2025-04-17 00:00:00	13	0.00	0.32	5	8	IMP-845b16d2	\N	Efectivo	0	0
3693	46	1	12.000000	7.000000	2025-04-17 00:00:00	13	0.00	0.34	6	3	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3694	43	1	8.000000	2.000000	2025-04-18 00:00:00	13	0.00	0.20	7	8	IMP-845b16d2	\N	Efectivo	0	0
3695	46	1	11.950000	7.000000	2025-04-19 00:00:00	13	0.05	0.42	9	3	IMP-845b16d2	\N	Efectivo	0	0
3696	43	1	8.000000	2.000000	2025-04-20 00:00:00	13	0.00	0.15	5	6	IMP-845b16d2	\N	Efectivo	0	0
3697	46	1	12.000000	7.000000	2025-04-21 00:00:00	13	0.00	0.68	5	8	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3698	43	1	8.000000	2.000000	2025-04-22 00:00:00	13	0.00	0.11	6	7	IMP-845b16d2	\N	Efectivo	0	0
3699	42	1	45.000000	10.000000	2025-04-23 00:00:00	13	0.00	0.89	6	3	IMP-845b16d2	\N	Efectivo	0	0
3700	42	1	45.000000	10.000000	2025-04-25 00:00:00	13	0.00	0.60	9	6	IMP-845b16d2	\N	Efectivo	0	0
3701	43	1	7.950000	2.000000	2025-04-25 00:00:00	13	0.05	0.38	9	7	IMP-845b16d2	\N	Efectivo	0	0
3702	76	1	3.950000	3.000000	2025-04-25 00:00:00	13	0.05	0.17	7	4	IMP-845b16d2	\N	Efectivo	0	0
3703	43	1	7.950000	2.000000	2025-04-25 00:00:00	13	0.05	0.15	9	7	IMP-845b16d2	\N	Efectivo	0	0
3704	44	1	39.900000	15.000000	2025-04-26 00:00:00	13	0.10	1.77	7	3	IMP-845b16d2	\N	Efectivo	0	0
3705	46	3	36.000000	21.000000	2025-04-26 00:00:00	13	0.00	1.52	6	6	IMP-845b16d2	\N	Efectivo	0	0
3706	43	1	8.000000	2.000000	2025-04-26 00:00:00	13	0.00	0.28	6	5	IMP-845b16d2	\N	Efectivo	0	0
3707	74	1	0.000000	1.000000	2025-04-27 00:00:00	13	0.00	1.93	4	7	IMP-845b16d2	\N	Efectivo	0	0
3708	43	1	8.000000	2.000000	2025-04-28 00:00:00	13	0.00	0.11	8	3	IMP-845b16d2	\N	Efectivo	0	0
3709	43	1	8.000000	2.000000	2025-04-28 00:00:00	13	0.00	0.21	4	8	IMP-845b16d2	\N	Efectivo	0	0
3710	74	1	0.000000	1.000000	2025-04-29 00:00:00	13	0.00	3.63	9	7	IMP-845b16d2	\N	Efectivo	0	0
3711	44	1	40.000000	15.000000	2025-04-29 00:00:00	13	0.00	0.97	8	6	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3712	42	1	45.000000	10.000000	2025-04-30 00:00:00	13	0.00	0.73	6	5	IMP-845b16d2	\N	Efectivo	0	0
3713	46	1	11.950000	7.000000	2025-04-30 00:00:00	13	0.05	0.52	8	6	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
3714	44	1	40.000000	15.000000	2025-05-01 00:00:00	13	0.00	2.39	8	4	IMP-845b16d2	\N	Efectivo	0	0
3715	76	1	4.000000	3.000000	2025-05-01 00:00:00	13	0.00	0.20	4	3	IMP-845b16d2	\N	Efectivo	0	0
3716	46	1	12.000000	7.000000	2025-05-03 00:00:00	13	0.00	0.26	4	3	IMP-845b16d2	\N	Efectivo	0	0
3717	42	1	44.950000	10.000000	2025-05-03 00:00:00	13	0.05	0.72	9	5	IMP-845b16d2	\N	Efectivo	0	0
3718	43	1	8.000000	2.000000	2025-05-03 00:00:00	13	0.00	0.21	4	5	IMP-845b16d2	\N	Efectivo	0	0
3719	74	1	0.000000	1.000000	2025-05-04 00:00:00	13	0.05	1.43	6	6	IMP-845b16d2	\N	Efectivo	0	0
3720	43	1	8.000000	2.000000	2025-05-04 00:00:00	13	0.00	0.23	8	6	IMP-845b16d2	\N	Efectivo	0	0
3721	42	1	45.000000	10.000000	2025-05-04 00:00:00	13	0.00	1.85	6	6	IMP-845b16d2	\N	Efectivo	0	0
3722	46	1	12.000000	7.000000	2025-05-05 00:00:00	13	0.00	0.35	5	4	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3723	43	1	8.000000	2.000000	2025-05-06 00:00:00	13	0.00	0.36	9	3	IMP-845b16d2	\N	Efectivo	0	0
3724	43	1	8.000000	2.000000	2025-05-06 00:00:00	13	0.00	0.19	4	3	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3725	76	3	12.000000	9.000000	2025-05-06 00:00:00	13	0.00	0.43	7	8	IMP-845b16d2	\N	Efectivo	0	0
3726	46	1	12.000000	7.000000	2025-05-07 00:00:00	13	0.00	1.06	4	5	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3727	44	1	40.000000	15.000000	2025-05-07 00:00:00	13	0.00	1.73	6	7	IMP-845b16d2	\N	Efectivo	0	0
3728	43	3	23.950000	6.000000	2025-05-08 00:00:00	13	0.05	0.74	6	4	IMP-845b16d2	\N	Efectivo	0	0
3729	42	2	90.000000	20.000000	2025-05-08 00:00:00	13	0.00	4.34	7	6	IMP-845b16d2	\N	Efectivo	0	0
3730	43	1	8.000000	2.000000	2025-05-11 00:00:00	13	0.00	0.27	6	7	IMP-845b16d2	\N	Efectivo	0	0
3731	44	1	40.000000	15.000000	2025-05-11 00:00:00	13	0.00	1.02	8	5	IMP-845b16d2	\N	Efectivo	0	0
3732	46	1	12.000000	7.000000	2025-05-11 00:00:00	13	0.00	0.68	9	7	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3733	46	2	24.000000	14.000000	2025-05-11 00:00:00	13	0.00	1.55	7	4	IMP-845b16d2	\N	Efectivo	0	0
3734	44	1	40.000000	15.000000	2025-05-12 00:00:00	13	0.00	1.21	7	5	IMP-845b16d2	\N	Efectivo	0	0
3735	76	1	3.950000	3.000000	2025-05-12 00:00:00	13	0.05	0.08	4	8	IMP-845b16d2	\N	Efectivo	0	0
3736	46	2	24.000000	14.000000	2025-05-12 00:00:00	13	0.00	2.39	7	7	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3737	42	1	45.000000	10.000000	2025-05-13 00:00:00	13	0.00	0.58	8	6	IMP-845b16d2	\N	Efectivo	0	0
3738	76	1	4.000000	3.000000	2025-05-13 00:00:00	13	0.00	0.13	9	7	IMP-845b16d2	\N	Efectivo	0	0
3739	44	1	39.950000	15.000000	2025-05-14 00:00:00	13	0.05	2.55	6	6	IMP-845b16d2	\N	Efectivo	0	0
3740	44	3	120.000000	45.000000	2025-05-14 00:00:00	13	0.00	3.39	9	8	IMP-845b16d2	\N	Efectivo	0	0
3741	43	1	8.000000	2.000000	2025-05-15 00:00:00	13	0.00	0.09	6	8	IMP-845b16d2	Envío prioritario	Efectivo	0	0
3742	44	1	39.950000	15.000000	2025-05-15 00:00:00	13	0.05	1.66	7	7	IMP-845b16d2	\N	Efectivo	0	0
3743	76	1	4.000000	3.000000	2025-05-15 00:00:00	13	0.00	0.22	4	7	IMP-845b16d2	\N	Efectivo	0	0
3744	74	1	0.000000	1.000000	2025-05-16 00:00:00	13	0.00	2.78	4	3	IMP-845b16d2	\N	Efectivo	0	0
3745	43	1	7.900000	2.000000	2025-05-16 00:00:00	13	0.10	0.15	9	7	IMP-845b16d2	\N	Efectivo	0	0
3746	74	1	0.000000	1.000000	2025-05-17 00:00:00	13	0.05	3.38	9	3	IMP-845b16d2	\N	Efectivo	0	0
3747	44	1	39.900000	15.000000	2025-05-17 00:00:00	13	0.10	2.26	4	8	IMP-845b16d2	\N	Efectivo	0	0
3748	43	1	8.000000	2.000000	2025-05-19 00:00:00	13	0.00	0.18	5	4	IMP-845b16d2	\N	Efectivo	0	0
3749	76	1	4.000000	3.000000	2025-05-19 00:00:00	13	0.00	0.11	7	7	IMP-845b16d2	\N	Efectivo	0	0
3750	76	1	4.000000	3.000000	2025-05-19 00:00:00	13	0.00	0.06	6	5	IMP-845b16d2	\N	Efectivo	0	0
3751	42	1	44.950000	10.000000	2025-05-19 00:00:00	13	0.05	0.85	8	8	IMP-845b16d2	\N	Efectivo	0	0
2664	41	1	5.000000	2.000000	2024-11-23 00:00:00	13	0.00	0.09	7	4	IMP-36f45486	\N	Efectivo	0	0
2665	41	1	4.900000	2.000000	2024-11-23 00:00:00	13	0.10	0.12	6	3	IMP-dcc5b90a	Envío prioritario	Efectivo	0	0
2666	43	1	7.950000	2.000000	2024-11-24 00:00:00	13	0.05	0.24	5	5	IMP-96e7158c	\N	Efectivo	0	0
2667	43	1	7.900000	2.000000	2024-11-24 00:00:00	13	0.10	0.39	4	5	IMP-53f756ba	\N	Efectivo	0	0
2668	45	1	24.950000	10.000000	2024-11-25 00:00:00	13	0.05	2.54	5	4	IMP-d875eeed	\N	Efectivo	0	0
2669	46	1	11.950000	7.000000	2024-11-26 00:00:00	13	0.05	0.47	7	6	IMP-bc907530	Envío prioritario	Efectivo	0	0
2670	41	1	5.000000	2.000000	2024-11-26 00:00:00	13	0.00	0.17	5	8	IMP-147950c5	\N	Efectivo	0	0
2671	44	1	40.000000	15.000000	2024-11-26 00:00:00	13	0.00	1.16	9	8	IMP-6bd7a49c	\N	Efectivo	0	0
2672	46	1	12.000000	7.000000	2024-11-27 00:00:00	13	0.00	0.37	4	5	IMP-336e6873	\N	Efectivo	0	0
2673	42	3	135.000000	30.000000	2024-11-28 00:00:00	13	0.00	5.47	5	6	IMP-6e66e649	\N	Efectivo	0	0
2674	43	1	8.000000	2.000000	2024-11-29 00:00:00	13	0.00	0.19	7	4	IMP-4b7f696b	\N	Efectivo	0	0
2675	45	1	25.000000	10.000000	2024-11-29 00:00:00	13	0.00	2.71	9	4	IMP-a5120050	\N	Efectivo	0	0
2676	44	1	39.950000	15.000000	2024-11-29 00:00:00	13	0.05	0.60	9	3	IMP-7f9a2770	\N	Efectivo	0	0
2677	44	1	39.950000	15.000000	2024-11-30 00:00:00	13	0.05	1.42	9	3	IMP-a8194e47	\N	Efectivo	0	0
2678	45	1	24.950000	10.000000	2024-12-01 00:00:00	13	0.05	2.46	4	4	IMP-de810f43	Envío prioritario	Efectivo	0	0
2679	46	1	11.900000	7.000000	2024-12-01 00:00:00	13	0.10	0.76	8	7	IMP-e11fb906	\N	Efectivo	0	0
2680	41	1	5.000000	2.000000	2024-12-02 00:00:00	13	0.00	0.11	6	6	IMP-260acb85	\N	Efectivo	0	0
2681	41	1	5.000000	2.000000	2024-12-02 00:00:00	13	0.00	0.16	7	7	IMP-db3ed1fe	\N	Efectivo	0	0
2682	41	1	4.900000	2.000000	2024-12-02 00:00:00	13	0.10	0.18	9	5	IMP-ca16a30b	\N	Efectivo	0	0
2683	41	3	14.900000	6.000000	2024-12-03 00:00:00	13	0.10	0.58	9	4	IMP-2282cc51	\N	Efectivo	0	0
2684	43	1	8.000000	2.000000	2024-12-03 00:00:00	13	0.00	0.15	6	3	IMP-f116a108	\N	Efectivo	0	0
2685	42	1	45.000000	10.000000	2024-12-03 00:00:00	13	0.00	1.78	6	4	IMP-150ac3e4	\N	Efectivo	0	0
2686	44	1	40.000000	15.000000	2024-12-05 00:00:00	13	0.00	1.02	6	8	IMP-94e5fcd0	\N	Efectivo	0	0
2687	44	1	39.950000	15.000000	2024-12-06 00:00:00	13	0.05	1.21	9	7	IMP-49eae717	\N	Efectivo	0	0
2688	43	2	16.000000	4.000000	2024-12-06 00:00:00	13	0.00	0.33	6	4	IMP-214230e0	\N	Efectivo	0	0
2689	44	1	40.000000	15.000000	2024-12-07 00:00:00	13	0.00	0.57	6	8	IMP-162d5f8d	\N	Efectivo	0	0
2690	43	1	7.900000	2.000000	2024-12-07 00:00:00	13	0.10	0.32	7	4	IMP-d70e10d5	Envío prioritario	Efectivo	0	0
2691	45	1	25.000000	10.000000	2024-12-07 00:00:00	13	0.00	2.54	5	8	IMP-924cd53d	\N	Efectivo	0	0
2692	43	1	7.900000	2.000000	2024-12-07 00:00:00	13	0.10	0.38	7	4	IMP-877349d3	\N	Efectivo	0	0
2693	42	1	44.900000	10.000000	2024-12-09 00:00:00	13	0.10	1.79	4	8	IMP-85acc481	\N	Efectivo	0	0
2694	41	1	5.000000	2.000000	2024-12-09 00:00:00	13	0.00	0.17	4	3	IMP-cdd8e6fd	\N	Efectivo	0	0
2695	44	1	40.000000	15.000000	2024-12-10 00:00:00	13	0.00	2.01	4	5	IMP-59502a0e	\N	Efectivo	0	0
2696	44	2	79.950000	30.000000	2024-12-10 00:00:00	13	0.05	3.49	7	3	IMP-5fe87848	\N	Efectivo	0	0
2697	42	1	45.000000	10.000000	2024-12-12 00:00:00	13	0.00	1.63	9	7	IMP-d16a7d95	\N	Efectivo	0	0
2698	43	3	24.000000	6.000000	2024-12-13 00:00:00	13	0.00	0.85	5	5	IMP-b327cf6a	\N	Efectivo	0	0
2699	45	1	25.000000	10.000000	2024-12-14 00:00:00	13	0.00	2.56	4	4	IMP-2961a4a6	\N	Efectivo	0	0
2700	44	1	40.000000	15.000000	2024-12-14 00:00:00	13	0.00	1.83	5	5	IMP-eee938b0	\N	Efectivo	0	0
2701	44	1	39.950000	15.000000	2024-12-14 00:00:00	13	0.05	1.88	5	3	IMP-e7492696	\N	Efectivo	0	0
2702	45	1	24.900000	10.000000	2024-12-16 00:00:00	13	0.10	0.84	6	5	IMP-5d0525ce	\N	Efectivo	0	0
2703	41	1	5.000000	2.000000	2024-12-17 00:00:00	13	0.00	0.11	7	8	IMP-d683a6d7	\N	Efectivo	0	0
2704	42	1	44.900000	10.000000	2024-12-17 00:00:00	13	0.10	0.94	5	5	IMP-19fc0e85	\N	Efectivo	0	0
2705	43	1	7.900000	2.000000	2024-12-20 00:00:00	13	0.10	0.30	7	3	IMP-d7e3e74e	\N	Efectivo	0	0
2706	46	1	11.950000	7.000000	2024-12-20 00:00:00	13	0.05	0.97	9	6	IMP-5b7104a6	\N	Efectivo	0	0
2707	45	1	25.000000	10.000000	2024-12-21 00:00:00	13	0.00	2.05	8	8	IMP-6b380486	\N	Efectivo	0	0
2708	41	1	5.000000	2.000000	2024-12-21 00:00:00	13	0.00	0.22	7	4	IMP-f992ac29	\N	Efectivo	0	0
2709	46	1	11.900000	7.000000	2024-12-22 00:00:00	13	0.10	1.21	8	8	IMP-cc7d1ac4	\N	Efectivo	0	0
2710	44	1	40.000000	15.000000	2024-12-22 00:00:00	13	0.00	0.81	7	8	IMP-041bc1c0	\N	Efectivo	0	0
2711	42	1	45.000000	10.000000	2024-12-23 00:00:00	13	0.00	1.73	4	8	IMP-35703af2	\N	Efectivo	0	0
2712	46	2	24.000000	14.000000	2024-12-23 00:00:00	13	0.00	2.33	7	5	IMP-9d394934	\N	Efectivo	0	0
2713	43	1	8.000000	2.000000	2024-12-26 00:00:00	13	0.00	0.34	8	7	IMP-715e9cd3	\N	Efectivo	0	0
2714	41	1	5.000000	2.000000	2024-12-26 00:00:00	13	0.00	0.12	4	6	IMP-7b91f2f2	\N	Efectivo	0	0
2715	46	1	12.000000	7.000000	2024-12-26 00:00:00	13	0.00	0.75	4	6	IMP-cab56bb7	\N	Efectivo	0	0
2716	46	1	12.000000	7.000000	2024-12-27 00:00:00	13	0.00	1.09	9	6	IMP-c67bd43d	\N	Efectivo	0	0
2717	41	1	5.000000	2.000000	2024-12-27 00:00:00	13	0.00	0.17	6	7	IMP-d54255a3	\N	Efectivo	0	0
2718	45	1	24.950000	10.000000	2024-12-27 00:00:00	13	0.05	2.52	4	5	IMP-6cb22e76	Envío prioritario	Efectivo	0	0
2719	43	1	8.000000	2.000000	2024-12-27 00:00:00	13	0.00	0.30	4	4	IMP-596bc6e5	\N	Efectivo	0	0
2720	42	1	44.900000	10.000000	2024-12-28 00:00:00	13	0.10	0.72	4	6	IMP-b9b5a495	\N	Efectivo	0	0
2721	44	1	40.000000	15.000000	2024-12-28 00:00:00	13	0.00	1.76	9	8	IMP-f23fd66c	\N	Efectivo	0	0
2722	45	2	49.950000	20.000000	2024-12-29 00:00:00	13	0.05	5.86	7	6	IMP-25d9741b	\N	Efectivo	0	0
2723	46	1	12.000000	7.000000	2024-12-29 00:00:00	13	0.00	0.26	4	4	IMP-a515ccc7	\N	Efectivo	0	0
2724	41	1	4.900000	2.000000	2024-12-29 00:00:00	13	0.10	0.17	6	8	IMP-141652de	\N	Efectivo	0	0
2725	42	1	44.950000	10.000000	2024-12-29 00:00:00	13	0.05	0.86	7	3	IMP-da777bec	\N	Efectivo	0	0
2726	44	1	40.000000	15.000000	2024-12-30 00:00:00	13	0.00	2.23	9	6	IMP-ece44d60	\N	Efectivo	0	0
2727	42	1	45.000000	10.000000	2025-01-01 00:00:00	13	0.00	0.70	7	7	IMP-2caa3d2c	\N	Efectivo	0	0
2728	44	1	39.950000	15.000000	2025-01-01 00:00:00	13	0.05	1.56	5	4	IMP-4b48a607	\N	Efectivo	0	0
2729	46	1	11.950000	7.000000	2025-01-01 00:00:00	13	0.05	0.47	4	3	IMP-3ac64376	\N	Efectivo	0	0
2730	43	1	8.000000	2.000000	2025-01-01 00:00:00	13	0.00	0.13	8	3	IMP-7af8cb99	\N	Efectivo	0	0
2731	42	1	44.900000	10.000000	2025-01-02 00:00:00	13	0.10	0.86	5	5	IMP-5f66c6c0	\N	Efectivo	0	0
2732	44	1	39.950000	15.000000	2025-01-02 00:00:00	13	0.05	2.19	5	4	IMP-d6af71ce	\N	Efectivo	0	0
2733	44	1	39.950000	15.000000	2025-01-02 00:00:00	13	0.05	1.58	6	7	IMP-8c8cd997	Envío prioritario	Efectivo	0	0
2734	43	1	8.000000	2.000000	2025-01-03 00:00:00	13	0.00	0.18	5	8	IMP-148543e2	\N	Efectivo	0	0
2735	43	1	8.000000	2.000000	2025-01-04 00:00:00	13	0.00	0.15	7	5	IMP-ed68729c	\N	Efectivo	0	0
2736	45	1	25.000000	10.000000	2025-01-04 00:00:00	13	0.00	0.91	6	7	IMP-5d1e1361	\N	Efectivo	0	0
2737	41	1	4.950000	2.000000	2025-01-04 00:00:00	13	0.05	0.05	7	3	IMP-957ce9dd	\N	Efectivo	0	0
2738	41	1	4.950000	2.000000	2025-01-05 00:00:00	13	0.05	0.22	4	7	IMP-c77141ca	\N	Efectivo	0	0
2739	43	3	23.900000	6.000000	2025-01-06 00:00:00	13	0.10	0.49	8	3	IMP-92207925	\N	Efectivo	0	0
2740	41	3	14.950000	6.000000	2025-01-06 00:00:00	13	0.05	0.38	7	4	IMP-fc3dac8c	\N	Efectivo	0	0
2741	44	3	119.900000	45.000000	2025-01-06 00:00:00	13	0.10	3.64	4	8	IMP-c88b5941	Regalo para cliente	Efectivo	0	0
2742	44	1	40.000000	15.000000	2025-01-08 00:00:00	13	0.00	1.36	4	6	IMP-9ca2f299	Regalo para cliente	Efectivo	0	0
2743	46	3	36.000000	21.000000	2025-01-08 00:00:00	13	0.00	2.32	6	6	IMP-ee44e4bd	\N	Efectivo	0	0
2744	45	1	25.000000	10.000000	2025-01-08 00:00:00	13	0.00	2.09	8	6	IMP-c31e0140	\N	Efectivo	0	0
2745	43	1	7.950000	2.000000	2025-01-09 00:00:00	13	0.05	0.14	4	7	IMP-c435b902	\N	Efectivo	0	0
2746	44	1	40.000000	15.000000	2025-01-10 00:00:00	13	0.00	2.32	8	7	IMP-8b498a3f	\N	Efectivo	0	0
2747	41	1	5.000000	2.000000	2025-01-10 00:00:00	13	0.00	0.22	8	8	IMP-ba94a1c0	\N	Efectivo	0	0
2748	43	1	8.000000	2.000000	2025-01-10 00:00:00	13	0.00	0.35	9	6	IMP-316909b2	\N	Efectivo	0	0
2749	42	1	45.000000	10.000000	2025-01-11 00:00:00	13	0.00	1.57	8	3	IMP-65fff75c	\N	Efectivo	0	0
2750	46	1	11.900000	7.000000	2025-01-11 00:00:00	13	0.10	0.38	8	6	IMP-ab18293f	\N	Efectivo	0	0
2751	44	1	40.000000	15.000000	2025-01-11 00:00:00	13	0.00	0.73	6	5	IMP-bc0a17b1	\N	Efectivo	0	0
2752	41	1	4.900000	2.000000	2025-01-12 00:00:00	13	0.10	0.13	5	6	IMP-51459121	Regalo para cliente	Efectivo	0	0
2753	45	1	25.000000	10.000000	2025-01-12 00:00:00	13	0.00	3.06	9	3	IMP-8174213f	\N	Efectivo	0	0
2754	45	2	50.000000	20.000000	2025-01-12 00:00:00	13	0.00	4.91	5	8	IMP-6f1a6faa	\N	Efectivo	0	0
2755	46	1	11.950000	7.000000	2025-01-13 00:00:00	13	0.05	0.38	4	4	IMP-910d201a	\N	Efectivo	0	0
2756	41	1	5.000000	2.000000	2025-01-14 00:00:00	13	0.00	0.21	9	7	IMP-61b22263	\N	Efectivo	0	0
2757	46	3	36.000000	21.000000	2025-01-14 00:00:00	13	0.00	2.10	4	3	IMP-35adbb8e	\N	Efectivo	0	0
2758	45	3	75.000000	30.000000	2025-01-15 00:00:00	13	0.00	7.29	7	5	IMP-27cdc07e	\N	Efectivo	0	0
2759	46	1	11.950000	7.000000	2025-01-15 00:00:00	13	0.05	0.33	4	8	IMP-d29d9b2d	\N	Efectivo	0	0
2760	42	1	45.000000	10.000000	2025-01-16 00:00:00	13	0.00	0.92	6	8	IMP-9bb8999e	\N	Efectivo	0	0
2761	46	1	12.000000	7.000000	2025-01-16 00:00:00	13	0.00	1.11	8	5	IMP-3b1c2d09	\N	Efectivo	0	0
2762	43	1	7.900000	2.000000	2025-01-17 00:00:00	13	0.10	0.10	6	5	IMP-635241d4	\N	Efectivo	0	0
2763	46	1	12.000000	7.000000	2025-01-17 00:00:00	13	0.00	0.36	5	3	IMP-56a96b85	\N	Efectivo	0	0
2764	43	1	8.000000	2.000000	2025-01-17 00:00:00	13	0.00	0.34	6	4	IMP-fa3641a4	\N	Efectivo	0	0
2765	45	1	25.000000	10.000000	2025-01-17 00:00:00	13	0.00	1.61	8	4	IMP-1c45c036	\N	Efectivo	0	0
2766	43	3	23.900000	6.000000	2025-01-18 00:00:00	13	0.10	1.05	4	3	IMP-2e002e17	Envío prioritario	Efectivo	0	0
2767	45	1	25.000000	10.000000	2025-01-18 00:00:00	13	0.00	2.66	9	6	IMP-eb02b18b	\N	Efectivo	0	0
2768	43	1	8.000000	2.000000	2025-01-18 00:00:00	13	0.00	0.26	5	5	IMP-7f7be6f4	\N	Efectivo	0	0
2769	44	1	40.000000	15.000000	2025-01-18 00:00:00	13	0.00	2.67	5	3	IMP-23a23fcf	\N	Efectivo	0	0
2770	46	1	12.000000	7.000000	2025-01-19 00:00:00	13	0.00	0.62	4	6	IMP-7e01b0c5	\N	Efectivo	0	0
2771	44	1	40.000000	15.000000	2025-01-19 00:00:00	13	0.00	2.64	5	8	IMP-1b69cbc8	\N	Efectivo	0	0
2772	42	1	45.000000	10.000000	2025-01-20 00:00:00	13	0.00	1.32	6	7	IMP-ca8a8b46	\N	Efectivo	0	0
2773	43	1	7.950000	2.000000	2025-01-20 00:00:00	13	0.05	0.15	9	3	IMP-745c7a03	\N	Efectivo	0	0
2774	44	1	40.000000	15.000000	2025-01-20 00:00:00	13	0.00	1.70	9	3	IMP-12fb35f3	\N	Efectivo	0	0
2775	41	1	5.000000	2.000000	2025-01-20 00:00:00	13	0.00	0.14	4	3	IMP-35fda730	\N	Efectivo	0	0
2776	44	1	39.900000	15.000000	2025-01-21 00:00:00	13	0.10	1.87	8	6	IMP-984b86e5	Regalo para cliente	Efectivo	0	0
2777	45	1	24.900000	10.000000	2025-01-21 00:00:00	13	0.10	3.65	4	4	IMP-ed2833e4	\N	Efectivo	0	0
2778	46	1	12.000000	7.000000	2025-01-21 00:00:00	13	0.00	0.70	8	3	IMP-82b1e332	\N	Efectivo	0	0
2779	46	1	11.950000	7.000000	2025-01-22 00:00:00	13	0.05	0.94	8	4	IMP-78f7a096	\N	Efectivo	0	0
2780	41	1	4.950000	2.000000	2025-01-22 00:00:00	13	0.05	0.13	4	6	IMP-a15959a3	\N	Efectivo	0	0
2781	44	1	39.950000	15.000000	2025-01-22 00:00:00	13	0.05	1.77	4	4	IMP-bc4ef37f	\N	Efectivo	0	0
2782	44	1	39.900000	15.000000	2025-01-22 00:00:00	13	0.10	1.57	4	8	IMP-1e525bf3	\N	Efectivo	0	0
2783	42	1	45.000000	10.000000	2025-01-23 00:00:00	13	0.00	1.13	7	5	IMP-24857b1a	\N	Efectivo	0	0
2784	43	1	8.000000	2.000000	2025-01-23 00:00:00	13	0.00	0.17	7	8	IMP-6349c7af	\N	Efectivo	0	0
2785	41	1	4.950000	2.000000	2025-01-23 00:00:00	13	0.05	0.06	8	8	IMP-c2fdb394	\N	Efectivo	0	0
2786	46	1	11.900000	7.000000	2025-01-24 00:00:00	13	0.10	1.16	9	6	IMP-eaa926be	\N	Efectivo	0	0
2787	42	2	90.000000	20.000000	2025-01-24 00:00:00	13	0.00	2.89	4	4	IMP-367a2836	\N	Efectivo	0	0
2788	41	1	5.000000	2.000000	2025-01-25 00:00:00	13	0.00	0.13	6	6	IMP-2b81d010	\N	Efectivo	0	0
2789	43	2	16.000000	4.000000	2025-01-25 00:00:00	13	0.00	0.68	5	4	IMP-2005c447	\N	Efectivo	0	0
2790	44	1	40.000000	15.000000	2025-01-26 00:00:00	13	0.00	1.53	6	4	IMP-404f3d5f	\N	Efectivo	0	0
2791	41	1	5.000000	2.000000	2025-01-26 00:00:00	13	0.00	0.19	4	7	IMP-d40e37a8	\N	Efectivo	0	0
2792	44	1	40.000000	15.000000	2025-01-27 00:00:00	13	0.00	1.39	4	5	IMP-1edf3b9c	\N	Efectivo	0	0
2793	45	3	75.000000	30.000000	2025-01-28 00:00:00	13	0.00	9.63	8	6	IMP-03a48dbf	\N	Efectivo	0	0
2794	43	1	8.000000	2.000000	2025-01-28 00:00:00	13	0.00	0.20	9	6	IMP-9db94b95	\N	Efectivo	0	0
2795	41	1	5.000000	2.000000	2025-01-29 00:00:00	13	0.00	0.05	4	6	IMP-a981042c	\N	Efectivo	0	0
2796	41	1	4.950000	2.000000	2025-01-29 00:00:00	13	0.05	0.09	8	4	IMP-bfe36410	\N	Efectivo	0	0
2797	45	1	25.000000	10.000000	2025-01-30 00:00:00	13	0.00	0.86	5	5	IMP-323f24b4	\N	Efectivo	0	0
2798	42	1	45.000000	10.000000	2025-01-30 00:00:00	13	0.00	1.59	4	7	IMP-09d6c57b	\N	Efectivo	0	0
2799	45	1	24.900000	10.000000	2025-01-31 00:00:00	13	0.10	1.27	8	3	IMP-87e4a9b9	\N	Efectivo	0	0
2800	46	2	24.000000	14.000000	2025-01-31 00:00:00	13	0.00	1.80	4	8	IMP-2b101fe7	\N	Efectivo	0	0
2801	42	1	44.950000	10.000000	2025-02-01 00:00:00	13	0.05	1.59	6	6	IMP-0ba8b5a2	\N	Efectivo	0	0
2802	41	1	5.000000	2.000000	2025-02-02 00:00:00	13	0.00	0.14	9	3	IMP-f8d35054	\N	Efectivo	0	0
2803	42	1	44.950000	10.000000	2025-02-02 00:00:00	13	0.05	1.47	5	7	IMP-5a176533	\N	Efectivo	0	0
2804	45	1	25.000000	10.000000	2025-02-03 00:00:00	13	0.00	1.13	8	7	IMP-08e55d95	\N	Efectivo	0	0
2805	43	1	7.950000	2.000000	2025-02-04 00:00:00	13	0.05	0.12	7	3	IMP-60fce869	\N	Efectivo	0	0
2806	44	1	40.000000	15.000000	2025-02-04 00:00:00	13	0.00	1.14	6	8	IMP-873aed7f	\N	Efectivo	0	0
2807	45	1	25.000000	10.000000	2025-02-04 00:00:00	13	0.00	1.47	4	5	IMP-41d18dbd	\N	Efectivo	0	0
2808	44	1	40.000000	15.000000	2025-02-04 00:00:00	13	0.00	0.85	6	6	IMP-f46c6681	\N	Efectivo	0	0
2809	43	1	7.900000	2.000000	2025-02-06 00:00:00	13	0.10	0.17	9	8	IMP-e9b40795	\N	Efectivo	0	0
4133	13	10	45.000000	20.600000	2025-12-08 16:49:47.015247	10	0.00	0.00	\N	13	edf9aace	\N	Efectivo	0	0
2810	46	3	36.000000	21.000000	2025-02-06 00:00:00	13	0.00	1.26	6	3	IMP-8ee58471	Envío prioritario	Efectivo	0	0
2811	45	1	25.000000	10.000000	2025-02-06 00:00:00	13	0.00	2.89	7	8	IMP-055d11f4	Envío prioritario	Efectivo	0	0
2812	41	1	5.000000	2.000000	2025-02-07 00:00:00	13	0.00	0.11	6	4	IMP-f564d4fe	\N	Efectivo	0	0
2813	41	3	15.000000	6.000000	2025-02-08 00:00:00	13	0.00	0.40	4	4	IMP-1668f2e1	\N	Efectivo	0	0
2814	42	1	45.000000	10.000000	2025-02-09 00:00:00	13	0.00	2.10	4	8	IMP-7f9e7e3f	\N	Efectivo	0	0
2815	46	2	24.000000	14.000000	2025-02-10 00:00:00	13	0.00	1.78	5	8	IMP-f04ebbde	\N	Efectivo	0	0
2816	46	1	12.000000	7.000000	2025-02-10 00:00:00	13	0.00	0.29	4	8	IMP-c138dc36	\N	Efectivo	0	0
2817	44	1	39.950000	15.000000	2025-02-10 00:00:00	13	0.05	0.71	5	7	IMP-f539474b	\N	Efectivo	0	0
2818	41	1	4.950000	2.000000	2025-02-10 00:00:00	13	0.05	0.20	9	3	IMP-4b0e8198	\N	Efectivo	0	0
2819	41	1	5.000000	2.000000	2025-02-10 00:00:00	13	0.00	0.14	7	3	IMP-3d8203c3	\N	Efectivo	0	0
2820	44	1	39.900000	15.000000	2025-02-11 00:00:00	13	0.10	2.71	9	6	IMP-1b96a3f3	\N	Efectivo	0	0
2821	43	1	7.900000	2.000000	2025-02-12 00:00:00	13	0.10	0.09	6	4	IMP-8ad49598	\N	Efectivo	0	0
2822	43	1	7.950000	2.000000	2025-02-12 00:00:00	13	0.05	0.25	9	4	IMP-d277a66b	\N	Efectivo	0	0
2823	43	1	8.000000	2.000000	2025-02-12 00:00:00	13	0.00	0.14	9	3	IMP-cfcbae23	\N	Efectivo	0	0
2824	43	1	8.000000	2.000000	2025-02-12 00:00:00	13	0.00	0.23	7	4	IMP-8eaab584	\N	Efectivo	0	0
2825	42	1	44.950000	10.000000	2025-02-12 00:00:00	13	0.05	1.17	9	8	IMP-6c941b66	\N	Efectivo	0	0
2826	41	1	5.000000	2.000000	2025-02-12 00:00:00	13	0.00	0.09	6	4	IMP-5abbd891	\N	Efectivo	0	0
2827	42	1	45.000000	10.000000	2025-02-13 00:00:00	13	0.00	1.35	5	6	IMP-f0683591	\N	Efectivo	0	0
2828	42	1	44.900000	10.000000	2025-02-13 00:00:00	13	0.10	1.71	8	4	IMP-772db4c8	\N	Efectivo	0	0
2829	43	1	8.000000	2.000000	2025-02-13 00:00:00	13	0.00	0.13	4	4	IMP-e4908f73	\N	Efectivo	0	0
2830	43	1	7.950000	2.000000	2025-02-13 00:00:00	13	0.05	0.22	8	3	IMP-fb3d98d1	\N	Efectivo	0	0
2831	45	1	24.950000	10.000000	2025-02-13 00:00:00	13	0.05	3.35	5	4	IMP-a7c441c1	\N	Efectivo	0	0
2832	45	1	25.000000	10.000000	2025-02-15 00:00:00	13	0.00	1.39	7	6	IMP-a83caf87	\N	Efectivo	0	0
2833	43	1	8.000000	2.000000	2025-02-16 00:00:00	13	0.00	0.39	9	6	IMP-293cb35c	\N	Efectivo	0	0
2834	45	1	24.950000	10.000000	2025-02-17 00:00:00	13	0.05	1.29	8	6	IMP-8f06cea2	\N	Efectivo	0	0
2835	43	1	7.900000	2.000000	2025-02-18 00:00:00	13	0.10	0.11	6	6	IMP-5b29baaf	\N	Efectivo	0	0
2836	46	1	11.950000	7.000000	2025-02-21 00:00:00	13	0.05	0.41	6	6	IMP-e17006ff	\N	Efectivo	0	0
2837	46	1	12.000000	7.000000	2025-02-21 00:00:00	13	0.00	0.28	5	3	IMP-a3c9321a	\N	Efectivo	0	0
2838	42	1	45.000000	10.000000	2025-02-21 00:00:00	13	0.00	0.66	5	7	IMP-ab4b4cd2	Envío prioritario	Efectivo	0	0
2839	43	1	8.000000	2.000000	2025-02-21 00:00:00	13	0.00	0.38	8	4	IMP-0533683b	Regalo para cliente	Efectivo	0	0
2840	46	1	11.950000	7.000000	2025-02-21 00:00:00	13	0.05	0.98	6	3	IMP-cd8c91e7	Envío prioritario	Efectivo	0	0
2841	44	1	39.950000	15.000000	2025-02-22 00:00:00	13	0.05	1.13	9	6	IMP-c12fa63c	\N	Efectivo	0	0
2842	43	1	8.000000	2.000000	2025-02-22 00:00:00	13	0.00	0.16	7	7	IMP-f5eccfc7	\N	Efectivo	0	0
2843	45	1	25.000000	10.000000	2025-02-22 00:00:00	13	0.00	2.89	6	7	IMP-d980eeae	Envío prioritario	Efectivo	0	0
2844	45	1	25.000000	10.000000	2025-02-22 00:00:00	13	0.00	2.71	5	4	IMP-706df56c	\N	Efectivo	0	0
2845	41	1	5.000000	2.000000	2025-02-24 00:00:00	13	0.00	0.09	6	5	IMP-839728ae	\N	Efectivo	0	0
2846	41	2	10.000000	4.000000	2025-02-24 00:00:00	13	0.00	0.38	6	3	IMP-cc4edd75	\N	Efectivo	0	0
2847	44	1	39.950000	15.000000	2025-02-25 00:00:00	13	0.05	1.85	7	7	IMP-3803e1d4	\N	Efectivo	0	0
2848	43	1	7.950000	2.000000	2025-02-25 00:00:00	13	0.05	0.32	4	6	IMP-dae42bc3	\N	Efectivo	0	0
2849	42	1	45.000000	10.000000	2025-02-25 00:00:00	13	0.00	1.49	5	8	IMP-74b6db4a	\N	Efectivo	0	0
2850	44	1	40.000000	15.000000	2025-02-26 00:00:00	13	0.00	1.67	4	8	IMP-24edabbf	\N	Efectivo	0	0
2851	45	1	25.000000	10.000000	2025-02-26 00:00:00	13	0.00	2.96	6	6	IMP-52432977	Envío prioritario	Efectivo	0	0
2852	44	1	40.000000	15.000000	2025-02-26 00:00:00	13	0.00	1.89	6	8	IMP-6a5a23b0	Regalo para cliente	Efectivo	0	0
2853	42	1	45.000000	10.000000	2025-02-27 00:00:00	13	0.00	2.07	7	8	IMP-23914131	\N	Efectivo	0	0
2854	45	1	25.000000	10.000000	2025-03-01 00:00:00	13	0.00	3.05	6	5	IMP-3b249893	Envío prioritario	Efectivo	0	0
2855	41	1	5.000000	2.000000	2025-03-01 00:00:00	13	0.00	0.19	5	6	IMP-ea7ce952	\N	Efectivo	0	0
2856	43	1	8.000000	2.000000	2025-03-01 00:00:00	13	0.00	0.09	6	7	IMP-e8557c37	\N	Efectivo	0	0
2857	43	1	8.000000	2.000000	2025-03-01 00:00:00	13	0.00	0.18	4	5	IMP-30373ae6	\N	Efectivo	0	0
2858	45	1	24.950000	10.000000	2025-03-02 00:00:00	13	0.05	2.41	8	5	IMP-735f9016	\N	Efectivo	0	0
2859	42	1	45.000000	10.000000	2025-03-02 00:00:00	13	0.00	1.04	8	8	IMP-fb9ac35d	\N	Efectivo	0	0
2860	45	1	25.000000	10.000000	2025-03-02 00:00:00	13	0.00	2.19	9	7	IMP-5af57a87	\N	Efectivo	0	0
2861	46	2	24.000000	14.000000	2025-03-03 00:00:00	13	0.00	1.38	9	4	IMP-8fe66496	\N	Efectivo	0	0
2862	44	2	80.000000	30.000000	2025-03-04 00:00:00	13	0.00	4.38	8	8	IMP-8b3c896c	Regalo para cliente	Efectivo	0	0
2863	46	1	11.900000	7.000000	2025-03-05 00:00:00	13	0.10	1.05	4	8	IMP-547b0903	\N	Efectivo	0	0
2864	46	1	12.000000	7.000000	2025-03-06 00:00:00	13	0.00	0.88	4	3	IMP-d1ad70ed	Regalo para cliente	Efectivo	0	0
2865	44	1	39.900000	15.000000	2025-03-07 00:00:00	13	0.10	1.73	7	4	IMP-52bd65ea	\N	Efectivo	0	0
2866	43	1	8.000000	2.000000	2025-03-07 00:00:00	13	0.00	0.38	6	6	IMP-6259e898	\N	Efectivo	0	0
2867	42	1	45.000000	10.000000	2025-03-07 00:00:00	13	0.00	0.87	7	5	IMP-f4e5daac	\N	Efectivo	0	0
2868	45	3	75.000000	30.000000	2025-03-08 00:00:00	13	0.00	8.02	8	7	IMP-9b81763d	Envío prioritario	Efectivo	0	0
2869	46	2	24.000000	14.000000	2025-03-08 00:00:00	13	0.00	1.99	7	4	IMP-fae4c936	\N	Efectivo	0	0
2870	43	1	8.000000	2.000000	2025-03-08 00:00:00	13	0.00	0.13	8	6	IMP-cb57796c	Envío prioritario	Efectivo	0	0
2871	44	1	40.000000	15.000000	2025-03-09 00:00:00	13	0.00	1.81	9	3	IMP-c51baae2	\N	Efectivo	0	0
2872	46	1	12.000000	7.000000	2025-03-09 00:00:00	13	0.00	0.92	6	7	IMP-9c483490	\N	Efectivo	0	0
2873	44	1	40.000000	15.000000	2025-03-10 00:00:00	13	0.00	1.38	6	6	IMP-b37bddff	\N	Efectivo	0	0
2874	43	1	8.000000	2.000000	2025-03-11 00:00:00	13	0.00	0.29	9	4	IMP-2eed583b	\N	Efectivo	0	0
2875	44	1	40.000000	15.000000	2025-03-12 00:00:00	13	0.00	1.91	9	4	IMP-feb90f67	\N	Efectivo	0	0
2876	41	1	5.000000	2.000000	2025-03-12 00:00:00	13	0.00	0.09	5	5	IMP-a13ae7a7	\N	Efectivo	0	0
2877	43	1	8.000000	2.000000	2025-03-13 00:00:00	13	0.00	0.22	9	5	IMP-36196b95	Envío prioritario	Efectivo	0	0
2878	44	2	79.950000	30.000000	2025-03-14 00:00:00	13	0.05	4.15	6	8	IMP-ed8b4c37	\N	Efectivo	0	0
2879	41	1	5.000000	2.000000	2025-03-14 00:00:00	13	0.00	0.11	6	3	IMP-368d97c6	\N	Efectivo	0	0
2880	41	1	5.000000	2.000000	2025-03-15 00:00:00	13	0.00	0.19	4	4	IMP-6a8d065b	Envío prioritario	Efectivo	0	0
2881	41	1	5.000000	2.000000	2025-03-15 00:00:00	13	0.00	0.13	6	4	IMP-e8fbf6fe	\N	Efectivo	0	0
2882	46	1	12.000000	7.000000	2025-03-15 00:00:00	13	0.00	0.48	4	6	IMP-47ce4362	Regalo para cliente	Efectivo	0	0
2883	46	1	12.000000	7.000000	2025-03-15 00:00:00	13	0.00	1.07	8	5	IMP-095b70f0	Regalo para cliente	Efectivo	0	0
2884	45	1	24.950000	10.000000	2025-03-16 00:00:00	13	0.05	3.38	7	3	IMP-9b85f9e3	\N	Efectivo	0	0
2885	41	2	10.000000	4.000000	2025-03-16 00:00:00	13	0.00	0.39	7	8	IMP-d426d813	Regalo para cliente	Efectivo	0	0
2886	43	1	7.900000	2.000000	2025-03-16 00:00:00	13	0.10	0.38	7	5	IMP-e96d8cce	\N	Efectivo	0	0
2887	45	1	25.000000	10.000000	2025-03-17 00:00:00	13	0.00	2.67	4	6	IMP-a04e070c	\N	Efectivo	0	0
2888	46	1	12.000000	7.000000	2025-03-17 00:00:00	13	0.00	0.99	9	3	IMP-a0d03491	\N	Efectivo	0	0
2889	45	1	25.000000	10.000000	2025-03-17 00:00:00	13	0.00	1.85	9	7	IMP-6ef573d0	\N	Efectivo	0	0
2890	44	1	39.950000	15.000000	2025-03-18 00:00:00	13	0.05	1.23	8	3	IMP-75752217	\N	Efectivo	0	0
2891	41	1	5.000000	2.000000	2025-03-20 00:00:00	13	0.00	0.13	7	6	IMP-e23bbce3	\N	Efectivo	0	0
2892	43	1	8.000000	2.000000	2025-03-21 00:00:00	13	0.00	0.39	5	6	IMP-e3e813b7	\N	Efectivo	0	0
2893	46	1	11.950000	7.000000	2025-03-22 00:00:00	13	0.05	0.28	7	6	IMP-4043052f	Envío prioritario	Efectivo	0	0
2894	42	1	45.000000	10.000000	2025-03-22 00:00:00	13	0.00	1.31	8	7	IMP-6d545c63	Envío prioritario	Efectivo	0	0
2895	45	1	25.000000	10.000000	2025-03-23 00:00:00	13	0.00	3.47	8	7	IMP-d821952e	\N	Efectivo	0	0
2896	44	1	40.000000	15.000000	2025-03-23 00:00:00	13	0.00	1.13	9	4	IMP-4f804fad	Envío prioritario	Efectivo	0	0
2897	44	1	39.950000	15.000000	2025-03-24 00:00:00	13	0.05	0.99	5	8	IMP-b273d7ec	\N	Efectivo	0	0
2898	41	1	5.000000	2.000000	2025-03-24 00:00:00	13	0.00	0.22	9	8	IMP-502d4c82	\N	Efectivo	0	0
2899	46	1	12.000000	7.000000	2025-03-25 00:00:00	13	0.00	0.88	4	4	IMP-da74bbe9	\N	Efectivo	0	0
2900	41	1	5.000000	2.000000	2025-03-25 00:00:00	13	0.00	0.07	9	4	IMP-7a72cf3c	\N	Efectivo	0	0
2901	43	1	7.950000	2.000000	2025-03-25 00:00:00	13	0.05	0.33	9	7	IMP-92079dd1	\N	Efectivo	0	0
2902	44	2	80.000000	30.000000	2025-03-26 00:00:00	13	0.00	4.11	5	3	IMP-1041a398	\N	Efectivo	0	0
2903	46	1	12.000000	7.000000	2025-03-27 00:00:00	13	0.00	0.94	5	5	IMP-adc58abc	\N	Efectivo	0	0
2904	41	1	5.000000	2.000000	2025-03-27 00:00:00	13	0.00	0.12	5	6	IMP-edc3ae24	\N	Efectivo	0	0
2905	41	3	15.000000	6.000000	2025-03-28 00:00:00	13	0.00	0.14	8	7	IMP-5c206b44	\N	Efectivo	0	0
2906	41	1	4.900000	2.000000	2025-03-29 00:00:00	13	0.10	0.21	5	8	IMP-dcb727bf	Envío prioritario	Efectivo	0	0
2907	43	1	7.950000	2.000000	2025-03-29 00:00:00	13	0.05	0.22	5	3	IMP-6efd76cf	\N	Efectivo	0	0
2908	42	1	45.000000	10.000000	2025-03-29 00:00:00	13	0.00	0.85	9	5	IMP-bb960f0c	\N	Efectivo	0	0
2909	45	1	24.950000	10.000000	2025-03-30 00:00:00	13	0.05	2.08	6	6	IMP-95ceb2f4	\N	Efectivo	0	0
2910	41	1	4.950000	2.000000	2025-03-31 00:00:00	13	0.05	0.10	9	4	IMP-9934a590	\N	Efectivo	0	0
2911	45	1	24.900000	10.000000	2025-03-31 00:00:00	13	0.10	3.34	8	4	IMP-ddd5371c	\N	Efectivo	0	0
2912	43	1	8.000000	2.000000	2025-03-31 00:00:00	13	0.00	0.09	7	4	IMP-d62f7da5	\N	Efectivo	0	0
2913	41	3	15.000000	6.000000	2025-04-01 00:00:00	13	0.00	0.37	4	7	IMP-aac846b1	\N	Efectivo	0	0
2914	42	1	45.000000	10.000000	2025-04-01 00:00:00	13	0.00	1.93	5	8	IMP-3f586ddb	\N	Efectivo	0	0
2915	45	1	25.000000	10.000000	2025-04-01 00:00:00	13	0.00	1.17	7	3	IMP-e7f52584	\N	Efectivo	0	0
2916	46	1	11.900000	7.000000	2025-04-02 00:00:00	13	0.10	1.10	5	8	IMP-4f090678	\N	Efectivo	0	0
2917	45	1	24.950000	10.000000	2025-04-02 00:00:00	13	0.05	2.23	4	5	IMP-2b54e417	Envío prioritario	Efectivo	0	0
2918	41	1	5.000000	2.000000	2025-04-03 00:00:00	13	0.00	0.17	6	8	IMP-30b0612a	\N	Efectivo	0	0
2919	41	1	5.000000	2.000000	2025-04-03 00:00:00	13	0.00	0.12	5	4	IMP-2f14ae5c	\N	Efectivo	0	0
2920	46	1	11.900000	7.000000	2025-04-03 00:00:00	13	0.10	0.72	4	3	IMP-6f9d82d8	\N	Efectivo	0	0
2921	44	1	40.000000	15.000000	2025-04-03 00:00:00	13	0.00	1.31	9	8	IMP-57af8634	\N	Efectivo	0	0
2922	45	1	24.950000	10.000000	2025-04-04 00:00:00	13	0.05	3.75	7	6	IMP-359fd18c	\N	Efectivo	0	0
2923	42	1	45.000000	10.000000	2025-04-04 00:00:00	13	0.00	1.20	9	7	IMP-68789555	\N	Efectivo	0	0
2924	44	3	120.000000	45.000000	2025-04-05 00:00:00	13	0.00	6.81	7	8	IMP-76884751	\N	Efectivo	0	0
2925	46	1	12.000000	7.000000	2025-04-05 00:00:00	13	0.00	0.56	6	4	IMP-2dd170eb	\N	Efectivo	0	0
2926	45	1	25.000000	10.000000	2025-04-05 00:00:00	13	0.00	0.96	7	3	IMP-ed7e1acf	\N	Efectivo	0	0
2927	46	1	12.000000	7.000000	2025-04-05 00:00:00	13	0.00	1.11	5	7	IMP-8c3635c3	\N	Efectivo	0	0
2928	42	1	44.900000	10.000000	2025-04-05 00:00:00	13	0.10	2.11	7	3	IMP-d376c046	\N	Efectivo	0	0
2929	44	1	39.950000	15.000000	2025-04-06 00:00:00	13	0.05	1.47	6	4	IMP-24279593	\N	Efectivo	0	0
2930	43	1	8.000000	2.000000	2025-04-07 00:00:00	13	0.00	0.16	9	8	IMP-4cb16517	\N	Efectivo	0	0
2931	43	2	15.950000	4.000000	2025-04-07 00:00:00	13	0.05	0.65	8	3	IMP-c28e5d6b	Envío prioritario	Efectivo	0	0
2932	46	2	24.000000	14.000000	2025-04-07 00:00:00	13	0.00	2.21	6	7	IMP-0165f5ae	\N	Efectivo	0	0
2933	44	1	39.900000	15.000000	2025-04-07 00:00:00	13	0.10	2.20	7	4	IMP-3f3cc03f	\N	Efectivo	0	0
2934	45	1	24.900000	10.000000	2025-04-07 00:00:00	13	0.10	3.50	8	7	IMP-e69f9500	Regalo para cliente	Efectivo	0	0
2935	46	1	12.000000	7.000000	2025-04-08 00:00:00	13	0.00	0.34	7	5	IMP-16f1a236	\N	Efectivo	0	0
2936	42	1	45.000000	10.000000	2025-04-08 00:00:00	13	0.00	1.96	8	6	IMP-1254f536	\N	Efectivo	0	0
2937	44	1	40.000000	15.000000	2025-04-08 00:00:00	13	0.00	2.74	6	3	IMP-000677a0	\N	Efectivo	0	0
2938	44	1	40.000000	15.000000	2025-04-09 00:00:00	13	0.00	2.63	5	5	IMP-4171e077	\N	Efectivo	0	0
2939	44	1	40.000000	15.000000	2025-04-09 00:00:00	13	0.00	1.35	9	5	IMP-873dc014	\N	Efectivo	0	0
2940	43	1	8.000000	2.000000	2025-04-10 00:00:00	13	0.00	0.12	4	7	IMP-ba1c8c2b	Envío prioritario	Efectivo	0	0
2941	41	1	5.000000	2.000000	2025-04-10 00:00:00	13	0.00	0.08	4	7	IMP-48d18f7e	\N	Efectivo	0	0
2942	43	1	8.000000	2.000000	2025-04-11 00:00:00	13	0.00	0.17	6	8	IMP-a1998d8e	\N	Efectivo	0	0
2943	42	1	45.000000	10.000000	2025-04-12 00:00:00	13	0.00	1.44	9	7	IMP-087d58b4	\N	Efectivo	0	0
2944	41	1	5.000000	2.000000	2025-04-12 00:00:00	13	0.00	0.12	8	5	IMP-670eae8e	\N	Efectivo	0	0
2945	43	1	8.000000	2.000000	2025-04-13 00:00:00	13	0.00	0.10	7	4	IMP-47b2cbec	\N	Efectivo	0	0
2946	46	1	12.000000	7.000000	2025-04-14 00:00:00	13	0.00	0.80	8	3	IMP-7c64e9b0	\N	Efectivo	0	0
2947	41	1	5.000000	2.000000	2025-04-14 00:00:00	13	0.00	0.16	6	6	IMP-e85b7407	\N	Efectivo	0	0
2948	42	1	45.000000	10.000000	2025-04-14 00:00:00	13	0.00	2.03	5	8	IMP-e6d53728	Envío prioritario	Efectivo	0	0
2949	44	1	40.000000	15.000000	2025-04-15 00:00:00	13	0.00	1.36	6	3	IMP-23d44f3c	\N	Efectivo	0	0
2950	41	2	10.000000	4.000000	2025-04-15 00:00:00	13	0.00	0.40	4	7	IMP-13f2dfc3	\N	Efectivo	0	0
2951	41	1	5.000000	2.000000	2025-04-15 00:00:00	13	0.00	0.18	7	7	IMP-e7d892f1	\N	Efectivo	0	0
2952	41	1	5.000000	2.000000	2025-04-16 00:00:00	13	0.00	0.12	5	7	IMP-d448568c	\N	Efectivo	0	0
2953	42	1	44.950000	10.000000	2025-04-17 00:00:00	13	0.05	2.11	9	4	IMP-d9a9f855	\N	Efectivo	0	0
2954	46	1	12.000000	7.000000	2025-04-17 00:00:00	13	0.00	0.89	7	7	IMP-3242e757	\N	Efectivo	0	0
2955	46	1	12.000000	7.000000	2025-04-17 00:00:00	13	0.00	0.32	5	8	IMP-a7ef27fb	\N	Efectivo	0	0
2956	46	1	12.000000	7.000000	2025-04-17 00:00:00	13	0.00	0.34	6	3	IMP-917f927f	Envío prioritario	Efectivo	0	0
2957	43	1	8.000000	2.000000	2025-04-18 00:00:00	13	0.00	0.20	7	8	IMP-cf9ed40c	\N	Efectivo	0	0
2958	46	1	11.950000	7.000000	2025-04-19 00:00:00	13	0.05	0.42	9	3	IMP-2fce3d8d	\N	Efectivo	0	0
2959	43	1	8.000000	2.000000	2025-04-20 00:00:00	13	0.00	0.15	5	6	IMP-e0cb6e25	\N	Efectivo	0	0
2960	46	1	12.000000	7.000000	2025-04-21 00:00:00	13	0.00	0.68	5	8	IMP-458ad619	Regalo para cliente	Efectivo	0	0
2961	43	1	8.000000	2.000000	2025-04-22 00:00:00	13	0.00	0.11	6	7	IMP-c8f8f9de	\N	Efectivo	0	0
2962	42	1	45.000000	10.000000	2025-04-23 00:00:00	13	0.00	0.89	6	3	IMP-645d76a9	\N	Efectivo	0	0
2963	42	1	45.000000	10.000000	2025-04-25 00:00:00	13	0.00	0.60	9	6	IMP-cce14b4f	\N	Efectivo	0	0
2964	43	1	7.950000	2.000000	2025-04-25 00:00:00	13	0.05	0.38	9	7	IMP-72088969	\N	Efectivo	0	0
2965	41	1	4.950000	2.000000	2025-04-25 00:00:00	13	0.05	0.17	7	4	IMP-b133ebed	\N	Efectivo	0	0
2966	43	1	7.950000	2.000000	2025-04-25 00:00:00	13	0.05	0.15	9	7	IMP-283c3a1e	\N	Efectivo	0	0
2967	44	1	39.900000	15.000000	2025-04-26 00:00:00	13	0.10	1.77	7	3	IMP-a3b8fa07	\N	Efectivo	0	0
2968	46	3	36.000000	21.000000	2025-04-26 00:00:00	13	0.00	1.52	6	6	IMP-0f43a4df	\N	Efectivo	0	0
2969	43	1	8.000000	2.000000	2025-04-26 00:00:00	13	0.00	0.28	6	5	IMP-64242517	\N	Efectivo	0	0
2970	45	1	25.000000	10.000000	2025-04-27 00:00:00	13	0.00	1.93	4	7	IMP-0e6748d0	\N	Efectivo	0	0
2971	43	1	8.000000	2.000000	2025-04-28 00:00:00	13	0.00	0.11	8	3	IMP-9a1cf774	\N	Efectivo	0	0
2972	43	1	8.000000	2.000000	2025-04-28 00:00:00	13	0.00	0.21	4	8	IMP-afab94e6	\N	Efectivo	0	0
2973	45	1	25.000000	10.000000	2025-04-29 00:00:00	13	0.00	3.63	9	7	IMP-d2b0dffb	\N	Efectivo	0	0
2974	44	1	40.000000	15.000000	2025-04-29 00:00:00	13	0.00	0.97	8	6	IMP-8073d473	Envío prioritario	Efectivo	0	0
2975	42	1	45.000000	10.000000	2025-04-30 00:00:00	13	0.00	0.73	6	5	IMP-6d329c5d	\N	Efectivo	0	0
2976	46	1	11.950000	7.000000	2025-04-30 00:00:00	13	0.05	0.52	8	6	IMP-9824a18c	Regalo para cliente	Efectivo	0	0
2977	44	1	40.000000	15.000000	2025-05-01 00:00:00	13	0.00	2.39	8	4	IMP-bf1775e0	\N	Efectivo	0	0
2978	41	1	5.000000	2.000000	2025-05-01 00:00:00	13	0.00	0.20	4	3	IMP-4b68c377	\N	Efectivo	0	0
2979	46	1	12.000000	7.000000	2025-05-03 00:00:00	13	0.00	0.26	4	3	IMP-9e0fda1e	\N	Efectivo	0	0
2980	42	1	44.950000	10.000000	2025-05-03 00:00:00	13	0.05	0.72	9	5	IMP-3680dd4a	\N	Efectivo	0	0
2981	43	1	8.000000	2.000000	2025-05-03 00:00:00	13	0.00	0.21	4	5	IMP-fc3f1f32	\N	Efectivo	0	0
2982	45	1	24.950000	10.000000	2025-05-04 00:00:00	13	0.05	1.43	6	6	IMP-280b818b	\N	Efectivo	0	0
2983	43	1	8.000000	2.000000	2025-05-04 00:00:00	13	0.00	0.23	8	6	IMP-29e5cac3	\N	Efectivo	0	0
2984	42	1	45.000000	10.000000	2025-05-04 00:00:00	13	0.00	1.85	6	6	IMP-2fc2ff7d	\N	Efectivo	0	0
2985	46	1	12.000000	7.000000	2025-05-05 00:00:00	13	0.00	0.35	5	4	IMP-dadb3e09	Envío prioritario	Efectivo	0	0
2986	43	1	8.000000	2.000000	2025-05-06 00:00:00	13	0.00	0.36	9	3	IMP-1f0395ae	\N	Efectivo	0	0
2987	43	1	8.000000	2.000000	2025-05-06 00:00:00	13	0.00	0.19	4	3	IMP-f155dbf4	Envío prioritario	Efectivo	0	0
2988	41	3	15.000000	6.000000	2025-05-06 00:00:00	13	0.00	0.43	7	8	IMP-4fa8afe3	\N	Efectivo	0	0
2989	46	1	12.000000	7.000000	2025-05-07 00:00:00	13	0.00	1.06	4	5	IMP-7294c62d	Envío prioritario	Efectivo	0	0
2990	44	1	40.000000	15.000000	2025-05-07 00:00:00	13	0.00	1.73	6	7	IMP-a4515798	\N	Efectivo	0	0
2991	43	3	23.950000	6.000000	2025-05-08 00:00:00	13	0.05	0.74	6	4	IMP-2a8ea15b	\N	Efectivo	0	0
2992	42	2	90.000000	20.000000	2025-05-08 00:00:00	13	0.00	4.34	7	6	IMP-48304cfc	\N	Efectivo	0	0
2993	43	1	8.000000	2.000000	2025-05-11 00:00:00	13	0.00	0.27	6	7	IMP-148ce318	\N	Efectivo	0	0
2994	44	1	40.000000	15.000000	2025-05-11 00:00:00	13	0.00	1.02	8	5	IMP-26828501	\N	Efectivo	0	0
2995	46	1	12.000000	7.000000	2025-05-11 00:00:00	13	0.00	0.68	9	7	IMP-2e81650c	Envío prioritario	Efectivo	0	0
2996	46	2	24.000000	14.000000	2025-05-11 00:00:00	13	0.00	1.55	7	4	IMP-e2b06cc7	\N	Efectivo	0	0
2997	44	1	40.000000	15.000000	2025-05-12 00:00:00	13	0.00	1.21	7	5	IMP-ae55fad7	\N	Efectivo	0	0
2998	41	1	4.950000	2.000000	2025-05-12 00:00:00	13	0.05	0.08	4	8	IMP-5a51611b	\N	Efectivo	0	0
2999	46	2	24.000000	14.000000	2025-05-12 00:00:00	13	0.00	2.39	7	7	IMP-8cf7a5a0	Envío prioritario	Efectivo	0	0
3000	42	1	45.000000	10.000000	2025-05-13 00:00:00	13	0.00	0.58	8	6	IMP-9ed13520	\N	Efectivo	0	0
3001	41	1	5.000000	2.000000	2025-05-13 00:00:00	13	0.00	0.13	9	7	IMP-f7b5c4a3	\N	Efectivo	0	0
3002	44	1	39.950000	15.000000	2025-05-14 00:00:00	13	0.05	2.55	6	6	IMP-6d1f4333	\N	Efectivo	0	0
3003	44	3	120.000000	45.000000	2025-05-14 00:00:00	13	0.00	3.39	9	8	IMP-203f58ee	\N	Efectivo	0	0
3004	43	1	8.000000	2.000000	2025-05-15 00:00:00	13	0.00	0.09	6	8	IMP-a91635b7	Envío prioritario	Efectivo	0	0
3005	44	1	39.950000	15.000000	2025-05-15 00:00:00	13	0.05	1.66	7	7	IMP-f2adbd77	\N	Efectivo	0	0
3006	41	1	5.000000	2.000000	2025-05-15 00:00:00	13	0.00	0.22	4	7	IMP-d706b0b2	\N	Efectivo	0	0
3007	45	1	25.000000	10.000000	2025-05-16 00:00:00	13	0.00	2.78	4	3	IMP-81d19947	\N	Efectivo	0	0
3008	43	1	7.900000	2.000000	2025-05-16 00:00:00	13	0.10	0.15	9	7	IMP-28e3bc59	\N	Efectivo	0	0
3009	45	1	24.950000	10.000000	2025-05-17 00:00:00	13	0.05	3.38	9	3	IMP-ed7bd0f2	\N	Efectivo	0	0
3010	44	1	39.900000	15.000000	2025-05-17 00:00:00	13	0.10	2.26	4	8	IMP-49d4272e	\N	Efectivo	0	0
3011	43	1	8.000000	2.000000	2025-05-19 00:00:00	13	0.00	0.18	5	4	IMP-7f06070f	\N	Efectivo	0	0
3012	41	1	5.000000	2.000000	2025-05-19 00:00:00	13	0.00	0.11	7	7	IMP-53177899	\N	Efectivo	0	0
3013	41	1	5.000000	2.000000	2025-05-19 00:00:00	13	0.00	0.06	6	5	IMP-97c02ba2	\N	Efectivo	0	0
3014	42	1	44.950000	10.000000	2025-05-19 00:00:00	13	0.05	0.85	8	8	IMP-0aa9fd0b	\N	Efectivo	0	0
3015	44	1	40.000000	15.000000	2025-05-19 00:00:00	13	0.00	2.48	9	6	IMP-49abb872	\N	Efectivo	0	0
3016	46	1	12.000000	7.000000	2025-05-20 00:00:00	13	0.00	0.88	7	8	IMP-b1c7bed4	\N	Efectivo	0	0
3017	43	1	7.950000	2.000000	2025-05-21 00:00:00	13	0.05	0.16	9	5	IMP-8be1060d	\N	Efectivo	0	0
3018	41	1	4.950000	2.000000	2025-05-22 00:00:00	13	0.05	0.08	5	8	IMP-211b314e	\N	Efectivo	0	0
3019	42	1	45.000000	10.000000	2025-05-22 00:00:00	13	0.00	1.45	8	5	IMP-c7d59eae	\N	Efectivo	0	0
3020	46	1	11.950000	7.000000	2025-05-23 00:00:00	13	0.05	0.99	8	4	IMP-50849787	\N	Efectivo	0	0
3021	46	1	11.900000	7.000000	2025-05-24 00:00:00	13	0.10	0.86	4	4	IMP-239499cd	\N	Efectivo	0	0
3022	44	1	40.000000	15.000000	2025-05-24 00:00:00	13	0.00	2.47	7	4	IMP-71fbc03d	\N	Efectivo	0	0
3023	43	1	8.000000	2.000000	2025-05-24 00:00:00	13	0.00	0.14	8	5	IMP-e0e833cb	Envío prioritario	Efectivo	0	0
3024	46	1	11.900000	7.000000	2025-05-25 00:00:00	13	0.10	0.88	9	8	IMP-6065f890	\N	Efectivo	0	0
3025	43	1	8.000000	2.000000	2025-05-25 00:00:00	13	0.00	0.36	9	8	IMP-91920fa6	\N	Efectivo	0	0
3026	44	1	40.000000	15.000000	2025-05-26 00:00:00	13	0.00	1.79	5	5	IMP-5ff924d2	Regalo para cliente	Efectivo	0	0
3027	42	1	45.000000	10.000000	2025-05-27 00:00:00	13	0.00	1.32	6	7	IMP-84f9d7af	Regalo para cliente	Efectivo	0	0
3028	44	1	39.950000	15.000000	2025-05-27 00:00:00	13	0.05	2.73	9	4	IMP-f0156fca	\N	Efectivo	0	0
3029	45	2	50.000000	20.000000	2025-05-28 00:00:00	13	0.00	1.81	8	6	IMP-9277cac3	\N	Efectivo	0	0
3030	46	1	12.000000	7.000000	2025-05-29 00:00:00	13	0.00	0.52	7	5	IMP-1f56a134	\N	Efectivo	0	0
3031	45	1	25.000000	10.000000	2025-05-29 00:00:00	13	0.00	1.73	8	5	IMP-bcda39b7	\N	Efectivo	0	0
3032	46	1	12.000000	7.000000	2025-05-30 00:00:00	13	0.00	0.52	8	4	IMP-075a5159	\N	Efectivo	0	0
3033	41	1	4.950000	2.000000	2025-05-31 00:00:00	13	0.05	0.21	5	8	IMP-ce5a2dce	\N	Efectivo	0	0
3034	45	2	50.000000	20.000000	2025-05-31 00:00:00	13	0.00	4.06	7	6	IMP-6c7024cc	\N	Efectivo	0	0
3035	41	1	5.000000	2.000000	2025-06-01 00:00:00	13	0.00	0.19	8	3	IMP-fa466b74	\N	Efectivo	0	0
3036	46	1	12.000000	7.000000	2025-06-02 00:00:00	13	0.00	0.86	6	6	IMP-2e71f4e1	\N	Efectivo	0	0
3037	46	1	12.000000	7.000000	2025-06-02 00:00:00	13	0.00	0.64	6	8	IMP-713850fb	\N	Efectivo	0	0
3038	41	1	5.000000	2.000000	2025-06-03 00:00:00	13	0.00	0.14	5	5	IMP-3494f908	\N	Efectivo	0	0
3039	43	1	8.000000	2.000000	2025-06-03 00:00:00	13	0.00	0.13	5	8	IMP-131e22fe	\N	Efectivo	0	0
3040	45	1	25.000000	10.000000	2025-06-04 00:00:00	13	0.00	1.09	4	6	IMP-5ce0f89c	\N	Efectivo	0	0
3041	42	1	45.000000	10.000000	2025-06-05 00:00:00	13	0.00	1.31	9	8	IMP-31cfb40d	Regalo para cliente	Efectivo	0	0
3042	46	1	12.000000	7.000000	2025-06-05 00:00:00	13	0.00	0.76	6	6	IMP-78df05c2	\N	Efectivo	0	0
3043	41	2	9.950000	4.000000	2025-06-06 00:00:00	13	0.05	0.10	4	6	IMP-850de1f9	Envío prioritario	Efectivo	0	0
3044	42	1	44.950000	10.000000	2025-06-06 00:00:00	13	0.05	1.38	8	8	IMP-6ce0963b	\N	Efectivo	0	0
3045	42	1	45.000000	10.000000	2025-06-07 00:00:00	13	0.00	1.13	5	4	IMP-1baa1f3e	\N	Efectivo	0	0
3046	42	2	90.000000	20.000000	2025-06-07 00:00:00	13	0.00	1.08	7	7	IMP-e22bf798	\N	Efectivo	0	0
3047	41	1	5.000000	2.000000	2025-06-07 00:00:00	13	0.00	0.06	5	5	IMP-1730f072	Regalo para cliente	Efectivo	0	0
3048	43	1	7.900000	2.000000	2025-06-08 00:00:00	13	0.10	0.19	4	8	IMP-115a16d1	\N	Efectivo	0	0
3049	43	1	8.000000	2.000000	2025-06-08 00:00:00	13	0.00	0.32	7	8	IMP-f9accdd9	\N	Efectivo	0	0
3050	45	1	25.000000	10.000000	2025-06-08 00:00:00	13	0.00	2.94	9	3	IMP-f3f76472	\N	Efectivo	0	0
3051	43	1	7.900000	2.000000	2025-06-08 00:00:00	13	0.10	0.37	6	8	IMP-92df9f10	\N	Efectivo	0	0
3052	42	1	45.000000	10.000000	2025-06-08 00:00:00	13	0.00	0.46	5	7	IMP-5c7edb8f	\N	Efectivo	0	0
3053	44	1	40.000000	15.000000	2025-06-09 00:00:00	13	0.00	2.42	4	4	IMP-eee5579c	\N	Efectivo	0	0
3054	46	1	12.000000	7.000000	2025-06-09 00:00:00	13	0.00	0.36	6	8	IMP-106727c2	\N	Efectivo	0	0
3055	46	1	12.000000	7.000000	2025-06-10 00:00:00	13	0.00	0.60	7	7	IMP-e5bf54f5	\N	Efectivo	0	0
3056	41	1	4.950000	2.000000	2025-06-10 00:00:00	13	0.05	0.14	8	4	IMP-752b6e89	\N	Efectivo	0	0
3057	46	1	12.000000	7.000000	2025-06-10 00:00:00	13	0.00	1.22	5	5	IMP-1a8ec0ca	\N	Efectivo	0	0
3058	43	1	7.950000	2.000000	2025-06-10 00:00:00	13	0.05	0.32	9	4	IMP-c63263fc	Envío prioritario	Efectivo	0	0
3059	44	1	40.000000	15.000000	2025-06-10 00:00:00	13	0.00	0.80	4	4	IMP-eda4cd4b	\N	Efectivo	0	0
3060	46	1	12.000000	7.000000	2025-06-11 00:00:00	13	0.00	0.87	4	8	IMP-3b2df2bc	Regalo para cliente	Efectivo	0	0
3061	44	1	40.000000	15.000000	2025-06-11 00:00:00	13	0.00	1.54	9	5	IMP-a39f60da	Regalo para cliente	Efectivo	0	0
3062	45	1	25.000000	10.000000	2025-06-12 00:00:00	13	0.00	0.88	9	8	IMP-1667926d	\N	Efectivo	0	0
3063	44	1	40.000000	15.000000	2025-06-12 00:00:00	13	0.00	1.31	9	7	IMP-4bec24d8	\N	Efectivo	0	0
3064	45	1	25.000000	10.000000	2025-06-13 00:00:00	13	0.00	1.60	6	3	IMP-8278226a	\N	Efectivo	0	0
3065	46	1	11.900000	7.000000	2025-06-13 00:00:00	13	0.10	0.90	4	7	IMP-75628679	Envío prioritario	Efectivo	0	0
3066	42	1	45.000000	10.000000	2025-06-14 00:00:00	13	0.00	1.75	8	7	IMP-9d9aa1b1	\N	Efectivo	0	0
3067	45	1	25.000000	10.000000	2025-06-14 00:00:00	13	0.00	3.28	9	4	IMP-eac98354	Envío prioritario	Efectivo	0	0
3068	45	1	24.950000	10.000000	2025-06-14 00:00:00	13	0.05	1.66	7	6	IMP-d8f59533	\N	Efectivo	0	0
3069	43	1	7.900000	2.000000	2025-06-14 00:00:00	13	0.10	0.33	8	4	IMP-2d77676f	\N	Efectivo	0	0
3070	44	1	39.950000	15.000000	2025-06-15 00:00:00	13	0.05	2.04	9	3	IMP-f952efd0	\N	Efectivo	0	0
3071	43	1	8.000000	2.000000	2025-06-16 00:00:00	13	0.00	0.19	8	7	IMP-37c94407	Envío prioritario	Efectivo	0	0
3072	44	1	40.000000	15.000000	2025-06-16 00:00:00	13	0.00	1.37	8	3	IMP-91cfcbff	\N	Efectivo	0	0
3073	41	1	5.000000	2.000000	2025-06-16 00:00:00	13	0.00	0.09	9	8	IMP-b925e923	\N	Efectivo	0	0
3074	44	1	40.000000	15.000000	2025-06-19 00:00:00	13	0.00	1.51	9	4	IMP-fcedf3f3	\N	Efectivo	0	0
3075	44	3	120.000000	45.000000	2025-06-19 00:00:00	13	0.00	3.71	4	5	IMP-d1c912c4	\N	Efectivo	0	0
3076	41	1	5.000000	2.000000	2025-06-19 00:00:00	13	0.00	0.13	9	7	IMP-5d9e99d4	\N	Efectivo	0	0
3077	46	1	12.000000	7.000000	2025-06-19 00:00:00	13	0.00	0.52	6	8	IMP-c2d8932b	\N	Efectivo	0	0
3078	42	1	45.000000	10.000000	2025-06-20 00:00:00	13	0.00	1.77	4	4	IMP-e774c998	Regalo para cliente	Efectivo	0	0
3079	44	1	40.000000	15.000000	2025-06-20 00:00:00	13	0.00	2.35	9	5	IMP-11559c7f	\N	Efectivo	0	0
3080	42	1	45.000000	10.000000	2025-06-22 00:00:00	13	0.00	0.96	9	8	IMP-ce79b42f	\N	Efectivo	0	0
3081	41	2	10.000000	4.000000	2025-06-22 00:00:00	13	0.00	0.26	9	7	IMP-00709e54	\N	Efectivo	0	0
3082	45	1	25.000000	10.000000	2025-06-22 00:00:00	13	0.00	1.88	6	5	IMP-9383fa86	\N	Efectivo	0	0
3083	41	1	4.950000	2.000000	2025-06-23 00:00:00	13	0.05	0.17	9	8	IMP-4d32757e	Envío prioritario	Efectivo	0	0
3084	44	1	40.000000	15.000000	2025-06-26 00:00:00	13	0.00	2.28	8	6	IMP-26acc424	\N	Efectivo	0	0
3085	43	1	7.950000	2.000000	2025-06-26 00:00:00	13	0.05	0.20	5	6	IMP-cd6c47a0	\N	Efectivo	0	0
3086	41	1	5.000000	2.000000	2025-06-28 00:00:00	13	0.00	0.06	8	7	IMP-e72cd2d5	\N	Efectivo	0	0
3087	46	1	11.900000	7.000000	2025-06-28 00:00:00	13	0.10	0.80	7	6	IMP-30e96131	\N	Efectivo	0	0
3088	44	1	39.950000	15.000000	2025-06-28 00:00:00	13	0.05	1.17	8	5	IMP-7a40a18d	\N	Efectivo	0	0
3089	45	2	49.950000	20.000000	2025-06-29 00:00:00	13	0.05	1.57	7	7	IMP-f0a3eda9	\N	Efectivo	0	0
3090	41	1	4.900000	2.000000	2025-06-29 00:00:00	13	0.10	0.14	8	4	IMP-03f38eb1	\N	Efectivo	0	0
3091	41	1	5.000000	2.000000	2025-06-29 00:00:00	13	0.00	0.15	4	5	IMP-1d26dfda	\N	Efectivo	0	0
3092	42	1	45.000000	10.000000	2025-06-30 00:00:00	13	0.00	2.25	6	7	IMP-c11299cb	\N	Efectivo	0	0
3093	42	1	44.950000	10.000000	2025-07-01 00:00:00	13	0.05	1.53	6	4	IMP-0fa79c70	\N	Efectivo	0	0
3094	42	1	45.000000	10.000000	2025-07-01 00:00:00	13	0.00	1.91	4	6	IMP-cb25b62c	\N	Efectivo	0	0
3095	41	1	4.950000	2.000000	2025-07-01 00:00:00	13	0.05	0.07	8	6	IMP-5af23fcc	\N	Efectivo	0	0
3096	45	1	25.000000	10.000000	2025-07-04 00:00:00	13	0.00	3.56	4	6	IMP-92dedb10	Envío prioritario	Efectivo	0	0
3097	41	1	5.000000	2.000000	2025-07-05 00:00:00	13	0.00	0.15	8	3	IMP-48b821cc	\N	Efectivo	0	0
3098	46	1	12.000000	7.000000	2025-07-05 00:00:00	13	0.00	0.81	7	7	IMP-8ba0eb9e	\N	Efectivo	0	0
3099	41	1	5.000000	2.000000	2025-07-05 00:00:00	13	0.00	0.17	6	7	IMP-a2d68a94	\N	Efectivo	0	0
3100	44	1	40.000000	15.000000	2025-07-07 00:00:00	13	0.00	0.67	4	4	IMP-555c0053	\N	Efectivo	0	0
3101	46	1	11.950000	7.000000	2025-07-08 00:00:00	13	0.05	1.22	8	3	IMP-420dff87	Envío prioritario	Efectivo	0	0
3102	41	3	15.000000	6.000000	2025-07-09 00:00:00	13	0.00	0.31	7	7	IMP-8fdbb14a	\N	Efectivo	0	0
3103	41	1	5.000000	2.000000	2025-07-10 00:00:00	13	0.00	0.17	4	4	IMP-8b136fc9	\N	Efectivo	0	0
3104	42	1	44.900000	10.000000	2025-07-10 00:00:00	13	0.10	2.07	9	8	IMP-85807025	\N	Efectivo	0	0
3105	44	1	40.000000	15.000000	2025-07-10 00:00:00	13	0.00	0.91	8	3	IMP-bbd50e41	\N	Efectivo	0	0
3106	42	1	45.000000	10.000000	2025-07-12 00:00:00	13	0.00	1.97	5	7	IMP-3ab0c180	\N	Efectivo	0	0
3107	42	1	45.000000	10.000000	2025-07-12 00:00:00	13	0.00	0.90	5	6	IMP-77da3bd4	\N	Efectivo	0	0
3108	46	2	24.000000	14.000000	2025-07-13 00:00:00	13	0.00	0.98	9	6	IMP-2a31a6b8	\N	Efectivo	0	0
3109	44	1	40.000000	15.000000	2025-07-13 00:00:00	13	0.00	2.62	4	6	IMP-8308b9c1	\N	Efectivo	0	0
3110	42	1	45.000000	10.000000	2025-07-13 00:00:00	13	0.00	2.13	6	7	IMP-f2013626	\N	Efectivo	0	0
3111	41	1	5.000000	2.000000	2025-07-13 00:00:00	13	0.00	0.11	4	4	IMP-f6d514a6	\N	Efectivo	0	0
3112	45	1	24.900000	10.000000	2025-07-14 00:00:00	13	0.10	2.82	6	7	IMP-a82c61dd	\N	Efectivo	0	0
3113	42	1	44.900000	10.000000	2025-07-14 00:00:00	13	0.10	1.65	8	3	IMP-2f0f9cd1	\N	Efectivo	0	0
3114	41	1	5.000000	2.000000	2025-07-15 00:00:00	13	0.00	0.22	7	7	IMP-71f6a65d	\N	Efectivo	0	0
3115	42	1	44.950000	10.000000	2025-07-15 00:00:00	13	0.05	1.08	9	5	IMP-e9160ed7	\N	Efectivo	0	0
3116	43	1	8.000000	2.000000	2025-07-16 00:00:00	13	0.00	0.15	7	3	IMP-eff98d65	\N	Efectivo	0	0
3117	41	1	5.000000	2.000000	2025-07-17 00:00:00	13	0.00	0.14	8	6	IMP-d11265b8	\N	Efectivo	0	0
3118	46	1	12.000000	7.000000	2025-07-17 00:00:00	13	0.00	0.78	6	4	IMP-0fac7c59	\N	Efectivo	0	0
3119	44	1	39.900000	15.000000	2025-07-17 00:00:00	13	0.10	1.90	5	6	IMP-ffe8ce97	\N	Efectivo	0	0
3120	44	1	39.950000	15.000000	2025-07-17 00:00:00	13	0.05	0.94	6	7	IMP-8b350bd8	Envío prioritario	Efectivo	0	0
3121	44	2	79.900000	30.000000	2025-07-17 00:00:00	13	0.10	1.89	6	6	IMP-ce0ce01d	\N	Efectivo	0	0
3122	43	1	8.000000	2.000000	2025-07-17 00:00:00	13	0.00	0.36	9	4	IMP-da675eb7	Envío prioritario	Efectivo	0	0
3123	44	1	40.000000	15.000000	2025-07-18 00:00:00	13	0.00	1.49	6	4	IMP-6bb34349	\N	Efectivo	0	0
3124	42	3	135.000000	30.000000	2025-07-19 00:00:00	13	0.00	3.13	8	7	IMP-29213c83	Regalo para cliente	Efectivo	0	0
3125	46	1	11.900000	7.000000	2025-07-21 00:00:00	13	0.10	0.49	4	5	IMP-8d70e3dd	\N	Efectivo	0	0
3126	46	1	11.950000	7.000000	2025-07-22 00:00:00	13	0.05	1.20	6	7	IMP-c5b348f8	\N	Efectivo	0	0
3127	46	1	11.950000	7.000000	2025-07-23 00:00:00	13	0.05	0.75	4	8	IMP-369fc04d	\N	Efectivo	0	0
3128	45	1	25.000000	10.000000	2025-07-23 00:00:00	13	0.00	3.10	7	4	IMP-9572bf70	\N	Efectivo	0	0
3129	44	1	40.000000	15.000000	2025-07-23 00:00:00	13	0.00	0.65	9	5	IMP-9028d171	Envío prioritario	Efectivo	0	0
3130	41	3	14.950000	6.000000	2025-07-23 00:00:00	13	0.05	0.53	5	7	IMP-2b7abe66	\N	Efectivo	0	0
3131	41	1	5.000000	2.000000	2025-07-23 00:00:00	13	0.00	0.14	6	3	IMP-c95bcfb7	Envío prioritario	Efectivo	0	0
3132	46	1	12.000000	7.000000	2025-07-24 00:00:00	13	0.00	0.43	5	4	IMP-534748a9	\N	Efectivo	0	0
3133	46	1	12.000000	7.000000	2025-07-24 00:00:00	13	0.00	0.79	9	8	IMP-8c2af8bf	\N	Efectivo	0	0
3134	44	1	39.950000	15.000000	2025-07-24 00:00:00	13	0.05	1.09	5	8	IMP-aaf3ea28	\N	Efectivo	0	0
3135	41	1	5.000000	2.000000	2025-07-25 00:00:00	13	0.00	0.07	9	3	IMP-86fc3286	\N	Efectivo	0	0
3136	42	1	44.950000	10.000000	2025-07-25 00:00:00	13	0.05	1.32	4	4	IMP-874c61a3	\N	Efectivo	0	0
3137	45	3	74.950000	30.000000	2025-07-26 00:00:00	13	0.05	2.45	8	4	IMP-3de53155	\N	Efectivo	0	0
3138	42	1	44.950000	10.000000	2025-07-26 00:00:00	13	0.05	2.15	8	4	IMP-d4f64bac	\N	Efectivo	0	0
3139	41	1	5.000000	2.000000	2025-07-26 00:00:00	13	0.00	0.22	6	7	IMP-99e255e8	\N	Efectivo	0	0
3140	42	1	45.000000	10.000000	2025-07-26 00:00:00	13	0.00	1.96	4	6	IMP-df40b386	\N	Efectivo	0	0
3141	46	1	11.900000	7.000000	2025-07-26 00:00:00	13	0.10	0.80	8	3	IMP-7713edef	Envío prioritario	Efectivo	0	0
3142	43	1	7.950000	2.000000	2025-07-26 00:00:00	13	0.05	0.14	9	8	IMP-31d7fb77	Regalo para cliente	Efectivo	0	0
3143	43	1	8.000000	2.000000	2025-07-27 00:00:00	13	0.00	0.17	9	3	IMP-f025faf6	\N	Efectivo	0	0
3144	45	1	24.950000	10.000000	2025-07-27 00:00:00	13	0.05	2.58	9	5	IMP-21afda09	Regalo para cliente	Efectivo	0	0
3145	46	1	12.000000	7.000000	2025-07-27 00:00:00	13	0.00	0.47	8	5	IMP-823fe7cc	\N	Efectivo	0	0
3146	41	1	5.000000	2.000000	2025-07-27 00:00:00	13	0.00	0.20	4	5	IMP-0d67871f	\N	Efectivo	0	0
3147	41	1	5.000000	2.000000	2025-07-28 00:00:00	13	0.00	0.05	5	8	IMP-8d3b70e4	\N	Efectivo	0	0
3148	42	1	44.950000	10.000000	2025-07-28 00:00:00	13	0.05	1.00	7	4	IMP-c12780e1	\N	Efectivo	0	0
3149	44	3	120.000000	45.000000	2025-07-28 00:00:00	13	0.00	4.72	4	7	IMP-dd33a00e	\N	Efectivo	0	0
3150	43	1	7.950000	2.000000	2025-07-28 00:00:00	13	0.05	0.21	7	5	IMP-6ec7e1b6	\N	Efectivo	0	0
3151	45	1	25.000000	10.000000	2025-07-29 00:00:00	13	0.00	1.99	6	8	IMP-f6ca4c74	\N	Efectivo	0	0
3152	42	1	44.950000	10.000000	2025-07-29 00:00:00	13	0.05	2.03	9	3	IMP-dae68e1c	Envío prioritario	Efectivo	0	0
3153	43	1	8.000000	2.000000	2025-07-29 00:00:00	13	0.00	0.12	9	5	IMP-0c25b857	\N	Efectivo	0	0
3154	41	1	5.000000	2.000000	2025-07-29 00:00:00	13	0.00	0.08	8	8	IMP-d2a926b9	\N	Efectivo	0	0
3155	42	1	45.000000	10.000000	2025-07-29 00:00:00	13	0.00	1.65	9	5	IMP-1a13cd94	\N	Efectivo	0	0
3156	42	1	45.000000	10.000000	2025-07-30 00:00:00	13	0.00	1.46	5	7	IMP-c8910652	Regalo para cliente	Efectivo	0	0
3157	44	1	40.000000	15.000000	2025-08-01 00:00:00	13	0.00	0.92	6	7	IMP-632945c3	\N	Efectivo	0	0
3158	42	1	45.000000	10.000000	2025-08-01 00:00:00	13	0.00	0.62	9	7	IMP-856d425f	\N	Efectivo	0	0
3159	43	1	8.000000	2.000000	2025-08-01 00:00:00	13	0.00	0.11	4	6	IMP-6adfd1ff	\N	Efectivo	0	0
3160	42	2	90.000000	20.000000	2025-08-01 00:00:00	13	0.00	1.21	8	7	IMP-3b3e64d6	\N	Efectivo	0	0
3161	43	1	7.950000	2.000000	2025-08-02 00:00:00	13	0.05	0.33	4	5	IMP-ce533f73	\N	Efectivo	0	0
3162	44	1	39.900000	15.000000	2025-08-03 00:00:00	13	0.10	1.53	7	3	IMP-4f4f8fbf	\N	Efectivo	0	0
3163	45	1	25.000000	10.000000	2025-08-03 00:00:00	13	0.00	3.48	7	3	IMP-2fcd2412	\N	Efectivo	0	0
3164	42	1	44.900000	10.000000	2025-08-04 00:00:00	13	0.10	1.20	4	3	IMP-62bb9f0f	\N	Efectivo	0	0
3165	41	1	5.000000	2.000000	2025-08-04 00:00:00	13	0.00	0.16	6	6	IMP-8cebfbd6	\N	Efectivo	0	0
3166	44	1	40.000000	15.000000	2025-08-04 00:00:00	13	0.00	0.71	4	6	IMP-3bfe46d8	Envío prioritario	Efectivo	0	0
3167	45	1	25.000000	10.000000	2025-08-05 00:00:00	13	0.00	1.28	7	4	IMP-03626cb7	\N	Efectivo	0	0
3168	42	1	44.950000	10.000000	2025-08-05 00:00:00	13	0.05	1.96	8	4	IMP-f0bf7aaa	\N	Efectivo	0	0
3169	41	1	4.950000	2.000000	2025-08-05 00:00:00	13	0.05	0.10	9	8	IMP-6c21ec4c	\N	Efectivo	0	0
3170	45	1	25.000000	10.000000	2025-08-05 00:00:00	13	0.00	2.08	8	6	IMP-7a06f882	\N	Efectivo	0	0
3171	41	1	4.900000	2.000000	2025-08-06 00:00:00	13	0.10	0.06	6	8	IMP-50091d82	\N	Efectivo	0	0
3172	45	1	25.000000	10.000000	2025-08-06 00:00:00	13	0.00	2.77	5	6	IMP-d2d532bd	\N	Efectivo	0	0
3173	44	1	39.950000	15.000000	2025-08-06 00:00:00	13	0.05	2.45	8	3	IMP-6341f87f	\N	Efectivo	0	0
3174	45	1	25.000000	10.000000	2025-08-06 00:00:00	13	0.00	3.40	7	7	IMP-86a68f6c	\N	Efectivo	0	0
3175	42	1	45.000000	10.000000	2025-08-07 00:00:00	13	0.00	1.96	8	6	IMP-5509417d	\N	Efectivo	0	0
3176	44	1	40.000000	15.000000	2025-08-07 00:00:00	13	0.00	2.47	7	6	IMP-edaf3579	\N	Efectivo	0	0
3177	42	1	45.000000	10.000000	2025-08-08 00:00:00	13	0.00	1.15	4	3	IMP-0d06385c	\N	Efectivo	0	0
3178	42	1	44.950000	10.000000	2025-08-09 00:00:00	13	0.05	1.41	8	7	IMP-c9d2c9ac	\N	Efectivo	0	0
3179	43	1	7.950000	2.000000	2025-08-09 00:00:00	13	0.05	0.17	5	7	IMP-af1b546a	Envío prioritario	Efectivo	0	0
3180	43	1	8.000000	2.000000	2025-08-09 00:00:00	13	0.00	0.09	8	4	IMP-c6d78092	\N	Efectivo	0	0
3181	42	1	45.000000	10.000000	2025-08-10 00:00:00	13	0.00	1.84	8	3	IMP-c178f7fa	Regalo para cliente	Efectivo	0	0
3182	41	1	5.000000	2.000000	2025-08-10 00:00:00	13	0.00	0.11	8	6	IMP-07cbc436	\N	Efectivo	0	0
3183	45	1	25.000000	10.000000	2025-08-10 00:00:00	13	0.00	3.18	4	6	IMP-7f725f98	\N	Efectivo	0	0
3184	45	1	24.950000	10.000000	2025-08-11 00:00:00	13	0.05	1.48	8	5	IMP-fa9b9bbd	\N	Efectivo	0	0
3185	45	1	24.950000	10.000000	2025-08-12 00:00:00	13	0.05	3.39	5	7	IMP-57742e5f	\N	Efectivo	0	0
3186	43	1	8.000000	2.000000	2025-08-12 00:00:00	13	0.00	0.12	9	8	IMP-75d55645	\N	Efectivo	0	0
3187	42	1	45.000000	10.000000	2025-08-12 00:00:00	13	0.00	0.79	7	3	IMP-1493a30c	\N	Efectivo	0	0
3188	43	1	7.950000	2.000000	2025-08-13 00:00:00	13	0.05	0.18	4	4	IMP-65b6f85c	\N	Efectivo	0	0
3189	46	1	12.000000	7.000000	2025-08-13 00:00:00	13	0.00	1.09	9	8	IMP-2d389d2b	\N	Efectivo	0	0
3190	43	1	8.000000	2.000000	2025-08-14 00:00:00	13	0.00	0.31	9	3	IMP-20bc3f4d	\N	Efectivo	0	0
3191	45	1	24.950000	10.000000	2025-08-14 00:00:00	13	0.05	2.27	9	4	IMP-3218b3d0	\N	Efectivo	0	0
3192	44	1	40.000000	15.000000	2025-08-15 00:00:00	13	0.00	0.61	4	5	IMP-227bac90	\N	Efectivo	0	0
3193	43	1	8.000000	2.000000	2025-08-15 00:00:00	13	0.00	0.20	8	3	IMP-527b3cd8	\N	Efectivo	0	0
3194	42	1	44.950000	10.000000	2025-08-15 00:00:00	13	0.05	1.07	4	6	IMP-d7ecc66f	\N	Efectivo	0	0
3195	41	1	5.000000	2.000000	2025-08-16 00:00:00	13	0.00	0.07	7	3	IMP-894698b8	\N	Efectivo	0	0
3196	41	1	4.900000	2.000000	2025-08-17 00:00:00	13	0.10	0.12	6	6	IMP-32a217ce	\N	Efectivo	0	0
3197	43	1	8.000000	2.000000	2025-08-17 00:00:00	13	0.00	0.32	9	7	IMP-65dc15f3	Envío prioritario	Efectivo	0	0
3198	44	2	79.950000	30.000000	2025-08-18 00:00:00	13	0.05	2.82	6	7	IMP-0ce56a1d	\N	Efectivo	0	0
3199	45	1	24.950000	10.000000	2025-08-19 00:00:00	13	0.05	1.26	5	8	IMP-5a3f83c9	\N	Efectivo	0	0
3200	41	1	5.000000	2.000000	2025-08-19 00:00:00	13	0.00	0.18	7	7	IMP-81e1b6f4	\N	Efectivo	0	0
3201	43	1	8.000000	2.000000	2025-08-20 00:00:00	13	0.00	0.36	5	3	IMP-7c428c7f	\N	Efectivo	0	0
3202	44	1	40.000000	15.000000	2025-08-20 00:00:00	13	0.00	1.57	8	7	IMP-4466e109	\N	Efectivo	0	0
3203	43	1	7.900000	2.000000	2025-08-21 00:00:00	13	0.10	0.08	5	4	IMP-262ddccf	\N	Efectivo	0	0
3204	42	1	44.900000	10.000000	2025-08-21 00:00:00	13	0.10	1.34	4	7	IMP-795cdf03	\N	Efectivo	0	0
3205	46	2	24.000000	14.000000	2025-08-21 00:00:00	13	0.00	0.57	9	5	IMP-6882690e	\N	Efectivo	0	0
3206	46	1	12.000000	7.000000	2025-08-21 00:00:00	13	0.00	0.78	9	7	IMP-ad8e5134	Envío prioritario	Efectivo	0	0
3207	43	1	7.900000	2.000000	2025-08-22 00:00:00	13	0.10	0.15	5	6	IMP-60da8caf	\N	Efectivo	0	0
3208	41	1	5.000000	2.000000	2025-08-22 00:00:00	13	0.00	0.12	6	8	IMP-5575d5ac	Regalo para cliente	Efectivo	0	0
3209	44	1	40.000000	15.000000	2025-08-22 00:00:00	13	0.00	0.88	9	6	IMP-bd21d73b	\N	Efectivo	0	0
3210	42	2	90.000000	20.000000	2025-08-23 00:00:00	13	0.00	2.00	6	6	IMP-92c848a1	\N	Efectivo	0	0
3211	41	1	4.950000	2.000000	2025-08-23 00:00:00	13	0.05	0.16	6	8	IMP-adcc8242	\N	Efectivo	0	0
3212	45	1	24.950000	10.000000	2025-08-24 00:00:00	13	0.05	3.16	9	6	IMP-2b157068	\N	Efectivo	0	0
3213	46	1	12.000000	7.000000	2025-08-24 00:00:00	13	0.00	0.30	4	4	IMP-06fdc1cd	\N	Efectivo	0	0
3214	45	1	25.000000	10.000000	2025-08-24 00:00:00	13	0.00	2.24	6	4	IMP-3e44cbad	\N	Efectivo	0	0
3215	45	2	50.000000	20.000000	2025-08-25 00:00:00	13	0.00	6.21	5	5	IMP-321d8fce	\N	Efectivo	0	0
3216	44	1	40.000000	15.000000	2025-08-25 00:00:00	13	0.00	0.70	4	5	IMP-214bcab4	\N	Efectivo	0	0
3217	45	3	75.000000	30.000000	2025-08-26 00:00:00	13	0.00	4.25	9	6	IMP-95105841	\N	Efectivo	0	0
3218	42	1	44.900000	10.000000	2025-08-26 00:00:00	13	0.10	1.13	9	6	IMP-82083872	\N	Efectivo	0	0
3219	44	1	39.950000	15.000000	2025-08-27 00:00:00	13	0.05	2.67	4	6	IMP-3acd8eaf	\N	Efectivo	0	0
3220	46	1	12.000000	7.000000	2025-08-28 00:00:00	13	0.00	1.22	8	4	IMP-a5e8981d	\N	Efectivo	0	0
3221	42	1	44.950000	10.000000	2025-08-30 00:00:00	13	0.05	0.54	4	7	IMP-46fb1495	\N	Efectivo	0	0
3222	46	1	12.000000	7.000000	2025-08-31 00:00:00	13	0.00	0.31	5	6	IMP-496e9e7c	\N	Efectivo	0	0
3223	42	1	45.000000	10.000000	2025-09-01 00:00:00	13	0.00	1.00	8	5	IMP-bd545184	Envío prioritario	Efectivo	0	0
3224	43	1	7.950000	2.000000	2025-09-01 00:00:00	13	0.05	0.31	9	3	IMP-bc2abf2e	Envío prioritario	Efectivo	0	0
3225	46	1	11.950000	7.000000	2025-09-02 00:00:00	13	0.05	0.31	8	4	IMP-caa42f7a	Regalo para cliente	Efectivo	0	0
3226	44	1	39.900000	15.000000	2025-09-03 00:00:00	13	0.10	1.82	4	3	IMP-549966e4	\N	Efectivo	0	0
3227	46	1	12.000000	7.000000	2025-09-03 00:00:00	13	0.00	0.83	5	6	IMP-2a04e6a8	Regalo para cliente	Efectivo	0	0
3228	41	1	5.000000	2.000000	2025-09-03 00:00:00	13	0.00	0.20	5	3	IMP-ea9ada60	\N	Efectivo	0	0
3229	41	1	4.950000	2.000000	2025-09-03 00:00:00	13	0.05	0.11	7	6	IMP-a1ceedb0	\N	Efectivo	0	0
3230	43	1	8.000000	2.000000	2025-09-03 00:00:00	13	0.00	0.28	5	3	IMP-16df15ca	\N	Efectivo	0	0
3231	46	1	12.000000	7.000000	2025-09-03 00:00:00	13	0.00	0.57	6	5	IMP-9a321bad	\N	Efectivo	0	0
3232	44	1	40.000000	15.000000	2025-09-04 00:00:00	13	0.00	2.10	5	8	IMP-6bda440b	\N	Efectivo	0	0
3233	41	1	5.000000	2.000000	2025-09-05 00:00:00	13	0.00	0.17	4	6	IMP-17b163c1	Regalo para cliente	Efectivo	0	0
3234	45	1	25.000000	10.000000	2025-09-05 00:00:00	13	0.00	0.76	4	7	IMP-b8a0f0d3	\N	Efectivo	0	0
3235	46	1	11.900000	7.000000	2025-09-06 00:00:00	13	0.10	0.49	7	8	IMP-d540dab4	\N	Efectivo	0	0
3236	42	1	45.000000	10.000000	2025-09-08 00:00:00	13	0.00	0.71	9	4	IMP-c8c4b054	\N	Efectivo	0	0
3237	46	2	23.950000	14.000000	2025-09-09 00:00:00	13	0.05	0.74	8	6	IMP-5dd0d79d	\N	Efectivo	0	0
3238	44	1	40.000000	15.000000	2025-09-10 00:00:00	13	0.00	1.75	8	3	IMP-a5b2f9bd	\N	Efectivo	0	0
3239	44	1	40.000000	15.000000	2025-09-10 00:00:00	13	0.00	0.85	9	8	IMP-d7af2e8a	\N	Efectivo	0	0
3240	41	1	4.950000	2.000000	2025-09-10 00:00:00	13	0.05	0.10	6	3	IMP-04318822	\N	Efectivo	0	0
3241	45	1	25.000000	10.000000	2025-09-11 00:00:00	13	0.00	1.92	9	3	IMP-977ed03d	\N	Efectivo	0	0
3242	45	1	25.000000	10.000000	2025-09-11 00:00:00	13	0.00	0.79	7	4	IMP-094fbc55	\N	Efectivo	0	0
3243	41	1	4.950000	2.000000	2025-09-11 00:00:00	13	0.05	0.21	4	8	IMP-0b34c522	Regalo para cliente	Efectivo	0	0
3244	42	1	45.000000	10.000000	2025-09-13 00:00:00	13	0.00	2.05	7	7	IMP-7d91be34	\N	Efectivo	0	0
3245	43	2	16.000000	4.000000	2025-09-15 00:00:00	13	0.00	0.44	8	6	IMP-c7fe4cd0	Envío prioritario	Efectivo	0	0
3246	41	1	5.000000	2.000000	2025-09-15 00:00:00	13	0.00	0.14	9	4	IMP-d929ee41	\N	Efectivo	0	0
3247	43	1	7.950000	2.000000	2025-09-17 00:00:00	13	0.05	0.09	4	5	IMP-722b6084	\N	Efectivo	0	0
3248	43	1	8.000000	2.000000	2025-09-18 00:00:00	13	0.00	0.10	9	7	IMP-7da1d473	\N	Efectivo	0	0
3249	43	1	8.000000	2.000000	2025-09-18 00:00:00	13	0.00	0.10	6	6	IMP-90b8738a	\N	Efectivo	0	0
3250	44	1	39.950000	15.000000	2025-09-18 00:00:00	13	0.05	1.04	6	4	IMP-6cbbe125	\N	Efectivo	0	0
3251	42	1	44.900000	10.000000	2025-09-18 00:00:00	13	0.10	1.70	8	5	IMP-59efa183	\N	Efectivo	0	0
3252	41	1	4.950000	2.000000	2025-09-18 00:00:00	13	0.05	0.20	5	5	IMP-813312c2	\N	Efectivo	0	0
3253	43	1	7.950000	2.000000	2025-09-19 00:00:00	13	0.05	0.14	6	6	IMP-1e46ace2	\N	Efectivo	0	0
3254	44	1	39.900000	15.000000	2025-09-19 00:00:00	13	0.10	1.43	8	7	IMP-203a5348	\N	Efectivo	0	0
3255	41	1	5.000000	2.000000	2025-09-19 00:00:00	13	0.00	0.15	7	4	IMP-b17dc219	\N	Efectivo	0	0
3256	42	1	45.000000	10.000000	2025-09-20 00:00:00	13	0.00	1.37	7	5	IMP-5946284c	\N	Efectivo	0	0
3257	45	1	25.000000	10.000000	2025-09-20 00:00:00	13	0.00	1.35	7	8	IMP-36131c82	\N	Efectivo	0	0
3258	41	1	5.000000	2.000000	2025-09-20 00:00:00	13	0.00	0.12	5	5	IMP-d3d773ae	\N	Efectivo	0	0
3259	43	1	7.950000	2.000000	2025-09-21 00:00:00	13	0.05	0.39	8	7	IMP-44e7ae53	\N	Efectivo	0	0
3260	43	1	8.000000	2.000000	2025-09-22 00:00:00	13	0.00	0.28	4	5	IMP-549f1a69	\N	Efectivo	0	0
3261	43	1	7.950000	2.000000	2025-09-22 00:00:00	13	0.05	0.19	6	6	IMP-77b1b54e	\N	Efectivo	0	0
3262	43	1	8.000000	2.000000	2025-09-23 00:00:00	13	0.00	0.26	6	6	IMP-24ca7f47	\N	Efectivo	0	0
3263	46	3	35.950000	21.000000	2025-09-23 00:00:00	13	0.05	3.63	7	3	IMP-9adada10	\N	Efectivo	0	0
3264	43	1	8.000000	2.000000	2025-09-23 00:00:00	13	0.00	0.25	4	5	IMP-2cf39400	\N	Efectivo	0	0
3265	41	1	5.000000	2.000000	2025-09-23 00:00:00	13	0.00	0.12	4	8	IMP-80c79456	\N	Efectivo	0	0
3266	45	1	25.000000	10.000000	2025-09-23 00:00:00	13	0.00	0.85	8	3	IMP-beb8f7f5	\N	Efectivo	0	0
3267	43	1	8.000000	2.000000	2025-09-23 00:00:00	13	0.00	0.19	9	8	IMP-9993be07	\N	Efectivo	0	0
3268	41	1	5.000000	2.000000	2025-09-24 00:00:00	13	0.00	0.05	4	8	IMP-dc6ed3cd	\N	Efectivo	0	0
3269	46	1	12.000000	7.000000	2025-09-25 00:00:00	13	0.00	0.92	5	4	IMP-440bd2f2	Envío prioritario	Efectivo	0	0
3270	43	1	7.900000	2.000000	2025-09-25 00:00:00	13	0.10	0.21	5	7	IMP-03bcede1	\N	Efectivo	0	0
3271	44	1	40.000000	15.000000	2025-09-25 00:00:00	13	0.00	1.45	8	6	IMP-f0ba290c	Envío prioritario	Efectivo	0	0
3272	46	1	11.950000	7.000000	2025-09-26 00:00:00	13	0.05	0.76	8	5	IMP-f72506ca	\N	Efectivo	0	0
3273	44	1	40.000000	15.000000	2025-09-27 00:00:00	13	0.00	1.94	4	6	IMP-2b5f8721	\N	Efectivo	0	0
3274	43	1	7.950000	2.000000	2025-09-27 00:00:00	13	0.05	0.10	7	5	IMP-bc4c1418	\N	Efectivo	0	0
3275	44	1	39.950000	15.000000	2025-09-29 00:00:00	13	0.05	1.11	9	3	IMP-b5cf5ee0	\N	Efectivo	0	0
3276	44	1	40.000000	15.000000	2025-09-29 00:00:00	13	0.00	2.61	7	7	IMP-9b3acb79	\N	Efectivo	0	0
3277	41	2	9.950000	4.000000	2025-09-29 00:00:00	13	0.05	0.29	6	5	IMP-36056afa	\N	Efectivo	0	0
3278	44	1	39.950000	15.000000	2025-09-30 00:00:00	13	0.05	1.94	8	3	IMP-8a5e339f	\N	Efectivo	0	0
3279	43	1	8.000000	2.000000	2025-10-02 00:00:00	13	0.00	0.36	9	3	IMP-a917b072	\N	Efectivo	0	0
3280	41	1	4.950000	2.000000	2025-10-02 00:00:00	13	0.05	0.12	6	7	IMP-d98883e8	\N	Efectivo	0	0
3281	41	1	5.000000	2.000000	2025-10-03 00:00:00	13	0.00	0.20	7	4	IMP-2bd6ecc8	\N	Efectivo	0	0
3282	46	1	12.000000	7.000000	2025-10-03 00:00:00	13	0.00	1.13	8	3	IMP-567ae5f9	Envío prioritario	Efectivo	0	0
3283	43	2	15.950000	4.000000	2025-10-04 00:00:00	13	0.05	0.21	8	3	IMP-c930c382	\N	Efectivo	0	0
3284	46	3	36.000000	21.000000	2025-10-04 00:00:00	13	0.00	1.38	7	4	IMP-8c69c0b1	\N	Efectivo	0	0
3285	44	1	39.950000	15.000000	2025-10-05 00:00:00	13	0.05	1.32	8	4	IMP-a48f1235	\N	Efectivo	0	0
3286	42	1	44.900000	10.000000	2025-10-05 00:00:00	13	0.10	1.58	8	8	IMP-7cffe247	\N	Efectivo	0	0
3287	45	1	25.000000	10.000000	2025-10-07 00:00:00	13	0.00	1.88	6	4	IMP-95a929aa	\N	Efectivo	0	0
3288	42	2	90.000000	20.000000	2025-10-08 00:00:00	13	0.00	4.01	5	7	IMP-651f679b	\N	Efectivo	0	0
3289	46	1	12.000000	7.000000	2025-10-08 00:00:00	13	0.00	1.20	6	8	IMP-bfc28414	\N	Efectivo	0	0
3290	46	1	11.950000	7.000000	2025-10-09 00:00:00	13	0.05	0.50	9	3	IMP-9593730b	\N	Efectivo	0	0
3291	43	1	8.000000	2.000000	2025-10-10 00:00:00	13	0.00	0.38	8	6	IMP-196ea6fb	\N	Efectivo	0	0
3292	43	1	8.000000	2.000000	2025-10-11 00:00:00	13	0.00	0.25	6	7	IMP-1cf25c34	\N	Efectivo	0	0
3293	46	1	12.000000	7.000000	2025-10-11 00:00:00	13	0.00	0.29	9	7	IMP-942d8535	\N	Efectivo	0	0
3294	42	1	45.000000	10.000000	2025-10-11 00:00:00	13	0.00	0.75	9	7	IMP-ae0e96c4	\N	Efectivo	0	0
3295	42	1	44.950000	10.000000	2025-10-12 00:00:00	13	0.05	1.22	4	5	IMP-aa58abcc	\N	Efectivo	0	0
3296	46	1	12.000000	7.000000	2025-10-12 00:00:00	13	0.00	0.64	9	5	IMP-d7a2e65f	\N	Efectivo	0	0
3297	41	1	5.000000	2.000000	2025-10-13 00:00:00	13	0.00	0.13	5	6	IMP-9cf255be	\N	Efectivo	0	0
3298	41	1	5.000000	2.000000	2025-10-13 00:00:00	13	0.00	0.10	6	5	IMP-972fa6b0	\N	Efectivo	0	0
3299	44	1	39.900000	15.000000	2025-10-13 00:00:00	13	0.10	1.69	5	4	IMP-575a11db	\N	Efectivo	0	0
3300	46	1	12.000000	7.000000	2025-10-13 00:00:00	13	0.00	1.07	7	5	IMP-d1cff46f	\N	Efectivo	0	0
3301	41	1	4.950000	2.000000	2025-10-13 00:00:00	13	0.05	0.15	6	8	IMP-7a8da153	\N	Efectivo	0	0
3302	46	1	12.000000	7.000000	2025-10-14 00:00:00	13	0.00	0.29	6	8	IMP-39bfa472	\N	Efectivo	0	0
3303	42	1	45.000000	10.000000	2025-10-14 00:00:00	13	0.00	0.76	4	3	IMP-47245a57	\N	Efectivo	0	0
3304	43	1	8.000000	2.000000	2025-10-14 00:00:00	13	0.00	0.10	9	3	IMP-8ccb626d	\N	Efectivo	0	0
3305	43	1	8.000000	2.000000	2025-10-15 00:00:00	13	0.00	0.10	4	4	IMP-04d0ba70	\N	Efectivo	0	0
3306	44	1	40.000000	15.000000	2025-10-15 00:00:00	13	0.00	2.62	7	4	IMP-249cd1f9	\N	Efectivo	0	0
3307	42	1	45.000000	10.000000	2025-10-16 00:00:00	13	0.00	0.94	7	6	IMP-ef88ce85	\N	Efectivo	0	0
3308	46	1	11.950000	7.000000	2025-10-16 00:00:00	13	0.05	0.89	7	6	IMP-394f895d	\N	Efectivo	0	0
3309	46	1	12.000000	7.000000	2025-10-17 00:00:00	13	0.00	0.79	8	4	IMP-a992e8eb	\N	Efectivo	0	0
3310	44	1	40.000000	15.000000	2025-10-17 00:00:00	13	0.00	0.68	8	8	IMP-48b11de0	\N	Efectivo	0	0
3311	41	1	5.000000	2.000000	2025-10-18 00:00:00	13	0.00	0.06	7	6	IMP-0a60dc1b	Regalo para cliente	Efectivo	0	0
3312	46	3	35.950000	21.000000	2025-10-18 00:00:00	13	0.05	3.55	5	5	IMP-78a3f508	\N	Efectivo	0	0
3313	41	1	5.000000	2.000000	2025-10-19 00:00:00	13	0.00	0.22	5	3	IMP-84e8dfa6	Regalo para cliente	Efectivo	0	0
3314	46	1	11.950000	7.000000	2025-10-19 00:00:00	13	0.05	0.44	8	7	IMP-6f930a0d	\N	Efectivo	0	0
3315	45	1	24.950000	10.000000	2025-10-20 00:00:00	13	0.05	3.03	8	3	IMP-fd851488	\N	Efectivo	0	0
3316	45	1	25.000000	10.000000	2025-10-20 00:00:00	13	0.00	2.20	8	8	IMP-0198e78c	\N	Efectivo	0	0
3317	43	1	8.000000	2.000000	2025-10-21 00:00:00	13	0.00	0.36	5	5	IMP-3e7f9693	\N	Efectivo	0	0
3318	41	1	4.900000	2.000000	2025-10-21 00:00:00	13	0.10	0.05	8	7	IMP-7513f0f5	Envío prioritario	Efectivo	0	0
3319	44	1	40.000000	15.000000	2025-10-22 00:00:00	13	0.00	1.66	5	3	IMP-f60d951c	\N	Efectivo	0	0
3320	43	1	8.000000	2.000000	2025-10-22 00:00:00	13	0.00	0.35	8	3	IMP-f2bd7a6d	\N	Efectivo	0	0
3321	44	1	39.950000	15.000000	2025-10-22 00:00:00	13	0.05	1.89	7	5	IMP-37b18933	Regalo para cliente	Efectivo	0	0
3322	42	1	45.000000	10.000000	2025-10-23 00:00:00	13	0.00	1.47	5	5	IMP-a5679249	\N	Efectivo	0	0
3323	46	1	12.000000	7.000000	2025-10-23 00:00:00	13	0.00	0.89	7	4	IMP-1a54f6e1	\N	Efectivo	0	0
3324	46	1	12.000000	7.000000	2025-10-24 00:00:00	13	0.00	0.90	9	8	IMP-45df3fc6	\N	Efectivo	0	0
3325	42	1	44.900000	10.000000	2025-10-24 00:00:00	13	0.10	1.12	6	8	IMP-8a4c2702	\N	Efectivo	0	0
3326	46	1	11.900000	7.000000	2025-10-24 00:00:00	13	0.10	0.51	9	7	IMP-87b0aae4	\N	Efectivo	0	0
3327	42	1	45.000000	10.000000	2025-10-24 00:00:00	13	0.00	0.82	7	3	IMP-385e8cbe	\N	Efectivo	0	0
3328	43	1	7.950000	2.000000	2025-10-24 00:00:00	13	0.05	0.19	6	8	IMP-002ceb49	\N	Efectivo	0	0
3329	45	1	25.000000	10.000000	2025-10-25 00:00:00	13	0.00	2.37	7	8	IMP-7b3c72f8	\N	Efectivo	0	0
3330	46	1	11.900000	7.000000	2025-10-26 00:00:00	13	0.10	1.22	9	8	IMP-89d00006	\N	Efectivo	0	0
3331	43	1	7.950000	2.000000	2025-10-26 00:00:00	13	0.05	0.15	5	3	IMP-7eda871e	\N	Efectivo	0	0
3332	44	1	40.000000	15.000000	2025-10-26 00:00:00	13	0.00	2.60	7	3	IMP-5abc355b	\N	Efectivo	0	0
3333	45	1	25.000000	10.000000	2025-10-27 00:00:00	13	0.00	0.91	8	8	IMP-ec596ea1	Envío prioritario	Efectivo	0	0
3334	46	1	12.000000	7.000000	2025-10-27 00:00:00	13	0.00	1.02	9	4	IMP-aba000f0	\N	Efectivo	0	0
3335	41	1	5.000000	2.000000	2025-10-27 00:00:00	13	0.00	0.08	8	5	IMP-26e8226d	\N	Efectivo	0	0
3336	45	1	24.900000	10.000000	2025-10-28 00:00:00	13	0.10	0.92	9	4	IMP-d1a51670	\N	Efectivo	0	0
3337	46	1	11.950000	7.000000	2025-10-30 00:00:00	13	0.05	0.32	5	7	IMP-a825001c	\N	Efectivo	0	0
3338	44	1	39.950000	15.000000	2025-10-30 00:00:00	13	0.05	0.86	6	6	IMP-e8e4cd09	Envío prioritario	Efectivo	0	0
3339	46	1	12.000000	7.000000	2025-10-30 00:00:00	13	0.00	0.35	5	3	IMP-78539a5f	\N	Efectivo	0	0
3340	44	1	40.000000	15.000000	2025-10-31 00:00:00	13	0.00	0.89	9	8	IMP-5314f14a	\N	Efectivo	0	0
3341	42	1	44.900000	10.000000	2025-10-31 00:00:00	13	0.10	1.12	8	7	IMP-296a3599	\N	Efectivo	0	0
3342	42	1	44.950000	10.000000	2025-10-31 00:00:00	13	0.05	1.20	4	8	IMP-66bf0527	\N	Efectivo	0	0
3343	44	1	40.000000	15.000000	2025-11-01 00:00:00	13	0.00	1.99	5	8	IMP-71c8c5ac	\N	Efectivo	0	0
3344	41	3	14.950000	6.000000	2025-11-02 00:00:00	13	0.05	0.48	8	6	IMP-44aded6f	\N	Efectivo	0	0
3345	41	1	5.000000	2.000000	2025-11-02 00:00:00	13	0.00	0.20	9	8	IMP-184a7995	Regalo para cliente	Efectivo	0	0
3346	42	1	44.950000	10.000000	2025-11-02 00:00:00	13	0.05	2.18	7	3	IMP-6aca4664	\N	Efectivo	0	0
3347	43	1	8.000000	2.000000	2025-11-03 00:00:00	13	0.00	0.09	5	7	IMP-4d9368ea	\N	Efectivo	0	0
3348	41	1	5.000000	2.000000	2025-11-03 00:00:00	13	0.00	0.15	8	8	IMP-634d8fcb	\N	Efectivo	0	0
3349	43	3	24.000000	6.000000	2025-11-03 00:00:00	13	0.00	0.29	8	5	IMP-2a6fc87b	Envío prioritario	Efectivo	0	0
3350	43	1	8.000000	2.000000	2025-11-03 00:00:00	13	0.00	0.28	6	7	IMP-ea8c27c0	Envío prioritario	Efectivo	0	0
3351	43	1	7.950000	2.000000	2025-11-04 00:00:00	13	0.05	0.08	5	7	IMP-fa7eccfc	\N	Efectivo	0	0
3352	45	1	25.000000	10.000000	2025-11-04 00:00:00	13	0.00	1.47	9	7	IMP-3f2d7b90	\N	Efectivo	0	0
3353	41	1	5.000000	2.000000	2025-11-04 00:00:00	13	0.00	0.17	5	6	IMP-1791b898	\N	Efectivo	0	0
3354	45	2	49.950000	20.000000	2025-11-04 00:00:00	13	0.05	6.95	7	5	IMP-235a8da4	\N	Efectivo	0	0
3355	44	2	80.000000	30.000000	2025-11-04 00:00:00	13	0.00	4.32	9	7	IMP-16c8296c	\N	Efectivo	0	0
3356	42	1	44.900000	10.000000	2025-11-05 00:00:00	13	0.10	1.86	8	6	IMP-99be4a1f	\N	Efectivo	0	0
3357	46	1	12.000000	7.000000	2025-11-05 00:00:00	13	0.00	0.54	5	6	IMP-9114f8ad	\N	Efectivo	0	0
3358	45	1	25.000000	10.000000	2025-11-05 00:00:00	13	0.00	1.87	7	4	IMP-a8030fc0	\N	Efectivo	0	0
3359	45	1	25.000000	10.000000	2025-11-07 00:00:00	13	0.00	2.28	7	5	IMP-e10c44fa	\N	Efectivo	0	0
3360	43	1	7.950000	2.000000	2025-11-07 00:00:00	13	0.05	0.35	9	7	IMP-9ef27657	\N	Efectivo	0	0
3361	46	1	11.950000	7.000000	2025-11-08 00:00:00	13	0.05	0.84	9	6	IMP-7c356d72	\N	Efectivo	0	0
3362	46	1	12.000000	7.000000	2025-11-09 00:00:00	13	0.00	1.20	6	8	IMP-897398f2	\N	Efectivo	0	0
3363	42	1	44.900000	10.000000	2025-11-09 00:00:00	13	0.10	1.67	6	4	IMP-054f02fe	\N	Efectivo	0	0
3364	43	1	7.950000	2.000000	2025-11-09 00:00:00	13	0.05	0.35	8	5	IMP-4657ee26	\N	Efectivo	0	0
3365	45	1	25.000000	10.000000	2025-11-10 00:00:00	13	0.00	3.12	5	8	IMP-052329a9	\N	Efectivo	0	0
3366	45	1	25.000000	10.000000	2025-11-10 00:00:00	13	0.00	2.26	4	6	IMP-e330b8c7	\N	Efectivo	0	0
3367	43	1	8.000000	2.000000	2025-11-10 00:00:00	13	0.00	0.37	5	7	IMP-b898bcec	\N	Efectivo	0	0
3368	41	2	10.000000	4.000000	2025-11-11 00:00:00	13	0.00	0.28	4	4	IMP-1ca0953a	\N	Efectivo	0	0
3369	44	1	40.000000	15.000000	2025-11-12 00:00:00	13	0.00	2.49	6	4	IMP-fc0ce90c	\N	Efectivo	0	0
3370	43	3	24.000000	6.000000	2025-11-13 00:00:00	13	0.00	0.90	7	3	IMP-2b493d1c	\N	Efectivo	0	0
3371	41	1	5.000000	2.000000	2025-11-13 00:00:00	13	0.00	0.11	7	8	IMP-665a4e98	Envío prioritario	Efectivo	0	0
3372	42	1	45.000000	10.000000	2025-11-13 00:00:00	13	0.00	0.74	8	6	IMP-c3f60046	\N	Efectivo	0	0
3373	45	1	25.000000	10.000000	2025-11-14 00:00:00	13	0.00	2.15	7	8	IMP-02552844	\N	Efectivo	0	0
3374	45	1	25.000000	10.000000	2025-11-15 00:00:00	13	0.00	2.65	4	3	IMP-d5753c9f	\N	Efectivo	0	0
3375	41	1	4.950000	2.000000	2025-11-15 00:00:00	13	0.05	0.08	8	4	IMP-c3a353b5	Regalo para cliente	Efectivo	0	0
3376	43	1	8.000000	2.000000	2025-11-16 00:00:00	13	0.00	0.32	4	4	IMP-1b60e3c4	\N	Efectivo	0	0
3377	46	1	11.950000	7.000000	2025-11-16 00:00:00	13	0.05	1.21	6	6	IMP-7857f727	\N	Efectivo	0	0
3378	45	1	25.000000	10.000000	2025-11-16 00:00:00	13	0.00	3.28	6	5	IMP-47c59e08	Regalo para cliente	Efectivo	0	0
3379	43	1	8.000000	2.000000	2025-11-17 00:00:00	13	0.00	0.22	6	8	IMP-207d9821	\N	Efectivo	0	0
3380	45	1	25.000000	10.000000	2025-11-18 00:00:00	13	0.00	3.35	7	5	IMP-ccec01cf	\N	Efectivo	0	0
3381	43	1	8.000000	2.000000	2025-11-18 00:00:00	13	0.00	0.26	5	5	IMP-edc46115	\N	Efectivo	0	0
3382	42	1	44.950000	10.000000	2025-11-20 00:00:00	13	0.05	1.42	6	8	IMP-7835afc4	\N	Efectivo	0	0
3383	46	1	11.900000	7.000000	2025-11-20 00:00:00	13	0.10	1.10	6	8	IMP-24c58c36	\N	Efectivo	0	0
3384	46	1	12.000000	7.000000	2025-11-21 00:00:00	13	0.00	0.76	9	8	IMP-7c3c4a54	\N	Efectivo	0	0
3385	41	1	5.000000	2.000000	2025-11-21 00:00:00	13	0.00	0.16	5	3	IMP-1163b938	\N	Efectivo	0	0
3386	46	1	12.000000	7.000000	2025-11-21 00:00:00	13	0.00	0.68	9	4	IMP-4eeab3ef	\N	Efectivo	0	0
3387	41	1	5.000000	2.000000	2025-11-22 00:00:00	13	0.00	0.16	6	8	IMP-67469c50	\N	Efectivo	0	0
3388	43	1	8.000000	2.000000	2025-11-22 00:00:00	13	0.00	0.23	5	5	IMP-d2064521	\N	Efectivo	0	0
3389	41	1	5.000000	2.000000	2025-11-22 00:00:00	13	0.00	0.14	4	7	IMP-2f5c24fd	\N	Efectivo	0	0
3390	41	1	5.000000	2.000000	2025-11-22 00:00:00	13	0.00	0.18	5	5	IMP-7dfe61d3	\N	Efectivo	0	0
3391	44	1	40.000000	15.000000	2025-11-22 00:00:00	13	0.00	1.08	7	8	IMP-799aaa23	\N	Efectivo	0	0
3392	45	3	75.000000	30.000000	2025-11-23 00:00:00	13	0.00	6.93	6	6	IMP-cdb04800	\N	Efectivo	0	0
3393	45	1	24.900000	10.000000	2025-11-23 00:00:00	13	0.10	2.96	4	8	IMP-50d4d7d5	\N	Efectivo	0	0
3752	44	1	40.000000	15.000000	2025-05-19 00:00:00	13	0.00	2.48	9	6	IMP-845b16d2	\N	Efectivo	0	0
3753	46	1	12.000000	7.000000	2025-05-20 00:00:00	13	0.00	0.88	7	8	IMP-845b16d2	\N	Efectivo	0	0
3754	43	1	7.950000	2.000000	2025-05-21 00:00:00	13	0.05	0.16	9	5	IMP-845b16d2	\N	Efectivo	0	0
3755	76	1	3.950000	3.000000	2025-05-22 00:00:00	13	0.05	0.08	5	8	IMP-845b16d2	\N	Efectivo	0	0
3756	42	1	45.000000	10.000000	2025-05-22 00:00:00	13	0.00	1.45	8	5	IMP-845b16d2	\N	Efectivo	0	0
3757	46	1	11.950000	7.000000	2025-05-23 00:00:00	13	0.05	0.99	8	4	IMP-845b16d2	\N	Efectivo	0	0
3758	46	1	11.900000	7.000000	2025-05-24 00:00:00	13	0.10	0.86	4	4	IMP-845b16d2	\N	Efectivo	0	0
3759	44	1	40.000000	15.000000	2025-05-24 00:00:00	13	0.00	2.47	7	4	IMP-845b16d2	\N	Efectivo	0	0
3760	43	1	8.000000	2.000000	2025-05-24 00:00:00	13	0.00	0.14	8	5	IMP-845b16d2	Envío prioritario	Efectivo	0	0
4063	46	1	11.900000	7.000000	2025-10-24 00:00:00	13	0.10	0.51	9	7	IMP-845b16d2	\N	Efectivo	0	0
4064	42	1	45.000000	10.000000	2025-10-24 00:00:00	13	0.00	0.82	7	3	IMP-845b16d2	\N	Efectivo	0	0
4065	43	1	7.950000	2.000000	2025-10-24 00:00:00	13	0.05	0.19	6	8	IMP-845b16d2	\N	Efectivo	0	0
4066	74	1	0.000000	1.000000	2025-10-25 00:00:00	13	0.00	2.37	7	8	IMP-845b16d2	\N	Efectivo	0	0
4067	46	1	11.900000	7.000000	2025-10-26 00:00:00	13	0.10	1.22	9	8	IMP-845b16d2	\N	Efectivo	0	0
4068	43	1	7.950000	2.000000	2025-10-26 00:00:00	13	0.05	0.15	5	3	IMP-845b16d2	\N	Efectivo	0	0
4069	44	1	40.000000	15.000000	2025-10-26 00:00:00	13	0.00	2.60	7	3	IMP-845b16d2	\N	Efectivo	0	0
4070	74	1	0.000000	1.000000	2025-10-27 00:00:00	13	0.00	0.91	8	8	IMP-845b16d2	Envío prioritario	Efectivo	0	0
4071	46	1	12.000000	7.000000	2025-10-27 00:00:00	13	0.00	1.02	9	4	IMP-845b16d2	\N	Efectivo	0	0
4072	76	1	4.000000	3.000000	2025-10-27 00:00:00	13	0.00	0.08	8	5	IMP-845b16d2	\N	Efectivo	0	0
4073	74	1	0.000000	1.000000	2025-10-28 00:00:00	13	0.10	0.92	9	4	IMP-845b16d2	\N	Efectivo	0	0
4074	46	1	11.950000	7.000000	2025-10-30 00:00:00	13	0.05	0.32	5	7	IMP-845b16d2	\N	Efectivo	0	0
4075	44	1	39.950000	15.000000	2025-10-30 00:00:00	13	0.05	0.86	6	6	IMP-845b16d2	Envío prioritario	Efectivo	0	0
4076	46	1	12.000000	7.000000	2025-10-30 00:00:00	13	0.00	0.35	5	3	IMP-845b16d2	\N	Efectivo	0	0
4077	44	1	40.000000	15.000000	2025-10-31 00:00:00	13	0.00	0.89	9	8	IMP-845b16d2	\N	Efectivo	0	0
4078	42	1	44.900000	10.000000	2025-10-31 00:00:00	13	0.10	1.12	8	7	IMP-845b16d2	\N	Efectivo	0	0
4079	42	1	44.950000	10.000000	2025-10-31 00:00:00	13	0.05	1.20	4	8	IMP-845b16d2	\N	Efectivo	0	0
4080	44	1	40.000000	15.000000	2025-11-01 00:00:00	13	0.00	1.99	5	8	IMP-845b16d2	\N	Efectivo	0	0
4081	76	3	11.950000	9.000000	2025-11-02 00:00:00	13	0.05	0.48	8	6	IMP-845b16d2	\N	Efectivo	0	0
4082	76	1	4.000000	3.000000	2025-11-02 00:00:00	13	0.00	0.20	9	8	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
4083	42	1	44.950000	10.000000	2025-11-02 00:00:00	13	0.05	2.18	7	3	IMP-845b16d2	\N	Efectivo	0	0
4084	43	1	8.000000	2.000000	2025-11-03 00:00:00	13	0.00	0.09	5	7	IMP-845b16d2	\N	Efectivo	0	0
4085	76	1	4.000000	3.000000	2025-11-03 00:00:00	13	0.00	0.15	8	8	IMP-845b16d2	\N	Efectivo	0	0
4086	43	3	24.000000	6.000000	2025-11-03 00:00:00	13	0.00	0.29	8	5	IMP-845b16d2	Envío prioritario	Efectivo	0	0
4087	43	1	8.000000	2.000000	2025-11-03 00:00:00	13	0.00	0.28	6	7	IMP-845b16d2	Envío prioritario	Efectivo	0	0
4088	43	1	7.950000	2.000000	2025-11-04 00:00:00	13	0.05	0.08	5	7	IMP-845b16d2	\N	Efectivo	0	0
4089	74	1	0.000000	1.000000	2025-11-04 00:00:00	13	0.00	1.47	9	7	IMP-845b16d2	\N	Efectivo	0	0
4090	76	1	4.000000	3.000000	2025-11-04 00:00:00	13	0.00	0.17	5	6	IMP-845b16d2	\N	Efectivo	0	0
4091	74	2	0.000000	2.000000	2025-11-04 00:00:00	13	0.05	6.95	7	5	IMP-845b16d2	\N	Efectivo	0	0
4092	44	2	80.000000	30.000000	2025-11-04 00:00:00	13	0.00	4.32	9	7	IMP-845b16d2	\N	Efectivo	0	0
4093	42	1	44.900000	10.000000	2025-11-05 00:00:00	13	0.10	1.86	8	6	IMP-845b16d2	\N	Efectivo	0	0
4094	46	1	12.000000	7.000000	2025-11-05 00:00:00	13	0.00	0.54	5	6	IMP-845b16d2	\N	Efectivo	0	0
4095	74	1	0.000000	1.000000	2025-11-05 00:00:00	13	0.00	1.87	7	4	IMP-845b16d2	\N	Efectivo	0	0
4096	74	1	0.000000	1.000000	2025-11-07 00:00:00	13	0.00	2.28	7	5	IMP-845b16d2	\N	Efectivo	0	0
4097	43	1	7.950000	2.000000	2025-11-07 00:00:00	13	0.05	0.35	9	7	IMP-845b16d2	\N	Efectivo	0	0
4098	46	1	11.950000	7.000000	2025-11-08 00:00:00	13	0.05	0.84	9	6	IMP-845b16d2	\N	Efectivo	0	0
4099	46	1	12.000000	7.000000	2025-11-09 00:00:00	13	0.00	1.20	6	8	IMP-845b16d2	\N	Efectivo	0	0
4100	42	1	44.900000	10.000000	2025-11-09 00:00:00	13	0.10	1.67	6	4	IMP-845b16d2	\N	Efectivo	0	0
4101	43	1	7.950000	2.000000	2025-11-09 00:00:00	13	0.05	0.35	8	5	IMP-845b16d2	\N	Efectivo	0	0
4102	74	1	0.000000	1.000000	2025-11-10 00:00:00	13	0.00	3.12	5	8	IMP-845b16d2	\N	Efectivo	0	0
4103	74	1	0.000000	1.000000	2025-11-10 00:00:00	13	0.00	2.26	4	6	IMP-845b16d2	\N	Efectivo	0	0
4104	43	1	8.000000	2.000000	2025-11-10 00:00:00	13	0.00	0.37	5	7	IMP-845b16d2	\N	Efectivo	0	0
4105	76	2	8.000000	6.000000	2025-11-11 00:00:00	13	0.00	0.28	4	4	IMP-845b16d2	\N	Efectivo	0	0
4106	44	1	40.000000	15.000000	2025-11-12 00:00:00	13	0.00	2.49	6	4	IMP-845b16d2	\N	Efectivo	0	0
4107	43	3	24.000000	6.000000	2025-11-13 00:00:00	13	0.00	0.90	7	3	IMP-845b16d2	\N	Efectivo	0	0
4108	76	1	4.000000	3.000000	2025-11-13 00:00:00	13	0.00	0.11	7	8	IMP-845b16d2	Envío prioritario	Efectivo	0	0
4109	42	1	45.000000	10.000000	2025-11-13 00:00:00	13	0.00	0.74	8	6	IMP-845b16d2	\N	Efectivo	0	0
4110	74	1	0.000000	1.000000	2025-11-14 00:00:00	13	0.00	2.15	7	8	IMP-845b16d2	\N	Efectivo	0	0
4111	74	1	0.000000	1.000000	2025-11-15 00:00:00	13	0.00	2.65	4	3	IMP-845b16d2	\N	Efectivo	0	0
4112	76	1	3.950000	3.000000	2025-11-15 00:00:00	13	0.05	0.08	8	4	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
4113	43	1	8.000000	2.000000	2025-11-16 00:00:00	13	0.00	0.32	4	4	IMP-845b16d2	\N	Efectivo	0	0
4114	46	1	11.950000	7.000000	2025-11-16 00:00:00	13	0.05	1.21	6	6	IMP-845b16d2	\N	Efectivo	0	0
4115	74	1	0.000000	1.000000	2025-11-16 00:00:00	13	0.00	3.28	6	5	IMP-845b16d2	Regalo para cliente	Efectivo	0	0
4116	43	1	8.000000	2.000000	2025-11-17 00:00:00	13	0.00	0.22	6	8	IMP-845b16d2	\N	Efectivo	0	0
4117	74	1	0.000000	1.000000	2025-11-18 00:00:00	13	0.00	3.35	7	5	IMP-845b16d2	\N	Efectivo	0	0
4118	43	1	8.000000	2.000000	2025-11-18 00:00:00	13	0.00	0.26	5	5	IMP-845b16d2	\N	Efectivo	0	0
4119	42	1	44.950000	10.000000	2025-11-20 00:00:00	13	0.05	1.42	6	8	IMP-845b16d2	\N	Efectivo	0	0
4120	46	1	11.900000	7.000000	2025-11-20 00:00:00	13	0.10	1.10	6	8	IMP-845b16d2	\N	Efectivo	0	0
4121	46	1	12.000000	7.000000	2025-11-21 00:00:00	13	0.00	0.76	9	8	IMP-845b16d2	\N	Efectivo	0	0
4122	76	1	4.000000	3.000000	2025-11-21 00:00:00	13	0.00	0.16	5	3	IMP-845b16d2	\N	Efectivo	0	0
4123	46	1	12.000000	7.000000	2025-11-21 00:00:00	13	0.00	0.68	9	4	IMP-845b16d2	\N	Efectivo	0	0
4124	76	1	4.000000	3.000000	2025-11-22 00:00:00	13	0.00	0.16	6	8	IMP-845b16d2	\N	Efectivo	0	0
4125	43	1	8.000000	2.000000	2025-11-22 00:00:00	13	0.00	0.23	5	5	IMP-845b16d2	\N	Efectivo	0	0
4126	76	1	4.000000	3.000000	2025-11-22 00:00:00	13	0.00	0.14	4	7	IMP-845b16d2	\N	Efectivo	0	0
4127	76	1	4.000000	3.000000	2025-11-22 00:00:00	13	0.00	0.18	5	5	IMP-845b16d2	\N	Efectivo	0	0
4128	44	1	40.000000	15.000000	2025-11-22 00:00:00	13	0.00	1.08	7	8	IMP-845b16d2	\N	Efectivo	0	0
4129	74	3	0.000000	3.000000	2025-11-23 00:00:00	13	0.00	6.93	6	6	IMP-845b16d2	\N	Efectivo	0	0
4130	74	1	0.000000	1.000000	2025-11-23 00:00:00	13	0.10	2.96	4	8	IMP-845b16d2	\N	Efectivo	0	0
4260	104	1	3.000000	1.272220	2025-12-17 03:59:02.806344	13	0.00	0.00	8	3	f01d9e8e		Efectivo	0.0	0.0
4322	78	1	5.000000	0.000000	2026-01-18 09:10:25.58	10	0.00	0.00	\N	17	92808acc		Tarjeta	0.0	0.0
4134	12	9	40.500000	18.540000	2025-12-08 16:49:47.015247	10	0.00	0.00	\N	13	edf9aace	\N	Efectivo	0	0
4135	14	4	18.000000	8.240000	2025-12-08 16:49:47.015247	10	0.00	0.00	\N	13	edf9aace	\N	Efectivo	0	0
4136	78	3	13.500000	0.000000	2025-12-08 16:53:25.426856	10	0.00	0.00	\N	13	90900834	\N	Efectivo	0	0
4137	79	5	22.500000	0.000000	2025-12-08 16:53:25.426856	10	0.00	0.00	\N	13	90900834	\N	Efectivo	0	0
4323	14	1	5.000000	2.060000	2026-01-18 09:10:25.58	10	0.00	0.00	\N	17	92808acc		Tarjeta	0.0	0.0
4324	13	2	10.000000	4.120000	2026-01-18 09:16:56.421	10	0.00	0.00	\N	17	4352d621		Tarjeta	0.0	0.0
4325	14	2	10.000000	4.120000	2026-01-18 09:16:56.421	10	0.00	0.00	\N	17	4352d621		Tarjeta	0.0	0.0
4326	78	1	5.000000	0.000000	2026-01-18 09:16:56.421	10	0.00	0.00	\N	17	4352d621		Tarjeta	0.0	0.0
4327	12	1	5.000000	2.060000	2026-01-18 09:16:56.421	10	0.00	0.00	\N	17	4352d621		Tarjeta	0.0	0.0
4328	79	1	5.000000	0.000000	2026-01-18 09:16:56.421	10	0.00	0.00	\N	17	4352d621		Tarjeta	0.0	0.0
7466	127	1	10.268837	2.982500	2025-09-18 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7467	127	1	10.268837	2.982500	2025-09-20 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Tarjeta	0	0
7468	128	1	12.548771	2.786526	2025-08-26 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7469	129	1	12.889444	2.817832	2025-09-09 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
4149	78	1	4.500000	0.000000	2025-12-14 14:36:25.478096	10	0.00	0.00	\N	17	7d1ae855	\N	Efectivo	0	0
4150	12	1	4.500000	2.060000	2025-12-14 14:36:25.478096	10	0.00	0.00	\N	17	7d1ae855	\N	Efectivo	0	0
4151	13	1	4.500000	2.060000	2025-12-14 15:07:23.321758	10	0.00	0.00	\N	17	48ec4ddb		Efectivo	0	0
4152	79	1	4.500000	0.000000	2025-12-14 15:08:06.231328	10	0.00	0.00	\N	17	74d6d317		Efectivo	0	0
4153	78	1	4.500000	0.000000	2025-12-14 15:21:13.087225	10	0.00	0.00	\N	17	809c458b		Efectivo	0	0
4154	79	1	4.500000	0.000000	2025-12-14 15:33:53.345674	10	0.00	0.00	\N	17	c4ecee9a		Efectivo	0	0
4155	12	1	4.500000	2.060000	2025-12-14 15:33:53.345674	10	0.00	0.00	\N	17	c4ecee9a		Efectivo	0	0
4156	79	1	4.500000	0.000000	2025-12-14 15:37:10.67768	10	0.00	0.00	\N	17	90dde78e		Efectivo	0	0
4157	78	1	4.500000	0.000000	2025-12-14 15:49:15.261136	10	0.00	0.00	\N	17	316c47e3		Efectivo	0	0
4158	12	1	4.500000	2.060000	2025-12-14 15:49:15.261136	10	0.00	0.00	\N	17	316c47e3		Efectivo	0	0
4159	78	1	4.500000	0.000000	2025-12-14 15:49:16.367563	10	0.00	0.00	\N	17	6b946d9e		Efectivo	0	0
4160	12	1	4.500000	2.060000	2025-12-14 15:49:16.367563	10	0.00	0.00	\N	17	6b946d9e		Efectivo	0	0
4161	78	1	4.500000	0.000000	2025-12-14 15:49:17.311338	10	0.00	0.00	\N	17	a09fb588		Efectivo	0	0
4162	12	1	4.500000	2.060000	2025-12-14 15:49:17.311338	10	0.00	0.00	\N	17	a09fb588		Efectivo	0	0
4163	13	1	4.500000	2.060000	2025-12-14 15:57:00.691565	10	0.00	0.00	\N	17	e1db0019		Efectivo	0	0
4164	79	1	4.500000	0.000000	2025-12-14 15:57:00.691565	10	0.00	0.00	\N	17	e1db0019		Efectivo	0	0
4180	13	1	4.500000	2.060000	2025-12-14 15:57:57.003414	10	0.00	0.00	\N	17	8ca3628a		Efectivo	0	0
4181	78	1	4.500000	0.000000	2025-12-14 15:57:57.003414	10	0.00	0.00	\N	17	8ca3628a		Efectivo	0	0
4182	12	1	4.500000	2.060000	2025-12-14 15:57:57.003414	10	0.00	0.00	\N	17	8ca3628a		Efectivo	0	0
4183	79	2	9.000000	0.000000	2025-12-14 15:57:57.003414	10	0.00	0.00	\N	17	8ca3628a		Efectivo	0	0
4184	14	1	4.500000	2.060000	2025-12-14 15:57:57.003414	10	0.00	0.00	\N	17	8ca3628a		Efectivo	0	0
4195	14	1	4.500000	2.060000	2025-12-14 16:03:53.621162	10	0.00	0.00	\N	17	49fccf01	\N	Efectivo	0	0
4196	79	1	4.500000	0.000000	2025-12-14 16:18:34.674407	10	0.00	0.00	\N	17	6503bdbb	\N	Efectivo	0	0
4197	12	1	4.500000	2.060000	2025-12-14 16:18:34.674407	10	0.00	0.00	\N	17	6503bdbb	\N	Efectivo	0	0
4198	13	1	4.500000	2.060000	2025-12-14 16:18:57.595463	10	0.00	0.00	\N	17	c801bdf9		Efectivo	0	0
4199	79	1	4.500000	0.000000	2025-12-14 16:18:57.595463	10	0.00	0.00	\N	17	c801bdf9		Efectivo	0	0
4200	78	1	4.500000	0.000000	2025-12-14 16:22:12.043006	10	0.00	0.00	\N	17	7e5abb72		Efectivo	0	0
4201	12	1	4.500000	2.060000	2025-12-14 16:22:12.043006	10	0.00	0.00	\N	17	7e5abb72		Efectivo	0	0
4202	14	1	4.500000	2.060000	2025-12-14 16:27:02.754952	10	0.00	0.00	\N	17	9317f52c		Efectivo	0	0
4203	78	1	4.500000	0.000000	2025-12-14 16:27:02.754952	10	0.00	0.00	\N	17	9317f52c		Efectivo	0	0
4204	12	1	4.500000	2.060000	2025-12-14 16:27:02.754952	10	0.00	0.00	\N	17	9317f52c		Efectivo	0	0
4205	12	1	4.500000	2.060000	2025-12-14 16:30:13.72276	10	0.00	0.00	\N	17	333ec417		Efectivo	0	0
4206	12	2	9.000000	4.120000	2025-12-14 16:39:12.392917	10	0.00	0.00	\N	17	30dbdcf8		Efectivo	0	0
4207	14	1	4.500000	2.060000	2025-12-14 16:39:12.392917	10	0.00	0.00	\N	17	30dbdcf8		Efectivo	0	0
4208	79	1	4.500000	0.000000	2025-12-14 16:39:12.392917	10	0.00	0.00	\N	17	30dbdcf8		Efectivo	0	0
4209	13	1	4.500000	2.060000	2025-12-14 16:40:22.185682	10	0.00	0.00	\N	17	e4b81e74		Efectivo	0	0
4210	79	1	4.500000	0.000000	2025-12-14 16:55:30.231809	10	0.00	0.00	\N	17	e024c0b8		Efectivo	0	0
4211	12	1	4.500000	2.060000	2025-12-14 17:08:48.655131	10	0.00	0.00	\N	17	46b80924	\N	Efectivo	0	0
4212	12	2	9.000000	4.120000	2025-12-14 17:08:59.467797	10	0.00	0.00	\N	17	ef2996c5		Efectivo	0	0
4213	13	1	4.500000	2.060000	2025-12-14 17:13:45.466379	10	0.00	0.00	\N	17	66862643		Efectivo	0	0
4214	78	1	4.500000	0.000000	2025-12-14 17:13:51.733886	10	0.00	0.00	\N	17	e6015713		Efectivo	0	0
4215	78	1	4.500000	0.000000	2025-12-14 17:15:45.581782	10	0.00	0.00	\N	17	b80c938a	\N	Efectivo	0	0
4216	12	1	4.500000	2.060000	2025-12-14 17:16:46.918791	10	0.00	0.00	\N	17	6264b729		Efectivo	0	0
4217	78	1	4.500000	0.000000	2025-12-14 17:21:50.969553	10	0.00	0.00	\N	17	322a375f		Efectivo	0	0
4218	12	1	4.500000	2.060000	2025-12-14 17:21:50.969553	10	0.00	0.00	\N	17	322a375f		Efectivo	0	0
4219	13	1	4.500000	2.060000	2025-12-14 17:21:50.969553	10	0.00	0.00	\N	17	322a375f		Efectivo	0	0
4220	79	1	4.500000	0.000000	2025-12-14 17:21:50.969553	10	0.00	0.00	\N	17	322a375f		Efectivo	0	0
4221	78	1	4.500000	0.000000	2025-12-14 17:24:53.345982	10	0.00	0.00	\N	17	809d3790		Efectivo	0	0
4222	13	1	4.500000	2.060000	2025-12-14 17:24:53.345982	10	0.00	0.00	\N	17	809d3790		Efectivo	0	0
4223	14	1	4.500000	2.060000	2025-12-14 17:24:53.345982	10	0.00	0.00	\N	17	809d3790		Efectivo	0	0
4224	79	1	4.500000	0.000000	2025-12-14 17:27:23.334302	10	0.00	0.00	\N	17	ef861aea		Efectivo	0	0
4225	13	1	4.500000	2.060000	2025-12-14 17:27:23.334302	10	0.00	0.00	\N	17	ef861aea		Efectivo	0	0
4226	12	1	4.500000	2.060000	2025-12-14 17:28:27.366392	10	0.00	0.00	\N	17	841e2025		Efectivo	0	0
4227	78	1	4.500000	0.000000	2025-12-14 17:28:27.366392	10	0.00	0.00	\N	17	841e2025		Efectivo	0	0
4228	79	1	4.500000	0.000000	2025-12-14 17:28:27.366392	10	0.00	0.00	\N	17	841e2025		Efectivo	0	0
4229	14	1	4.500000	2.060000	2025-12-14 17:36:43.235092	10	0.00	0.00	\N	17	7228a4ea		Efectivo	0	0
4230	78	1	4.500000	0.000000	2025-12-14 17:40:01.137552	10	0.00	0.00	\N	17	3bed0ab0		Efectivo	0	0
4231	78	1	4.500000	0.000000	2025-12-14 17:40:11.587943	10	0.00	0.00	\N	17	d79468b2		Efectivo	0	0
4232	79	1	4.500000	0.000000	2025-12-14 17:43:30.324929	10	0.00	0.00	\N	17	b75630a4	\N	Efectivo	0	0
4233	14	1	4.500000	2.060000	2025-12-14 17:43:30.324929	10	0.00	0.00	\N	17	b75630a4	\N	Efectivo	0	0
4234	79	1	4.500000	0.000000	2025-12-14 17:46:32.358758	10	0.00	0.00	\N	17	4799e6fb	\N	Efectivo	0	0
4235	13	1	4.500000	2.060000	2025-12-14 17:56:09.281672	10	0.00	0.00	\N	17	d5240035	\N	Efectivo	0	0
4236	14	1	4.500000	2.060000	2025-12-14 17:56:25.083963	10	0.00	0.00	\N	17	f8e24de1		Efectivo	0	0
4237	14	1	4.500000	2.060000	2025-12-14 17:58:03.25775	10	0.00	0.00	\N	17	f95fd686		Efectivo	0	0
4238	13	2	9.000000	4.120000	2025-12-14 17:58:03.25775	10	0.00	0.00	\N	17	f95fd686		Efectivo	0	0
4239	14	2	9.000000	4.120000	2025-12-14 18:10:19.68174	10	0.00	0.00	\N	17	3893d00e	\N	Efectivo	0	0
4240	14	1	4.500000	2.060000	2025-12-14 18:24:46.699336	10	0.00	0.00	\N	17	21f72863		Efectivo	0	0
4329	14	1	5.000000	2.060000	2026-01-18 09:18:49.63	10	0.00	0.00	\N	17	48694238		Tarjeta	0.0	0.0
4330	12	1	5.000000	2.060000	2026-01-18 09:18:49.63	10	0.00	0.00	\N	17	48694238		Tarjeta	0.0	0.0
7470	127	1	10.268837	2.982500	2025-09-02 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7471	129	1	12.889444	2.817832	2025-10-08 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7472	129	5	64.447219	14.089158	2025-09-28 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7473	129	1	12.889444	2.817832	2025-10-08 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7474	127	1	10.268837	2.982500	2025-10-14 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7475	128	1	12.548771	2.786526	2025-10-09 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Transferencia	0	0
7476	127	1	10.268837	2.982500	2025-10-14 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Transferencia	0	0
7477	129	2	25.778888	5.635663	2025-10-07 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7478	127	2	20.537675	5.965000	2025-10-16 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
7479	127	1	10.268837	2.982500	2025-10-16 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Transferencia	0	0
7480	129	2	25.778888	5.635663	2025-10-10 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7481	128	1	12.548771	2.786526	2025-09-28 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7482	127	1	10.268837	2.982500	2025-10-15 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7483	127	1	10.268837	2.982500	2025-10-21 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Transferencia	0	0
7484	129	1	12.889444	2.817832	2025-10-12 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7485	127	1	10.268837	2.982500	2025-10-13 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Efectivo	0	0
7486	129	1	12.889444	2.817832	2025-10-11 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7487	129	1	12.889444	2.817832	2025-10-11 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7488	128	1	12.548771	2.786526	2025-10-14 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7489	128	1	12.548771	2.786526	2025-11-14 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Transferencia	0	0
7490	129	2	25.778888	5.635663	2025-11-03 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7491	128	1	12.548771	2.786526	2025-11-05 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7492	129	1	12.889444	2.817832	2025-10-31 18:17:53.605635	26	0.00	0.00	38	37	\N	\N	Efectivo	0	0
7493	128	1	12.548771	2.786526	2025-11-13 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
7494	129	1	12.889444	2.817832	2025-10-29 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7495	129	2	25.778888	5.635663	2025-11-01 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7496	127	1	10.268837	2.982500	2025-11-03 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7497	129	1	12.889444	2.817832	2025-11-09 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7498	127	1	10.268837	2.982500	2025-10-29 18:17:53.605635	26	0.00	0.00	40	37	\N	\N	Transferencia	0	0
7499	128	1	12.548771	2.786526	2025-10-27 18:17:53.605635	26	0.00	0.00	41	37	\N	\N	Transferencia	0	0
7500	129	1	12.889444	2.817832	2025-11-13 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Efectivo	0	0
7501	129	2	25.778888	5.635663	2025-11-07 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Efectivo	0	0
7502	127	1	10.268837	2.982500	2025-10-26 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7503	127	1	10.268837	2.982500	2025-10-24 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7504	128	1	12.548771	2.786526	2025-11-12 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7505	129	1	12.889444	2.817832	2025-10-31 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7506	128	1	12.548771	2.786526	2025-11-18 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Tarjeta	0	0
7507	128	1	12.548771	2.786526	2025-11-06 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7508	128	1	12.548771	2.786526	2025-10-24 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7509	129	1	12.889444	2.817832	2025-11-08 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7510	127	1	10.268837	2.982500	2025-11-11 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7511	127	1	10.268837	2.982500	2025-11-05 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Tarjeta	0	0
7512	128	1	12.548771	2.786526	2025-11-15 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7513	129	2	25.778888	5.635663	2025-11-20 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
7514	129	1	12.889444	2.817832	2025-11-09 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Efectivo	0	0
7515	129	1	12.889444	2.817832	2025-11-10 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Transferencia	0	0
7516	129	1	12.889444	2.817832	2025-11-06 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7517	127	1	10.268837	2.982500	2025-10-27 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Transferencia	0	0
7518	129	2	25.778888	5.635663	2025-11-15 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7519	129	1	12.889444	2.817832	2025-11-18 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Tarjeta	0	0
7520	129	1	12.889444	2.817832	2025-10-29 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7521	128	1	12.548771	2.786526	2025-10-31 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7522	127	1	10.268837	2.982500	2025-11-04 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7523	129	1	12.889444	2.817832	2025-11-18 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7524	127	1	10.268837	2.982500	2025-11-03 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
7525	128	1	12.548771	2.786526	2025-11-06 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7526	127	1	10.268837	2.982500	2025-11-05 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7527	128	1	12.548771	2.786526	2025-10-26 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
7528	128	1	12.548771	2.786526	2025-10-30 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Tarjeta	0	0
7529	129	1	12.889444	2.817832	2025-11-12 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7530	129	1	12.889444	2.817832	2025-11-17 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
7531	127	1	10.268837	2.982500	2025-11-09 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7532	129	1	12.889444	2.817832	2025-10-26 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7533	127	2	20.537675	5.965000	2025-10-26 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7534	127	1	10.268837	2.982500	2025-11-06 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Tarjeta	0	0
7535	128	1	12.548771	2.786526	2025-11-08 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7536	127	2	20.537675	5.965000	2025-11-09 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7537	129	1	12.889444	2.817832	2025-11-06 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Tarjeta	0	0
4331	79	1	5.000000	0.000000	2026-01-18 09:33:20.442	10	0.00	0.00	\N	17	e2ef73e9		Efectivo	0.0	0.0
7538	129	1	12.889444	2.817832	2025-11-08 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7539	127	2	20.537675	5.965000	2025-11-20 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7540	127	1	10.268837	2.982500	2025-10-24 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7541	127	1	10.268837	2.982500	2025-10-26 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7542	129	1	12.889444	2.817832	2025-11-13 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Tarjeta	0	0
7543	128	1	12.548771	2.786526	2025-11-18 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7544	128	1	12.548771	2.786526	2025-11-06 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
7545	127	1	10.268837	2.982500	2025-11-12 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7546	129	1	12.889444	2.817832	2025-11-20 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
7547	127	5	51.344187	14.912500	2025-10-29 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Transferencia	0	0
7548	128	1	12.548771	2.786526	2025-11-17 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Tarjeta	0	0
7549	129	1	12.889444	2.817832	2025-10-26 18:17:53.605635	26	0.00	0.00	38	37	\N	\N	Tarjeta	0	0
7550	128	1	12.548771	2.786526	2025-11-19 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Transferencia	0	0
7551	129	1	12.889444	2.817832	2025-11-08 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7552	127	1	10.268837	2.982500	2025-11-07 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7553	128	1	12.548771	2.786526	2025-11-18 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Tarjeta	0	0
7554	127	1	10.268837	2.982500	2025-10-26 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7555	129	2	25.778888	5.635663	2025-11-07 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7556	128	1	12.548771	2.786526	2025-11-01 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
7557	127	1	10.268837	2.982500	2025-11-15 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Tarjeta	0	0
7558	127	2	20.537675	5.965000	2025-11-12 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7559	129	1	12.889444	2.817832	2025-11-03 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7560	127	2	20.537675	5.965000	2025-11-12 18:17:53.605635	26	0.00	0.00	41	37	\N	\N	Efectivo	0	0
7561	128	1	12.548771	2.786526	2025-11-06 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Tarjeta	0	0
7562	127	1	10.268837	2.982500	2025-10-27 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Tarjeta	0	0
7563	128	1	12.548771	2.786526	2025-10-24 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Transferencia	0	0
7564	127	1	10.268837	2.982500	2025-10-30 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7565	128	1	12.548771	2.786526	2025-11-02 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
7566	128	2	25.097542	5.573051	2025-11-15 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Transferencia	0	0
7567	127	2	20.537675	5.965000	2025-11-16 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Transferencia	0	0
7568	128	1	12.548771	2.786526	2025-11-18 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7569	127	1	10.268837	2.982500	2025-11-02 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
7570	128	1	12.548771	2.786526	2025-11-11 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Tarjeta	0	0
7571	127	1	10.268837	2.982500	2025-10-30 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7572	127	1	10.268837	2.982500	2025-10-27 18:17:53.605635	26	0.00	0.00	40	37	\N	\N	Tarjeta	0	0
7573	127	1	10.268837	2.982500	2025-11-09 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7574	128	1	12.548771	2.786526	2025-10-24 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7575	127	1	10.268837	2.982500	2025-10-27 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7576	128	1	12.548771	2.786526	2025-10-28 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7577	127	1	10.268837	2.982500	2025-11-28 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7578	127	1	10.268837	2.982500	2025-12-01 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7579	129	1	12.889444	2.817832	2025-12-18 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Efectivo	0	0
7580	128	2	25.097542	5.573051	2025-12-14 18:17:53.605635	26	0.00	0.00	41	37	\N	\N	Efectivo	0	0
7581	129	1	12.889444	2.817832	2025-11-27 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7582	127	1	10.268837	2.982500	2025-11-27 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7583	127	1	10.268837	2.982500	2025-11-29 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7584	129	1	12.889444	2.817832	2025-12-20 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7585	128	1	12.548771	2.786526	2025-11-28 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7586	127	1	10.268837	2.982500	2025-12-11 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7587	128	1	12.548771	2.786526	2025-12-19 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7588	129	1	12.889444	2.817832	2025-12-06 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7589	128	1	12.548771	2.786526	2025-11-27 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
7590	128	1	12.548771	2.786526	2025-12-06 18:17:53.605635	26	0.00	0.00	39	37	\N	\N	Efectivo	0	0
7591	128	1	12.548771	2.786526	2025-12-11 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Efectivo	0	0
7592	129	1	12.889444	2.817832	2025-12-11 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7593	129	1	12.889444	2.817832	2025-12-10 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Efectivo	0	0
7594	129	2	25.778888	5.635663	2025-12-06 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7595	128	1	12.548771	2.786526	2025-11-27 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7596	127	1	10.268837	2.982500	2025-11-23 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Tarjeta	0	0
7597	127	1	10.268837	2.982500	2025-11-29 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7598	128	1	12.548771	2.786526	2025-12-17 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7599	128	2	25.097542	5.573051	2025-12-11 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
7600	129	1	12.889444	2.817832	2025-11-23 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Transferencia	0	0
7601	128	1	12.548771	2.786526	2025-12-10 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7602	127	1	10.268837	2.982500	2025-12-04 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7603	128	1	12.548771	2.786526	2025-12-03 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7604	129	1	12.889444	2.817832	2025-12-19 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Transferencia	0	0
7605	128	1	12.548771	2.786526	2025-12-08 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7606	128	2	25.097542	5.573051	2025-12-20 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Efectivo	0	0
4332	12	1	5.000000	2.060000	2026-01-18 09:34:45.863	10	0.00	0.00	\N	17	ef3e8ace		Efectivo	0.0	0.0
4333	12	1	5.000000	2.060000	2026-01-18 09:41:18.69	10	0.00	0.00	\N	17	00fee12b		Tarjeta	0.0	0.0
4334	13	1	5.000000	2.060000	2026-01-18 09:41:18.69	10	0.00	0.00	\N	17	00fee12b		Tarjeta	0.0	0.0
7607	127	1	10.268837	2.982500	2025-12-16 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7608	128	1	12.548771	2.786526	2025-12-19 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7609	127	1	10.268837	2.982500	2025-12-01 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7610	128	1	12.548771	2.786526	2025-12-01 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Transferencia	0	0
7611	128	2	25.097542	5.573051	2025-11-26 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
7612	127	1	10.268837	2.982500	2025-11-29 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7613	128	1	12.548771	2.786526	2025-11-23 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7614	129	1	12.889444	2.817832	2025-12-13 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Efectivo	0	0
7615	129	1	12.889444	2.817832	2025-12-17 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Efectivo	0	0
7616	127	1	10.268837	2.982500	2025-12-02 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Transferencia	0	0
7617	128	1	12.548771	2.786526	2025-12-12 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7618	128	1	12.548771	2.786526	2025-12-02 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7619	127	1	10.268837	2.982500	2025-12-07 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7620	127	2	20.537675	5.965000	2025-12-10 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7621	129	1	12.889444	2.817832	2025-11-27 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
7622	129	2	25.778888	5.635663	2025-11-30 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Transferencia	0	0
7623	128	1	12.548771	2.786526	2025-12-10 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7624	128	1	12.548771	2.786526	2025-11-28 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7625	127	2	20.537675	5.965000	2025-12-01 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Efectivo	0	0
7626	128	1	12.548771	2.786526	2025-11-26 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7627	129	5	64.447219	14.089158	2025-12-11 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Transferencia	0	0
7628	129	1	12.889444	2.817832	2025-11-26 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7629	127	1	10.268837	2.982500	2025-11-30 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7630	129	1	12.889444	2.817832	2025-12-08 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Transferencia	0	0
7631	129	1	12.889444	2.817832	2025-12-15 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7632	128	1	12.548771	2.786526	2025-12-16 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7633	128	2	25.097542	5.573051	2025-11-24 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7634	128	2	25.097542	5.573051	2025-11-24 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7635	128	1	12.548771	2.786526	2025-12-05 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7636	129	1	12.889444	2.817832	2025-12-04 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
7637	127	1	10.268837	2.982500	2025-11-27 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7638	127	1	10.268837	2.982500	2025-12-11 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Transferencia	0	0
7639	129	1	12.889444	2.817832	2025-12-12 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7640	129	1	12.889444	2.817832	2025-11-26 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
7641	128	1	12.548771	2.786526	2025-12-04 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7642	129	1	12.889444	2.817832	2025-11-28 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Transferencia	0	0
7643	129	1	12.889444	2.817832	2025-11-24 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
7644	129	2	25.778888	5.635663	2025-12-04 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Transferencia	0	0
7645	129	2	25.778888	5.635663	2025-12-06 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7646	128	1	12.548771	2.786526	2025-12-08 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7647	127	1	10.268837	2.982500	2025-12-05 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Tarjeta	0	0
7648	128	1	12.548771	2.786526	2025-11-27 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7649	127	1	10.268837	2.982500	2025-12-15 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
7650	129	1	12.889444	2.817832	2025-12-16 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Efectivo	0	0
7651	128	1	12.548771	2.786526	2025-11-25 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Tarjeta	0	0
7652	127	1	10.268837	2.982500	2025-12-20 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7653	127	1	10.268837	2.982500	2025-11-26 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7654	128	1	12.548771	2.786526	2025-12-14 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7655	127	1	10.268837	2.982500	2025-12-02 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7656	129	1	12.889444	2.817832	2025-12-13 18:17:53.605635	26	0.00	0.00	42	37	\N	\N	Efectivo	0	0
7657	129	1	12.889444	2.817832	2025-12-07 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7658	129	1	12.889444	2.817832	2025-12-05 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7659	128	2	25.097542	5.573051	2025-12-06 18:17:53.605635	26	0.00	0.00	38	37	\N	\N	Efectivo	0	0
7660	129	1	12.889444	2.817832	2025-11-24 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7661	129	1	12.889444	2.817832	2025-11-25 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Transferencia	0	0
7662	129	2	25.778888	5.635663	2025-12-01 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
7663	129	1	12.889444	2.817832	2025-11-28 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7664	127	2	20.537675	5.965000	2025-11-30 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7665	128	1	12.548771	2.786526	2025-12-16 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Transferencia	0	0
7666	127	1	10.268837	2.982500	2025-12-05 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7667	128	1	12.548771	2.786526	2025-12-16 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7668	127	1	10.268837	2.982500	2025-11-25 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
7669	129	2	25.778888	5.635663	2025-11-24 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7670	128	1	12.548771	2.786526	2025-12-02 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7671	129	1	12.889444	2.817832	2025-12-06 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7672	128	1	12.548771	2.786526	2025-12-05 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7673	129	5	64.447219	14.089158	2025-12-08 18:17:53.605635	26	0.00	0.00	41	37	\N	\N	Transferencia	0	0
4335	12	1	5.000000	2.060000	2026-01-18 09:41:33.121	10	0.00	0.00	\N	17	f33539e0		Efectivo	0.0	0.0
4336	79	1	5.000000	0.000000	2026-01-18 09:41:33.121	10	0.00	0.00	\N	17	f33539e0		Efectivo	0.0	0.0
7674	127	1	10.268837	2.982500	2025-12-09 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7675	128	1	12.548771	2.786526	2025-11-24 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7676	127	1	10.268837	2.982500	2026-01-08 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7677	129	2	25.778888	5.635663	2026-01-10 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7678	129	1	12.889444	2.817832	2026-01-11 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Tarjeta	0	0
7679	127	1	10.268837	2.982500	2026-01-03 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Efectivo	0	0
7680	127	1	10.268837	2.982500	2026-01-06 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Tarjeta	0	0
7681	128	5	62.743854	13.932628	2026-01-08 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7682	127	1	10.268837	2.982500	2026-01-08 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7683	127	2	20.537675	5.965000	2025-12-31 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Transferencia	0	0
7684	129	1	12.889444	2.817832	2026-01-06 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7685	127	1	10.268837	2.982500	2025-12-29 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7686	129	1	12.889444	2.817832	2026-01-18 18:17:53.605635	26	0.00	0.00	40	37	\N	\N	Tarjeta	0	0
7687	127	1	10.268837	2.982500	2025-12-25 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Transferencia	0	0
7688	129	1	12.889444	2.817832	2026-01-04 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7689	127	2	20.537675	5.965000	2025-12-27 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7690	129	1	12.889444	2.817832	2026-01-07 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Transferencia	0	0
7691	127	1	10.268837	2.982500	2026-01-11 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Tarjeta	0	0
7692	127	1	10.268837	2.982500	2026-01-13 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7693	128	1	12.548771	2.786526	2026-01-14 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Efectivo	0	0
7694	129	1	12.889444	2.817832	2026-01-09 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7695	128	1	12.548771	2.786526	2025-12-25 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7696	129	1	12.889444	2.817832	2026-01-01 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7697	127	1	10.268837	2.982500	2026-01-19 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Transferencia	0	0
7698	128	1	12.548771	2.786526	2026-01-14 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Transferencia	0	0
7699	127	2	20.537675	5.965000	2026-01-08 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7700	129	1	12.889444	2.817832	2025-12-23 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Efectivo	0	0
7701	129	1	12.889444	2.817832	2025-12-25 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Tarjeta	0	0
7702	127	1	10.268837	2.982500	2025-12-27 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7703	129	1	12.889444	2.817832	2026-01-01 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7704	129	1	12.889444	2.817832	2026-01-02 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7705	128	1	12.548771	2.786526	2026-01-01 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
7706	127	1	10.268837	2.982500	2025-12-24 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Tarjeta	0	0
7707	127	1	10.268837	2.982500	2026-01-19 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7708	128	2	25.097542	5.573051	2026-01-09 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
7709	129	1	12.889444	2.817832	2026-01-06 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Tarjeta	0	0
7710	127	1	10.268837	2.982500	2026-01-18 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Transferencia	0	0
7711	129	1	12.889444	2.817832	2026-01-11 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7712	128	2	25.097542	5.573051	2026-01-03 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7713	127	2	20.537675	5.965000	2026-01-07 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7714	127	1	10.268837	2.982500	2026-01-19 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7715	128	2	25.097542	5.573051	2026-01-10 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Tarjeta	0	0
7716	127	2	20.537675	5.965000	2025-12-26 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Transferencia	0	0
7717	128	1	12.548771	2.786526	2026-01-08 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7718	129	1	12.889444	2.817832	2025-12-26 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7719	127	1	10.268837	2.982500	2026-01-04 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7720	128	1	12.548771	2.786526	2025-12-29 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Efectivo	0	0
7721	129	1	12.889444	2.817832	2025-12-26 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Tarjeta	0	0
7722	127	1	10.268837	2.982500	2026-01-17 18:17:53.605635	26	0.00	0.00	38	37	\N	\N	Efectivo	0	0
7723	129	1	12.889444	2.817832	2025-12-25 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Tarjeta	0	0
7724	129	1	12.889444	2.817832	2025-12-26 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7725	128	1	12.548771	2.786526	2026-01-06 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7726	129	1	12.889444	2.817832	2026-01-05 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7727	127	1	10.268837	2.982500	2026-01-05 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7728	128	1	12.548771	2.786526	2026-01-09 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7729	128	1	12.548771	2.786526	2026-01-03 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7730	129	1	12.889444	2.817832	2026-01-17 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Efectivo	0	0
7731	127	1	10.268837	2.982500	2026-01-03 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7732	129	1	12.889444	2.817832	2026-01-01 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7733	129	1	12.889444	2.817832	2026-01-09 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7734	129	1	12.889444	2.817832	2026-01-14 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7735	127	1	10.268837	2.982500	2026-01-13 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Transferencia	0	0
7736	128	1	12.548771	2.786526	2026-01-19 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
7737	128	5	62.743854	13.932628	2026-01-07 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Tarjeta	0	0
7738	127	5	51.344187	14.912500	2026-01-11 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7739	129	2	25.778888	5.635663	2025-12-31 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7740	128	2	25.097542	5.573051	2026-01-04 18:17:53.605635	26	0.00	0.00	39	36	\N	\N	Transferencia	0	0
7741	129	1	12.889444	2.817832	2026-01-14 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
4337	13	1	5.000000	2.060000	2026-01-18 09:43:20.064	10	0.00	0.00	\N	17	c82ceba9		Tarjeta	0.0	0.0
4338	78	2	10.000000	0.000000	2026-01-18 09:43:20.064	10	0.00	0.00	\N	17	c82ceba9		Tarjeta	0.0	0.0
4339	14	1	5.000000	2.060000	2026-01-18 09:43:20.064	10	0.00	0.00	\N	17	c82ceba9		Tarjeta	0.0	0.0
7742	129	1	12.889444	2.817832	2026-01-10 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7743	127	1	10.268837	2.982500	2026-01-14 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7744	129	1	12.889444	2.817832	2026-01-03 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7745	128	1	12.548771	2.786526	2025-12-31 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Efectivo	0	0
7746	127	1	10.268837	2.982500	2025-12-31 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7747	129	1	12.889444	2.817832	2026-01-14 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7748	127	1	10.268837	2.982500	2025-12-26 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7749	127	1	10.268837	2.982500	2026-01-17 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Efectivo	0	0
7750	127	1	10.268837	2.982500	2026-01-13 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Efectivo	0	0
7751	127	1	10.268837	2.982500	2025-12-25 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Efectivo	0	0
7752	129	1	12.889444	2.817832	2025-12-24 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Tarjeta	0	0
7753	128	1	12.548771	2.786526	2026-01-13 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Tarjeta	0	0
7754	127	1	10.268837	2.982500	2026-01-02 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7755	128	2	25.097542	5.573051	2026-01-18 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Tarjeta	0	0
7756	128	1	12.548771	2.786526	2026-01-14 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Transferencia	0	0
7757	129	1	12.889444	2.817832	2026-01-11 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Tarjeta	0	0
7758	129	1	12.889444	2.817832	2026-01-03 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Transferencia	0	0
7759	128	1	12.548771	2.786526	2026-01-04 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Efectivo	0	0
7760	129	1	12.889444	2.817832	2026-01-07 18:17:53.605635	26	0.00	0.00	41	37	\N	\N	Efectivo	0	0
7761	129	1	12.889444	2.817832	2026-01-18 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Transferencia	0	0
7762	127	1	10.268837	2.982500	2026-01-19 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7763	128	1	12.548771	2.786526	2026-01-11 18:17:53.605635	26	0.00	0.00	42	35	\N	\N	Efectivo	0	0
7764	129	1	12.889444	2.817832	2026-01-09 18:17:53.605635	26	0.00	0.00	40	34	\N	\N	Efectivo	0	0
7765	128	1	12.548771	2.786526	2026-01-12 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Efectivo	0	0
7766	127	1	10.268837	2.982500	2026-01-04 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7767	129	1	12.889444	2.817832	2026-01-06 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7768	127	1	10.268837	2.982500	2025-12-24 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Tarjeta	0	0
7769	129	2	25.778888	5.635663	2026-01-17 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7770	127	1	10.268837	2.982500	2025-12-28 18:17:53.605635	26	0.00	0.00	41	34	\N	\N	Efectivo	0	0
7771	127	1	10.268837	2.982500	2026-01-16 18:17:53.605635	26	0.00	0.00	38	34	\N	\N	Tarjeta	0	0
7772	128	1	12.548771	2.786526	2026-01-09 18:17:53.605635	26	0.00	0.00	40	37	\N	\N	Efectivo	0	0
7773	127	2	20.537675	5.965000	2026-01-10 18:17:53.605635	26	0.00	0.00	39	34	\N	\N	Transferencia	0	0
7774	129	1	12.889444	2.817832	2025-12-26 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7775	127	1	10.268837	2.982500	2026-01-13 18:17:53.605635	26	0.00	0.00	38	35	\N	\N	Transferencia	0	0
7776	128	1	12.548771	2.786526	2026-01-15 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7777	128	1	12.548771	2.786526	2025-12-27 18:17:53.605635	26	0.00	0.00	42	36	\N	\N	Efectivo	0	0
7778	129	5	64.447219	14.089158	2026-01-14 18:17:53.605635	26	0.00	0.00	42	34	\N	\N	Efectivo	0	0
7779	127	2	20.537675	5.965000	2025-12-26 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Transferencia	0	0
7780	128	5	62.743854	13.932628	2025-12-25 18:17:53.605635	26	0.00	0.00	38	36	\N	\N	Tarjeta	0	0
7781	127	1	10.268837	2.982500	2025-12-26 18:17:53.605635	26	0.00	0.00	40	36	\N	\N	Tarjeta	0	0
7782	128	1	12.548771	2.786526	2026-01-05 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7783	129	1	12.889444	2.817832	2026-01-12 18:17:53.605635	26	0.00	0.00	41	36	\N	\N	Efectivo	0	0
7784	127	2	20.537675	5.965000	2025-12-24 18:17:53.605635	26	0.00	0.00	40	35	\N	\N	Efectivo	0	0
7785	129	1	12.889444	2.817832	2026-01-03 18:17:53.605635	26	0.00	0.00	39	35	\N	\N	Efectivo	0	0
7786	129	2	25.778888	5.635663	2025-12-31 18:17:53.605635	26	0.00	0.00	41	35	\N	\N	Transferencia	0	0
15855	185	2	30.000000	3.834056	2026-04-09 20:06:16.424174	29	0.00	0.00	\N	89	4aafe736		Transferencia	0.0	0.0
4340	79	1	5.000000	0.000000	2026-01-18 10:22:52.781	10	0.00	0.00	\N	17	36c34ae8		Efectivo	0.0	0.0
4341	12	1	5.000000	2.060000	2026-01-18 10:22:58.754	10	0.00	0.00	\N	17	face1bd7		Tarjeta	0.0	0.0
7787	129	1	13.353464	3.450844	2026-01-23 14:10:50.545597	26	0.00	0.00	\N	38	bfb800c4	Recargo Pago (3.6%): $0.92 [Cobrado]	Tarjeta	0.0	0.0
7788	128	1	13.000527	3.351569	2026-01-23 14:10:50.545597	26	0.00	0.00	\N	38	bfb800c4	Recargo Pago (3.6%): $0.92 [Cobrado]	Tarjeta	0.0	0.0
15856	145	1	5.500000	1.055754	2026-04-13 16:35:30.574596	3	0.00	0.00	90	14	P-76	Pedido #76. 	Efectivo	0.0	0
4342	12	1	5.000000	2.060000	2026-01-18 10:26:02.221	10	0.00	0.00	\N	17	077af582		Tarjeta	0.0	0.0
7789	129	2	25.778888	6.901688	2026-01-23 14:17:42.256286	26	0.00	0.00	\N	\N	\N	\N	Efectivo	0	0
15857	144	1	3.000000	1.354866	2026-04-13 16:36:20.030899	3	0.00	0.00	88	14	P-71	Pedido #71. 	Efectivo	0.0	0
4343	14	1	5.000000	2.060000	2026-01-18 10:35:46.159	10	0.00	0.00	\N	17	80821bda		Tarjeta	0.0	0.0
4344	79	1	5.000000	0.000000	2026-01-18 10:35:57.407	10	0.00	0.00	\N	17	a6c76595		Tarjeta	0.0	0.0
7790	127	1	10.268837	25.003716	2026-01-23 08:41:54.999	26	0.00	0.00	\N	39	f2df84c5		Tarjeta	0.0	0.0
15858	144	1	3.000000	1.354866	2026-04-13 16:36:27.913101	3	0.00	0.00	87	14	P-69	Pedido #69. 	Efectivo	0.0	0
15859	116	2	6.000000	1.826136	2026-04-13 16:36:37.280551	3	0.00	0.00	89	14	P-73	Pedido #73. 	Efectivo	0.0	0
4345	78	1	5.000000	0.000000	2026-01-18 10:36:06.259	10	0.00	0.00	\N	17	1cbb81ab		Tarjeta	0.0	0.0
4346	13	1	5.000000	2.060000	2026-01-18 10:36:06.259	10	0.00	0.00	\N	17	1cbb81ab		Tarjeta	0.0	0.0
15860	180	1	35.000000	10.731006	2026-04-16 23:21:20.39205	31	0.00	0.00	105	83	P-91	Pedido #91. 	Transferencia	0.0	0
4347	79	1	5.000000	0.000000	2026-01-18 10:39:09.286	10	0.00	0.00	\N	17	9f09e589		Tarjeta	0.0	0.0
15861	202	5	25.000000	19.616760	2026-04-17 10:47:48.596	26	0.00	0.90	39	38	bd3689b3	Recargo Pago (3.6%): $1.39 [Absorbido]	Efectivo	50.0	11.5
15862	203	3	13.500000	1.031982	2026-04-17 10:47:48.596	26	0.00	0.49	39	38	bd3689b3	Recargo Pago (3.6%): $1.39 [Absorbido]	Efectivo	50.0	11.5
4348	13	1	5.000000	2.060000	2026-01-18 16:50:02.884864	10	0.00	0.00	\N	17	c668c2ed		Efectivo	0.0	0.0
15863	219	5	50.000000	9.355220	2026-04-20 15:24:36.354312	29	0.00	0.00	\N	98	ad8d879a		Transferencia	0.0	0.0
15864	185	6	90.000000	11.502168	2026-04-20 15:24:36.354312	29	0.00	0.00	\N	98	ad8d879a		Transferencia	0.0	0.0
15865	172	5	25.000000	4.222735	2026-04-20 15:24:36.354312	29	0.00	0.00	\N	98	ad8d879a		Transferencia	0.0	0.0
15866	195	2	4.000000	0.576666	2026-04-20 15:24:36.354312	29	0.00	0.00	\N	98	ad8d879a		Transferencia	0.0	0.0
4349	12	1	5.000000	2.060000	2026-01-18 10:50:02.493	10	0.00	0.00	\N	17	33401f82		Tarjeta	0.0	0.0
15867	173	5	40.000000	9.307215	2026-04-20 15:26:39.200787	29	0.00	0.00	\N	98	68d8f11b		Tarjeta	0.0	0.0
4350	12	1	5.000000	2.060000	2026-01-18 11:00:51.616	10	0.00	0.00	\N	17	4572cc10		Tarjeta	0.0	0.0
4351	14	1	5.000000	2.060000	2026-01-18 11:00:51.616	10	0.00	0.00	\N	17	4572cc10		Tarjeta	0.0	0.0
15868	219	2	20.000000	3.742088	2026-04-20 15:30:05.627169	29	0.00	0.00	\N	89	e11154fb		Transferencia	0.0	0.0
15869	173	2	16.000000	3.722886	2026-04-20 15:30:05.627169	29	0.00	0.00	\N	89	e11154fb		Transferencia	0.0	0.0
1134	12	1	4.500000	2.060000	2025-11-16 15:14:15.713167	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1135	13	1	4.500000	2.060000	2025-11-16 15:14:22.524561	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1136	14	1	4.500000	2.060000	2025-11-16 15:32:01.833789	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1137	13	1	4.500000	2.060000	2025-11-16 15:32:06.403027	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1138	12	1	4.500000	2.060000	2025-11-16 15:32:10.505221	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1139	13	1	4.500000	2.060000	2025-11-16 15:47:36.23301	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1140	12	1	4.500000	2.060000	2025-11-16 15:57:49.089205	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1141	12	1	4.500000	2.060000	2025-11-16 16:31:09.320698	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1142	12	1	4.500000	2.060000	2025-11-16 16:36:07.379856	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1143	14	1	4.500000	2.060000	2025-11-16 16:36:12.183245	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1144	12	1	4.500000	2.060000	2025-11-16 16:42:35.835995	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1145	12	1	4.500000	2.060000	2025-11-16 16:53:08.955186	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1146	13	1	4.500000	2.060000	2025-11-16 16:53:13.730758	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1147	12	1	4.500000	2.060000	2025-11-16 17:06:55.435612	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1148	12	1	4.500000	2.060000	2025-11-16 17:30:01.518734	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1149	14	1	4.500000	2.060000	2025-11-16 17:30:13.96068	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1151	13	1	4.500000	2.060000	2025-11-16 17:44:30.888924	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1152	14	1	4.500000	2.060000	2025-11-16 17:44:34.938017	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1153	13	2	9.000000	4.120000	2025-11-16 17:50:16.329342	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1154	13	1	4.500000	2.060000	2025-11-16 18:07:35.644502	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1155	13	1	4.500000	2.060000	2025-11-16 18:07:42.622339	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1156	13	1	4.500000	2.060000	2025-11-16 18:09:22.517816	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1158	12	1	4.500000	2.060000	2025-11-16 18:12:05.173626	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1159	14	1	4.500000	2.060000	2025-11-16 18:15:16.696629	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1160	12	1	4.500000	2.060000	2025-11-16 18:16:09.87017	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1161	14	1	4.500000	2.060000	2025-11-16 18:31:00.727816	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1162	12	1	4.500000	2.060000	2025-11-16 18:37:45.992375	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1163	14	1	4.500000	2.060000	2025-11-16 18:37:51.557023	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1164	14	1	4.500000	2.060000	2025-11-16 19:13:00.971128	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1165	12	1	4.500000	2.060000	2025-11-16 19:13:05.557638	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1167	14	4	18.000000	8.240000	2025-11-16 19:14:23.970884	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1168	12	2	9.000000	4.120000	2025-11-16 19:14:54.373972	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1169	12	1	4.500000	2.060000	2025-11-16 19:18:02.101832	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
1170	12	1	4.500000	2.060000	2025-11-16 19:31:04.102774	10	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
4352	79	1	5.000000	0.000000	2026-01-18 11:05:52.293	10	0.00	0.00	\N	17	3e639008		Efectivo	0.0	0.0
3397	45	2	50.000000	20.000000	2025-11-25 21:57:24.216484	13	0.00	0.00	\N	\N	\N	\N	Indefinido	0	0
15870	221	2	30.000000	4.849474	2026-04-20 15:39:46.016815	29	0.00	0.00	\N	98	5c57fa9d		Transferencia	0.0	0.0
4131	74	1	0.000000	1.000000	2025-11-28 20:00:21.903686	13	0.00	0.00	5	6	\N	Generado desde Pedido	Indefinido	0	0
4132	45	1	25.000000	10.000000	2025-12-02 16:07:38.73933	13	0.00	0.00	11	10	\N	Generado desde Pedido	Indefinido	0	0
4261	45	51	1275.000000	510.000000	2025-12-17 04:04:46.016277	13	0.00	0.00	9	6	0e776b04		Efectivo	0.0	0.0
15871	219	2	20.000000	3.742088	2026-04-20 09:39:45.702	29	0.00	0.00	\N	70	3619eae0		Transferencia	0.0	0.0
15872	220	1	15.000000	3.166269	2026-04-20 09:39:45.702	29	0.00	0.00	\N	70	3619eae0		Transferencia	0.0	0.0
15873	185	2	30.000000	3.834056	2026-04-20 09:39:45.702	29	0.00	0.00	\N	70	3619eae0		Transferencia	0.0	0.0
15874	153	1	25.000000	1.911829	2026-04-20 09:39:45.702	29	0.00	0.00	\N	70	3619eae0		Transferencia	0.0	0.0
15875	223	1	4.500000	0.000000	2026-04-20 19:11:54.914348	40	0.00	0.00	113	107	P-98	Pedido #98. Ya fue pagado	Transferencia	0.0	0
15876	223	1	4.500000	0.000000	2026-04-20 19:14:15.769798	40	0.00	0.00	111	107	P-100	Pedido #100. 	Transferencia	0.0	0
15877	224	75	375.000000	0.000000	2026-04-20 19:17:20.550645	40	0.00	0.00	116	108	P-101	Pedido #101. 	Efectivo	0.0	0
15878	223	3	13.500000	0.000000	2026-04-20 19:18:22.029069	40	0.00	0.00	116	108	P-102	Pedido #102. 	Transferencia	0.0	0
15879	166	1	42.000000	6.573071	2026-04-21 17:44:20.996116	31	0.00	0.00	117	82	P-103	Pedido #103. 	Transferencia	0.0	0
15880	177	2	70.000000	29.729766	2026-04-22 00:34:04.738158	31	0.00	0.00	100	83	P-85	Pedido #85. 	Transferencia	0.0	0
10418	129	1	12.889444	3.450844	2026-01-24 09:40:49.92	26	0.00	0.00	\N	38	06e8397e		Efectivo	0.0	0.0
10419	90	1	5.000000	0.894322	2026-01-27 03:33:38.007803	3	0.00	0.00	\N	\N	P-19	Venta generada desde Pedido #19. Entrega el sábado 20	Efectivo	0	0
10420	146	1	15.000000	5.000000	2026-01-28 02:19:38.479421	13	0.00	0.00	5	7	e1263709		Efectivo	20.0	5.0
10421	108	1	25.900000	10.000000	2026-01-28 02:36:09.231952	13	0.00	0.00	\N	6	b273c19f	Recargo Pago (3.6%): $1.53 [Cobrado]	Transferencia	0.0	0.0
10422	74	1	12.432000	1.000000	2026-01-28 02:36:09.231952	13	0.00	0.00	\N	6	b273c19f	Recargo Pago (3.6%): $1.53 [Cobrado]	Transferencia	0.0	0.0
10423	103	1	5.801600	3.500000	2026-01-28 02:36:09.231952	13	0.00	0.00	\N	6	b273c19f	Recargo Pago (3.6%): $1.53 [Cobrado]	Transferencia	0.0	0.0
10424	103	1	8.600000	3.500000	2026-01-28 02:44:19.521188	13	0.00	0.00	\N	\N	P-29	Venta generada desde Pedido #29. 	Efectivo	0	0
10425	88	1	6.000000	2.260348	2026-01-28 14:23:37.104	3	0.00	0.22	\N	15	a9ac46b8	Recargo Pago (3.6%): $0.22 [Absorbido]	Tarjeta	0.0	0.0
10426	89	1	2.500000	0.869714	2026-01-28 14:24:12.768	3	0.00	0.09	\N	15	8116f385	Recargo Pago (3.6%): $0.09 [Absorbido]	Tarjeta	0.0	0.0
10427	147	1	3.500000	1.524768	2026-01-28 14:24:42.776	3	0.00	0.13	\N	15	e63e3424	Recargo Pago (3.6%): $0.13 [Absorbido]	Tarjeta	0.0	0.0
10428	144	3	9.000000	3.976536	2026-01-28 14:25:24.305	3	0.00	0.32	\N	15	1db5ef3c	Recargo Pago (3.6%): $0.32 [Absorbido]	Tarjeta	0.0	0.0
10429	147	1	3.500000	1.524768	2026-01-28 14:26:19.403	3	0.00	0.13	\N	15	bb1d5af1	Recargo Pago (3.6%): $0.13 [Absorbido]	Tarjeta	0.0	0.0
10430	89	2	5.000000	1.739428	2026-01-28 14:26:50.296	3	0.00	0.18	\N	15	bc9d055d	Recargo Pago (3.6%): $0.18 [Absorbido]	Tarjeta	0.0	0.0
10431	116	1	3.000000	0.931150	2026-01-28 14:27:40.362	3	0.00	0.11	\N	15	a5824018	Recargo Pago (3.6%): $0.11 [Absorbido]	Tarjeta	0.0	0.0
10432	80	1	5.000000	1.486881	2026-01-28 14:28:46.986	3	0.00	0.18	\N	15	8edbc89e	Recargo Pago (3.5%): $0.18 [Absorbido]	Tarjeta	0.0	0.0
10433	88	1	6.000000	2.260348	2026-01-28 14:29:24.144	3	0.00	0.22	\N	15	26e84ccc	Recargo Pago (3.6%): $0.22 [Absorbido]	Tarjeta	0.0	0.0
10434	80	1	5.000000	1.486881	2026-01-28 14:30:06.458	3	0.00	0.18	\N	15	1b75e1e9	Recargo Pago (3.6%): $0.18 [Absorbido]	Tarjeta	0.0	0.0
10435	88	1	6.000000	2.260348	2026-01-28 14:30:32.498	3	0.00	0.22	\N	15	54ea812b	Recargo Pago (3.6%): $0.31 [Absorbido]	Tarjeta	0.0	0.0
10436	89	1	2.500000	0.869714	2026-01-28 14:30:32.498	3	0.00	0.09	\N	15	54ea812b	Recargo Pago (3.6%): $0.31 [Absorbido]	Tarjeta	0.0	0.0
10439	88	2	12.000000	4.520696	2026-01-28 22:42:34.57042	3	0.00	0.00	\N	\N	P-30	Venta generada desde Pedido #30. 	Efectivo	0	0
10440	89	1	2.500000	0.869714	2026-01-28 17:14:30.527	3	0.00	0.09	\N	15	1c30bbf8	Recargo Pago (3.6%): $0.09 [Absorbido]	Tarjeta	0.0	0.0
10441	116	1	3.000000	0.931150	2026-01-28 17:14:44.653	3	0.00	0.11	\N	15	64767c34	Recargo Pago (3.6%): $0.11 [Absorbido]	Tarjeta	0.0	0.0
10442	147	1	3.500000	1.524768	2026-01-28 17:15:48.318	3	0.00	0.13	\N	15	a7145e50	Recargo Pago (3.6%): $0.49 [Absorbido]	Tarjeta	0.0	0.0
10443	82	2	10.000000	3.940910	2026-01-28 17:15:48.318	3	0.00	0.36	\N	15	a7145e50	Recargo Pago (3.6%): $0.49 [Absorbido]	Tarjeta	0.0	0.0
10444	147	1	3.500000	1.524768	2026-01-28 17:18:31.19	3	0.00	0.13	\N	15	81c9f47c	Recargo Pago (3.6%): $0.13 [Absorbido]	Tarjeta	0.0	0.0
10445	144	1	3.000000	1.325512	2026-01-28 17:18:57.295	3	0.00	0.00	\N	15	fb7628ff		Tarjeta	0.0	0.0
10446	144	3	9.000000	3.976536	2026-01-28 17:19:22.152	3	0.00	0.00	\N	15	93e20b5a		Tarjeta	0.0	0.0
10447	145	2	6.000000	2.111560	2026-01-28 17:22:09.055	3	0.00	0.22	\N	15	178017d7	Recargo Pago (3.6%): $0.22 [Absorbido]	Tarjeta	0.0	0.0
10448	90	2	10.000000	1.922180	2026-01-28 17:22:57.774	3	0.00	0.36	\N	15	d70a3605	Recargo Pago (3.6%): $0.36 [Absorbido]	Tarjeta	0.0	0.0
10451	145	1	3.000000	1.055780	2026-01-28 17:23:57.638	3	0.00	0.11	\N	15	d6c212ba	Recargo Pago (3.6%): $0.20 [Absorbido]	Tarjeta	0.0	0.0
10452	89	1	2.500000	0.869714	2026-01-28 17:23:57.638	3	0.00	0.09	\N	15	d6c212ba	Recargo Pago (3.6%): $0.20 [Absorbido]	Tarjeta	0.0	0.0
10453	145	1	3.000000	1.055780	2026-01-28 17:24:53.342	3	0.00	0.11	\N	15	b39c87a0	Recargo Pago (3.6%): $0.11 [Absorbido]	Tarjeta	0.0	0.0
10454	89	1	2.500000	0.869714	2026-01-28 17:25:18.297	3	0.00	0.09	\N	15	1c0de376	Recargo Pago (3.6%): $0.09 [Absorbido]	Tarjeta	0.0	0.0
10455	145	1	3.000000	1.055780	2026-01-28 17:25:39.987	3	0.00	0.11	\N	15	b311c579	Recargo Pago (3.6%): $0.11 [Absorbido]	Tarjeta	0.0	0.0
10456	147	1	3.500000	1.524768	2026-01-28 23:30:13.335717	3	0.00	0.00	\N	15	f828aba1		Transferencia	0.0	0.0
10457	116	1	3.000000	0.931150	2026-01-28 23:32:55.384078	3	0.00	0.00	\N	15	22b332d1		Transferencia	0.0	0.0
10458	144	1	3.000000	1.325512	2026-01-28 17:32:53.423	3	0.00	0.00	\N	15	fee16b53		Transferencia	0.0	0.0
10459	144	1	3.000000	1.325512	2026-01-28 17:33:13.93	3	0.00	0.00	\N	15	ddf044b3		Transferencia	0.0	0.0
10460	116	1	3.000000	0.931150	2026-01-28 17:33:13.93	3	0.00	0.00	\N	15	ddf044b3		Transferencia	0.0	0.0
10461	145	1	3.000000	1.055780	2026-01-28 17:33:34.872	3	0.00	0.00	\N	15	4da667a1		Transferencia	0.0	0.0
10462	89	1	2.500000	0.869714	2026-01-28 17:33:34.872	3	0.00	0.00	\N	15	4da667a1		Transferencia	0.0	0.0
10463	116	17	51.000000	15.829550	2026-01-28 17:35:29.206	3	0.00	0.00	\N	15	830de198		Efectivo	0.0	0.0
10464	89	10	25.000000	8.697140	2026-01-28 17:36:32.143	3	0.00	0.00	\N	15	2a5fbc85		Efectivo	0.0	0.0
10465	147	7	24.500000	10.673376	2026-01-28 17:36:35.525	3	0.00	0.00	\N	15	6f745c3c		Efectivo	0.0	0.0
10466	82	2	10.000000	3.940910	2026-01-28 17:37:01.868	3	0.00	0.00	\N	15	5a4bd915		Efectivo	0.0	0.0
10467	144	14	42.000000	18.557168	2026-01-28 17:37:23.216	3	0.00	0.00	\N	15	a501431c		Efectivo	0.0	0.0
10468	90	4	20.000000	3.844360	2026-01-28 17:39:27.064	3	0.00	0.00	\N	15	c6119804		Efectivo	0.0	0.0
10469	145	11	33.000000	11.613580	2026-01-28 17:41:17.951	3	0.00	0.00	\N	15	2f4eff01		Efectivo	0.0	0.0
10470	80	1	5.000000	1.486881	2026-01-28 23:44:48.202436	3	0.00	0.00	\N	\N	P-17	Venta generada desde Pedido #17. mas picante	Efectivo	0	0
10471	80	10	50.000000	14.868090	2026-01-28 23:48:42.731788	3	0.00	0.00	\N	\N	P-14	Venta generada desde Pedido #14. 	Efectivo	0	0
10472	80	1	7.500000	1.486809	2026-01-28 23:49:14.881574	3	0.00	0.00	\N	\N	P-21	Venta generada desde Pedido #21. Envío sábado 20 	Efectivo	0	0
10473	88	1	8.500000	2.260318	2026-01-28 23:50:05.050596	3	0.00	0.00	\N	\N	P-22	Venta generada desde Pedido #22. 	Efectivo	0	0
10474	88	1	8.500000	2.260318	2026-01-28 23:50:12.872697	3	0.00	0.00	\N	\N	P-23	Venta generada desde Pedido #23. 	Efectivo	0	0
11078	13	1	5.000000	2.060000	2026-01-31 09:10:07.23	10	0.00	0.00	\N	64	2e89abc8		Efectivo	0.0	0.0
11079	12	1	5.000000	2.060000	2026-01-31 09:10:38.477	10	0.00	0.00	\N	13	8ea787a1		Efectivo	0.0	0.0
11080	12	1	5.000000	2.060000	2026-01-31 09:44:45.468	10	0.00	0.00	\N	64	85bb8992		Efectivo	0.0	0.0
11081	78	1	5.000000	0.000000	2026-01-31 09:44:45.468	10	0.00	0.00	\N	64	85bb8992		Efectivo	0.0	0.0
11082	79	1	5.000000	0.000000	2026-01-31 09:44:45.468	10	0.00	0.00	\N	64	85bb8992		Efectivo	0.0	0.0
11083	88	1	6.000000	2.260318	2026-01-31 18:53:44.696792	3	0.00	0.00	\N	\N	P-33	Venta generada desde Pedido #33. 	Efectivo	0	0
11084	82	3	15.000000	5.907909	2026-01-31 18:59:54.34611	3	0.00	0.00	\N	\N	P-34	Venta generada desde Pedido #34. 	Efectivo	0	0
11085	14	7	35.000000	14.420000	2026-01-31 09:44:52.45	10	0.00	0.00	\N	64	ecd4bc6a		Efectivo	0.0	0.0
11086	78	4	20.000000	0.000000	2026-01-31 09:44:52.45	10	0.00	0.00	\N	64	ecd4bc6a		Efectivo	0.0	0.0
11087	13	5	25.000000	10.300000	2026-01-31 09:44:52.45	10	0.00	0.00	\N	64	ecd4bc6a		Efectivo	0.0	0.0
11088	12	7	35.000000	14.420000	2026-01-31 09:44:52.45	10	0.00	0.00	\N	64	ecd4bc6a		Efectivo	0.0	0.0
11089	79	6	30.000000	0.000000	2026-01-31 09:44:52.45	10	0.00	0.00	\N	64	ecd4bc6a		Efectivo	0.0	0.0
11090	153	1	25.000000	1.901696	2026-02-04 16:22:09.016695	29	0.00	0.00	\N	70	593bb989		Transferencia	0.0	0.0
11091	153	1	25.000000	1.901696	2026-02-04 17:01:31.294677	29	0.00	0.00	\N	70	7a422461		Transferencia	0.0	0.0
11092	82	4	20.000000	7.877212	2026-02-04 17:43:36.409447	3	0.00	0.00	\N	\N	P-27	Venta generada desde Pedido #27. 	Efectivo	0	0
11093	153	1	25.000000	1.901696	2026-02-04 18:06:52.901321	29	0.00	0.00	\N	70	c5766bd9		Transferencia	0.0	0.0
11095	128	1	13.000527	3.351569	2026-02-04 22:56:45.922925	26	0.00	8.25	\N	71	c31af216	Recargo Pago (3.6%): $0.45 [Cobrado] | Canal (25.0% + $5): $8.25	Efectivo	100.0	86.999473244
11096	128	1	13.000527	3.351569	2026-02-05 00:48:36.59348	26	0.00	8.25	\N	71	03d4cafa	Recargo Pago (3.6%): $0.45 [Cobrado] | Canal (25.0% + $5): $8.25	Transferencia	0.0	0.0
11097	127	1	10.268837	25.003716	2026-02-05 22:57:59.379376	26	0.00	0.00	38	34	060a0e3f		Tarjeta	0.0	0.0
11098	129	10	128.894440	40.270650	2026-02-05 23:59:41.477101	26	0.00	4.64	\N	79	e3014fc0	Recargo Pago (3.6%): $5.09 [Absorbido]	Transferencia	0.0	0.0
11099	128	1	12.548771	3.927790	2026-02-05 23:59:41.477101	26	0.00	0.45	\N	79	e3014fc0	Recargo Pago (3.6%): $5.09 [Absorbido]	Transferencia	0.0	0.0
11100	129	1	15.389444	4.027065	2026-02-06 00:17:04.690059	26	0.00	0.00	\N	\N	P-38	Venta generada desde Pedido #38. 	Efectivo	0	0
11102	129	5	100.000000	26.823000	2026-02-06 02:19:08.181384	26	0.00	0.00	\N	79	ff0a48df		Transferencia	0.0	0.0
11103	171	1	15.000000	4.044540	2026-02-06 16:23:12.024071	26	0.00	0.54	\N	35	793a87f1	Recargo Pago (3.6%): $0.54 [Absorbido]	Tarjeta	0.0	0.0
11104	103	1	5.600000	3.500000	2026-02-06 11:06:32.784549	13	0.00	0.00	\N	76	462794c2		Link de Pago	0.0	0.0
11105	156	10	20.000000	6.739130	2026-02-06 11:06:32.784549	13	0.00	0.00	\N	76	462794c2		Link de Pago	0.0	0.0
11106	108	1	25.000000	10.000000	2026-02-06 11:07:38.720805	13	0.00	0.00	\N	\N	P-41	Venta generada desde Pedido #41. 	Efectivo	0	0
11107	70	1	3.330000	3.000000	2026-02-06 12:13:57.93999	13	0.00	0.00	\N	\N	P-43	Venta generada desde Pedido #43. 	Efectivo	0	0
11108	44	2	80.000000	30.000000	2026-02-06 12:30:29.085202	13	0.00	0.00	5	6	P-42	Pedido #42. 	Link de Pago	0.0	0
11109	103	3	36.800000	10.500000	2026-02-06 12:37:18.979168	13	0.00	0.00	9	6	P-44	Pedido #44. 	Efectivo	0.0	0
11110	90	1	5.000000	0.961090	2026-02-10 21:50:06.297442	3	0.00	0.00	64	14	P-46	Pedido #46. 	Transferencia	0.0	0
11111	82	1	7.500000	1.969303	2026-02-10 21:50:20.29659	3	0.00	0.00	64	14	P-45	Pedido #45. 	Transferencia	0.0	0
11112	164	1	41.000000	15.039883	2026-02-12 23:02:02.407581	31	0.00	0.00	66	82	P-48	Pedido #48. 	Link de Pago	0.0	0
11114	173	7	44.000000	12.959765	2026-02-12 23:13:34.681	29	12.00	0.00	\N	89	a45c26c7	Dcto: -$12.00 ($12.00)	Transferencia	0.0	0.0
11115	185	2	30.000000	4.011446	2026-02-12 23:43:08.375	29	0.00	0.00	\N	89	af3d774b		Transferencia	0.0	0.0
11116	153	4	100.000000	7.633160	2026-02-13 05:54:07.995086	29	0.00	0.00	\N	89	97956d59		Transferencia	0.0	0.0
11117	186	2	10.000000	4.000000	2024-05-20 00:00:00	\N	0.00	0.00	\N	3	IMP-339cb080	Venta normal (Debe pasar)	Efectivo	0	0
11118	186	1	5.000000	2.000000	2024-05-22 00:00:00	\N	0.00	0.00	\N	\N	IMP-339cb080	Sin SKU pero con nombre (Debe pasar)	Efectivo	0	0
11119	186	1	5.000000	2.000000	2024-05-24 00:00:00	\N	0.00	0.00	\N	\N	IMP-339cb080	Limpieza: Nombre con espacios extra (Debe pasar)	Efectivo	0	0
11120	186	10	50.000000	20.000000	2024-05-21 00:00:00	\N	0.00	0.00	\N	4	IMP-7cae7b0b	Error: Cantidad negativa	Efectivo	0	0
11121	186	10	50.000000	20.000000	2024-05-23 00:00:00	\N	0.00	0.00	\N	\N	IMP-7cae7b0b	Error: Producto no existe	Efectivo	0	0
11122	186	3	15.000000	6.000000	2024-12-31 00:00:00	\N	0.00	0.00	\N	\N	IMP-7cae7b0b	Error: Fecha inexistente	Efectivo	0	0
11123	186	5	25.000000	10.000000	2024-05-21 00:00:00	13	0.00	0.00	\N	4	IMP-6A17FB	Importación IMP-6A17FB. Error: Cantidad negativa	Efectivo	0	0
11124	186	10	50.000000	20.000000	2024-05-23 00:00:00	13	0.00	0.00	\N	\N	IMP-6A17FB	Importación IMP-6A17FB. Error: Producto no existe	Efectivo	0	0
11125	186	3	15.000000	6.000000	2024-10-10 00:00:00	13	0.00	0.00	\N	\N	IMP-6A17FB	Importación IMP-6A17FB. Error: Fecha inexistente	Efectivo	0	0
11126	186	1	5.000000	2.000000	2024-05-21 00:00:00	13	0.00	0.00	\N	4	IMP-C16DB0	Importación IMP-C16DB0. Error: Cantidad negativa	Efectivo	0	0
11127	186	1	5.000000	2.000000	2024-05-23 00:00:00	13	0.00	0.00	\N	\N	IMP-C16DB0	Importación IMP-C16DB0. Error: Producto no existe	Efectivo	0	0
11128	186	1	5.000000	2.000000	2024-10-10 00:00:00	13	0.00	0.00	\N	\N	IMP-C16DB0	Importación IMP-C16DB0. Error: Fecha inexistente	Efectivo	0	0
11129	186	1	5.000000	2.000000	2024-05-20 00:00:00	13	0.00	0.00	\N	3	IMP-C16DB0	Importación IMP-C16DB0. Venta normal (Debe pasar)	Efectivo	0	0
11130	186	1	5.000000	2.000000	2024-05-22 00:00:00	13	0.00	0.00	\N	\N	IMP-C16DB0	Importación IMP-C16DB0. Sin SKU pero con nombre (Debe pasar)	Efectivo	0	0
11131	186	1	5.000000	2.000000	2024-05-24 00:00:00	13	0.00	0.00	\N	\N	IMP-C16DB0	Importación IMP-C16DB0. Limpieza: Nombre con espacios extra (Debe pasar)	Efectivo	0	0
11132	186	1	5.000000	2.000000	2024-05-20 00:00:00	13	0.00	0.00	\N	3	IMP-BF6E2E	Importación IMP-BF6E2E. Venta normal (Debe pasar)	Efectivo	0	0
11133	186	1	5.000000	2.000000	2024-05-22 00:00:00	13	0.00	0.00	\N	\N	IMP-BF6E2E	Importación IMP-BF6E2E. Sin SKU pero con nombre (Debe pasar)	Efectivo	0	0
11134	186	1	5.000000	2.000000	2024-05-24 00:00:00	13	0.00	0.00	\N	\N	IMP-BF6E2E	Importación IMP-BF6E2E. Limpieza: Nombre con espacios extra (Debe pasar)	Efectivo	0	0
11135	186	1	5.000000	2.000000	2024-05-20 00:00:00	13	0.00	0.00	\N	3	IMP-20ADF7	Importación IMP-20ADF7. 	Efectivo	0	0
11136	186	1	5.000000	2.000000	2024-05-22 00:00:00	13	0.00	0.00	\N	\N	IMP-20ADF7	Importación IMP-20ADF7. 	Efectivo	0	0
11137	186	1	5.000000	2.000000	2024-05-24 00:00:00	13	0.00	0.00	\N	\N	IMP-20ADF7	Importación IMP-20ADF7. 	Efectivo	0	0
11138	186	2	10.000000	4.000000	2024-05-20 00:00:00	13	0.00	0.00	\N	3	IMP-F6C238	Importación IMP-F6C238. 	Efectivo	0	0
11139	186	1	5.000000	2.000000	2024-05-22 00:00:00	13	0.00	0.00	\N	\N	IMP-F6C238	Importación IMP-F6C238. 	Efectivo	0	0
11140	186	1	5.000000	2.000000	2024-05-24 00:00:00	13	0.00	0.00	\N	\N	IMP-F6C238	Importación IMP-F6C238. 	Efectivo	0	0
11141	186	2	10.000000	4.000000	2024-05-20 00:00:00	13	0.00	0.00	\N	3	IMP-F17F87	Importación IMP-F17F87. 	Efectivo	0	0
11142	186	1	5.000000	2.000000	2024-05-22 00:00:00	13	0.00	0.00	\N	\N	IMP-F17F87	Importación IMP-F17F87. 	Efectivo	0	0
11143	186	1	5.000000	2.000000	2024-05-24 00:00:00	13	0.00	0.00	\N	\N	IMP-F17F87	Importación IMP-F17F87. 	Efectivo	0	0
11144	186	1	5.000000	2.000000	2024-05-21 00:00:00	13	0.00	0.00	\N	4	IMP-6918A2	Importación IMP-6918A2. 	Efectivo	0	0
11145	186	1	5.000000	2.000000	2024-05-23 00:00:00	13	0.00	0.00	\N	\N	IMP-6918A2	Importación IMP-6918A2. 	Efectivo	0	0
11146	186	1	5.000000	2.000000	2024-12-31 00:00:00	13	0.00	0.00	\N	\N	IMP-6918A2	Importación IMP-6918A2. 	Efectivo	0	0
11147	186	10	50.000000	20.000000	2024-05-21 00:00:00	13	0.00	0.00	\N	4	IMP-F02058	Importación IMP-F02058. 	Efectivo	0	0
11148	186	10	50.000000	20.000000	2024-05-23 00:00:00	13	0.00	0.00	\N	\N	IMP-F02058	Importación IMP-F02058. 	Efectivo	0	0
11149	186	3	15.000000	6.000000	2024-12-31 00:00:00	13	0.00	0.00	\N	\N	IMP-F02058	Importación IMP-F02058. 	Efectivo	0	0
11150	145	1	3.000000	1.055780	2026-02-15 13:11:23.07415	3	0.00	0.00	\N	90	8bb3e17a		Transferencia	0.0	0.0
11151	186	2	10.000000	4.000000	2024-05-20 00:00:00	13	0.00	0.00	\N	3	IMP-0C8272	Batch IMP-0C8272. 	Efectivo	0	0
11152	186	1	5.000000	2.000000	2024-05-22 00:00:00	13	0.00	0.00	\N	\N	IMP-0C8272	Batch IMP-0C8272. 	Efectivo	0	0
11153	186	1	5.000000	2.000000	2024-05-24 00:00:00	13	0.00	0.00	\N	\N	IMP-0C8272	Batch IMP-0C8272. 	Efectivo	0	0
11154	186	2	10.000000	4.000000	2024-05-20 00:00:00	13	0.00	0.00	\N	3	IMP-3B72DF	Importación Masiva IMP-3B72DF	Efectivo	0	0
11155	186	1	5.000000	2.000000	2024-05-22 00:00:00	13	0.00	0.00	\N	\N	IMP-3B72DF	Importación Masiva IMP-3B72DF	Efectivo	0	0
11156	186	1	5.000000	2.000000	2024-05-24 00:00:00	13	0.00	0.00	\N	\N	IMP-3B72DF	Importación Masiva IMP-3B72DF	Efectivo	0	0
11157	186	10	50.000000	20.000000	2026-02-16 00:00:00	13	0.00	0.00	\N	3	IMP-3B72DF	Importación Masiva IMP-3B72DF	Efectivo	0	0
11158	186	2	10.000000	4.000000	2026-02-16 00:00:00	13	0.00	0.00	\N	3	IMP-85A9C2	Importación Masiva IMP-85A9C2	Efectivo	0	0
11159	186	1	5.000000	2.000000	2026-02-16 00:00:00	13	0.00	0.00	\N	\N	IMP-85A9C2	Importación Masiva IMP-85A9C2	Efectivo	0	0
11160	186	3	15.000000	6.000000	2026-02-16 00:00:00	13	0.00	0.00	\N	\N	IMP-85A9C2	Importación Masiva IMP-85A9C2	Efectivo	0	0
11161	186	1	5.000000	2.000000	2026-02-16 00:00:00	13	0.00	0.00	\N	\N	IMP-85A9C2	Importación Masiva IMP-85A9C2	Efectivo	0	0
11162	186	10	50.000000	20.000000	2026-02-16 00:00:00	13	0.00	0.00	\N	3	IMP-85A9C2	Importación Masiva IMP-85A9C2	Efectivo	0	0
11163	186	2	10.000000	4.000000	2026-02-16 00:00:00	13	0.00	0.00	\N	3	IMP-54FAED	Importación Masiva IMP-54FAED	Efectivo	0	0
11164	186	1	5.000000	2.000000	2026-02-16 00:00:00	13	0.00	0.00	\N	\N	IMP-54FAED	Importación Masiva IMP-54FAED	Efectivo	0	0
11165	186	3	15.000000	6.000000	2026-02-16 00:00:00	13	0.00	0.00	\N	\N	IMP-54FAED	Importación Masiva IMP-54FAED	Efectivo	0	0
11166	186	1	5.000000	2.000000	2026-02-16 00:00:00	13	0.00	0.00	\N	\N	IMP-54FAED	Importación Masiva IMP-54FAED	Efectivo	0	0
11167	186	10	50.000000	20.000000	2026-02-16 00:00:00	13	0.00	0.00	\N	3	IMP-54FAED	Importación Masiva IMP-54FAED	Efectivo	0	0
11168	166	1	35.000000	12.739883	2025-07-09 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11169	170	1	25.000000	17.139883	2025-08-23 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11170	163	1	35.000000	15.039883	2025-04-01 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11171	163	1	35.000000	15.039883	2025-04-11 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11172	165	1	35.000000	12.739883	2025-04-11 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11173	158	1	35.000000	0.850000	2025-04-11 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11174	165	1	35.000000	12.739883	2025-04-26 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11175	166	1	35.000000	12.739883	2025-04-26 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11176	160	1	35.000000	15.739883	2025-04-26 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11177	165	1	35.000000	12.739883	2025-04-27 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11178	158	1	35.000000	0.850000	2025-04-28 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11179	161	1	35.000000	15.739883	2025-04-28 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11180	166	1	35.000000	12.739883	2025-04-28 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11181	166	1	35.000000	12.739883	2025-06-23 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11182	165	1	35.000000	12.739883	2025-04-28 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11183	163	1	35.000000	15.039883	2025-05-02 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11184	162	1	35.000000	10.739883	2025-05-02 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11185	161	1	35.000000	15.739883	2025-05-02 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11186	166	1	35.000000	12.739883	2025-05-10 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11187	166	1	35.000000	12.739883	2025-05-16 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11188	162	1	35.000000	10.739883	2025-05-16 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11189	162	1	35.000000	10.739883	2025-06-08 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11190	166	1	35.000000	12.739883	2025-06-09 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11191	161	1	35.000000	15.739883	2025-06-22 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11192	176	1	35.000000	15.739883	2025-06-22 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11193	170	1	25.000000	17.139883	2025-06-22 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11194	165	1	35.000000	12.739883	2025-04-28 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11195	166	1	35.000000	12.739883	2025-06-22 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11196	162	1	35.000000	10.739883	2025-06-23 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11197	179	1	35.000000	10.731006	2025-08-21 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11198	178	1	35.000000	17.139883	2025-06-23 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11199	175	1	34.990000	17.139883	2025-06-24 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11200	175	1	34.990000	17.139883	2025-07-03 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11201	175	1	34.990000	17.139883	2025-07-03 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11202	163	1	35.000000	15.039883	2025-07-03 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11203	166	1	35.000000	12.739883	2025-07-07 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11204	163	1	35.000000	15.039883	2025-07-11 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11205	166	1	35.000000	12.739883	2025-07-12 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11206	158	1	35.000000	0.850000	2025-07-12 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11207	165	1	35.000000	12.739883	2025-07-12 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11208	176	1	35.000000	15.739883	2025-07-12 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11209	165	1	35.000000	12.739883	2025-07-14 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11210	165	1	35.000000	12.739883	2025-07-23 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11211	163	1	35.000000	15.039883	2025-07-26 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11212	165	1	35.000000	12.739883	2025-07-29 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11213	166	1	35.000000	12.739883	2025-07-29 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11214	163	1	35.000000	15.039883	2025-07-30 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11215	177	1	35.000000	14.864883	2025-07-30 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11216	177	1	35.000000	14.864883	2025-07-30 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11217	177	1	35.000000	14.864883	2025-08-11 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11218	176	1	35.000000	15.739883	2025-08-18 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11219	179	1	35.000000	10.731006	2025-08-18 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11220	180	1	35.000000	10.731006	2025-08-17 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11221	165	1	35.000000	12.739883	2025-08-19 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11222	165	1	35.000000	12.739883	2025-08-19 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11223	162	1	35.000000	10.739883	2025-03-26 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11224	180	1	35.000000	10.731006	2025-08-23 00:00:00	31	0.00	0.00	\N	84	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11225	158	1	35.000000	0.850000	2025-03-13 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11226	177	1	35.000000	14.864883	2025-11-05 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11227	165	1	35.000000	12.739883	2025-08-23 00:00:00	31	0.00	0.00	\N	84	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11228	163	1	35.000000	15.039883	2025-08-23 00:00:00	31	0.00	0.00	\N	84	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11229	163	1	35.000000	15.039883	2025-08-23 00:00:00	31	0.00	0.00	\N	84	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11230	163	1	35.000000	15.039883	2025-08-23 00:00:00	31	0.00	0.00	\N	84	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11231	160	1	35.000000	15.739883	2025-08-25 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11232	177	1	35.000000	14.864883	2025-09-03 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11233	166	1	35.000000	12.739883	2025-09-07 00:00:00	31	0.00	0.00	\N	83	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11234	163	1	35.000000	15.039883	2025-08-29 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11235	181	1	35.000000	10.731006	2025-09-13 00:00:00	31	0.00	0.00	\N	84	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11236	177	1	35.000000	14.864883	2025-09-13 00:00:00	31	0.00	0.00	\N	84	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11237	177	1	35.000000	14.864883	2025-09-16 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11238	166	1	35.000000	12.739883	2025-09-14 00:00:00	31	0.00	0.00	\N	85	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11239	176	1	35.000000	15.739883	2025-09-14 00:00:00	31	0.00	0.00	\N	85	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11240	163	1	35.000000	15.039883	2025-09-14 00:00:00	31	0.00	0.00	\N	85	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11241	177	1	35.000000	14.864883	2025-09-25 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11242	180	1	35.000000	10.731006	2025-09-25 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11243	181	1	35.000000	10.731006	2025-09-25 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11244	180	1	35.000000	10.731006	2025-09-28 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11245	177	1	35.000000	14.864883	2025-09-30 00:00:00	31	0.00	0.00	\N	86	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11246	163	1	35.000000	15.039883	2025-10-30 00:00:00	31	0.00	0.00	\N	86	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11247	179	1	35.000000	10.731006	2025-10-20 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11248	165	1	35.000000	12.739883	2025-10-21 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11249	170	1	25.000000	17.139883	2025-10-21 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11250	177	1	35.000000	14.864883	2025-10-27 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11251	163	1	35.000000	15.039883	2025-10-28 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11252	158	1	35.000000	0.850000	2025-10-25 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11253	166	1	35.000000	12.739883	2025-10-31 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11254	170	1	25.000000	17.139883	2025-08-23 00:00:00	31	0.00	0.00	\N	84	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11255	181	1	35.000000	10.731006	2025-12-14 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11256	181	1	35.000000	10.731006	2025-11-13 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11257	164	1	35.000000	15.039883	2025-11-13 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11258	176	1	35.000000	15.739883	2025-11-18 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11259	181	1	35.000000	10.731006	2025-11-18 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11260	176	1	35.000000	15.739883	2025-11-19 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11261	180	1	35.000000	10.731006	2025-11-21 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11262	177	1	35.000000	14.864883	2025-11-22 00:00:00	31	0.00	0.00	\N	84	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11263	170	1	25.000000	17.139883	2025-11-22 00:00:00	31	0.00	0.00	\N	84	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11264	170	1	25.000000	17.139883	2025-11-22 00:00:00	31	0.00	0.00	\N	84	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11265	181	1	35.000000	10.731006	2025-12-10 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11266	179	1	35.000000	10.731006	2025-12-13 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11267	166	1	35.000000	12.739883	2025-12-14 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11268	160	1	35.000000	15.739883	2025-10-31 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11269	169	1	35.000000	5.239883	2025-11-29 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11270	181	1	35.000000	10.731006	2025-12-15 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11271	163	1	35.000000	15.039883	2025-12-15 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11272	167	1	35.000000	5.239883	2025-12-15 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11273	181	1	35.000000	10.731006	2025-12-15 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11274	176	1	35.000000	15.739883	2026-01-04 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11275	180	1	35.000000	10.731006	2026-01-15 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11276	169	1	35.000000	5.239883	2026-01-13 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11277	176	1	35.000000	15.739883	2026-01-30 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11278	180	1	35.000000	10.731006	2026-01-31 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11279	165	1	35.000000	12.739883	2026-01-30 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
11280	177	1	35.000000	14.864883	2026-01-30 00:00:00	31	0.00	0.00	\N	82	IMP-761003	Importación Masiva IMP-761003	Efectivo	0	0
15682	179	1	28.000000	10.731006	2026-02-19 15:02:21.531788	31	7.00	0.00	\N	82	64c7009c	Dcto: -$7.00 (20.0%)	Transferencia	0.0	0.0
15683	184	6	60.000000	9.143190	2026-02-20 04:43:26.301959	29	0.00	0.00	\N	89	c383e26a		Transferencia	0.0	0.0
15684	172	8	40.000000	7.439576	2026-02-20 04:43:26.301959	29	0.00	0.00	\N	89	c383e26a		Transferencia	0.0	0.0
15685	185	6	90.000000	12.034338	2026-02-20 04:43:26.301959	29	0.00	0.00	\N	89	c383e26a		Transferencia	0.0	0.0
15686	173	2	16.000000	3.702790	2026-02-20 04:43:26.301959	29	0.00	0.00	\N	89	c383e26a		Transferencia	0.0	0.0
15687	153	1	25.000000	1.908290	2026-02-20 04:43:26.301959	29	0.00	0.00	\N	89	c383e26a		Transferencia	0.0	0.0
15689	168	1	35.000000	12.739883	2026-02-22 02:21:08.27684	31	0.00	0.00	\N	84	704c0ca3		Transferencia	0.0	0.0
15690	159	1	20.000000	14.039883	2026-02-21 20:22:03.02	31	5.00	0.00	76	84	9d5264aa	Dcto: -$5.00 (20.0%)	Transferencia	0.0	0.0
15691	175	1	20.000000	17.139906	2026-02-22 02:23:44.350885	31	5.00	0.00	77	84	00de0578	Dcto: -$5.00 (20.0%)	Link de Pago	0.0	0.0
15692	12	1	5.000000	1.618600	2026-02-22 14:55:34.662257	10	0.00	0.00	\N	17	dd5a375a		Efectivo	0.0	0.0
15693	12	2	10.000000	3.237200	2026-02-22 08:55:34.324	10	0.00	0.00	\N	17	98e62f88		Efectivo	0.0	0.0
15694	78	1	5.000000	0.000000	2026-02-22 09:11:54.314	10	0.00	0.00	\N	17	0ad51d74		Efectivo	0.0	0.0
15695	12	1	5.000000	1.618600	2026-02-22 09:26:59.674	10	0.00	0.00	\N	17	178edd20		Efectivo	0.0	0.0
15696	174	1	5.000000	0.000000	2026-02-22 09:26:59.674	10	0.00	0.00	\N	17	178edd20		Efectivo	0.0	0.0
15697	13	1	5.000000	2.060000	2026-02-22 09:26:59.674	10	0.00	0.00	\N	17	178edd20		Efectivo	0.0	0.0
15698	78	1	5.000000	0.000000	2026-02-22 09:26:59.674	10	0.00	0.00	\N	17	178edd20		Efectivo	0.0	0.0
15699	78	1	5.000000	0.000000	2026-02-22 09:27:04.556	10	0.00	0.00	\N	17	a95e3583		Efectivo	0.0	0.0
15700	174	2	10.000000	0.000000	2026-02-22 09:38:59.284	10	0.00	0.00	\N	17	d9f282e3		Efectivo	0.0	0.0
15701	78	1	5.000000	0.000000	2026-02-22 09:38:59.284	10	0.00	0.00	\N	17	d9f282e3		Efectivo	0.0	0.0
15702	13	1	5.000000	2.060000	2026-02-22 09:38:59.284	10	0.00	0.00	\N	17	d9f282e3		Efectivo	0.0	0.0
15703	12	1	5.000000	1.618600	2026-02-22 09:38:59.284	10	0.00	0.00	\N	17	d9f282e3		Efectivo	0.0	0.0
15704	12	1	5.000000	1.618600	2026-02-22 10:02:18.09	10	0.00	0.00	\N	17	089fdb8b		Efectivo	0.0	0.0
15705	174	1	5.000000	0.000000	2026-02-22 10:15:44.839	10	0.00	0.00	\N	17	3ba1cc45		Efectivo	0.0	0.0
15706	78	2	10.000000	0.000000	2026-02-22 10:15:44.839	10	0.00	0.00	\N	17	3ba1cc45		Efectivo	0.0	0.0
15707	13	7	35.000000	14.420000	2026-02-22 10:35:37.626	10	0.00	0.00	\N	17	1575af1c		Efectivo	0.0	0.0
15708	14	8	40.000000	4.120000	2026-02-22 10:35:37.626	10	0.00	0.00	\N	17	1575af1c		Efectivo	0.0	0.0
15709	174	2	10.000000	0.000000	2026-02-22 10:35:37.626	10	0.00	0.00	\N	17	1575af1c		Efectivo	0.0	0.0
15710	12	2	10.000000	3.237200	2026-02-22 10:35:37.626	10	0.00	0.00	\N	17	1575af1c		Efectivo	0.0	0.0
15711	174	1	5.000000	0.000000	2026-02-22 10:42:43.429	10	0.00	0.00	\N	17	4bb6522a		Efectivo	0.0	0.0
15712	13	1	5.000000	2.060000	2026-02-22 10:42:43.429	10	0.00	0.00	\N	17	4bb6522a		Efectivo	0.0	0.0
15713	78	1	5.000000	0.000000	2026-02-22 10:59:59.507	10	0.00	0.00	\N	17	917f8350		Efectivo	0.0	0.0
15714	13	1	5.000000	2.060000	2026-02-22 11:08:47.054	10	0.00	0.00	\N	17	dd3052e6		Efectivo	0.0	0.0
15715	13	1	5.000000	2.060000	2026-02-22 11:20:51.775	10	0.00	0.00	\N	17	56b4a8cd		Efectivo	0.0	0.0
15716	14	1	5.000000	0.515000	2026-02-22 11:20:51.775	10	0.00	0.00	\N	17	56b4a8cd		Efectivo	0.0	0.0
15717	174	1	5.000000	0.000000	2026-02-22 11:42:15.482	10	0.00	0.00	\N	17	9b621940		Efectivo	0.0	0.0
15718	14	1	5.000000	0.515000	2026-02-22 11:42:15.482	10	0.00	0.00	\N	17	9b621940		Efectivo	0.0	0.0
15719	12	1	5.000000	1.618600	2026-02-22 11:42:22.251	10	0.00	0.00	\N	17	2476bd3d		Efectivo	0.0	0.0
15720	13	1	5.000000	2.060000	2026-02-22 11:45:16.763	10	0.00	0.00	\N	17	bbfb42e0		Efectivo	0.0	0.0
15721	13	1	5.000000	2.060000	2026-02-22 11:52:15.304	10	0.00	0.00	\N	17	1bac108f		Efectivo	0.0	0.0
15722	78	1	5.000000	0.000000	2026-02-22 11:52:15.304	10	0.00	0.00	\N	17	1bac108f		Efectivo	0.0	0.0
15723	12	1	5.000000	1.618600	2026-02-22 11:52:15.304	10	0.00	0.00	\N	17	1bac108f		Efectivo	0.0	0.0
15724	13	1	5.000000	2.060000	2026-02-22 18:20:18.028077	10	0.00	0.00	\N	17	52a69f72		Efectivo	0.0	0.0
15725	12	2	10.000000	3.237200	2026-02-22 12:33:13.98	10	0.00	0.00	\N	17	e02c2af6		Efectivo	0.0	0.0
15726	174	1	5.000000	0.000000	2026-02-22 12:33:13.98	10	0.00	0.00	\N	17	e02c2af6		Efectivo	0.0	0.0
15727	14	1	5.000000	0.515000	2026-02-22 12:33:13.98	10	0.00	0.00	\N	17	e02c2af6		Efectivo	0.0	0.0
15728	78	1	5.000000	0.000000	2026-02-22 12:33:13.98	10	0.00	0.00	\N	17	e02c2af6		Efectivo	0.0	0.0
15729	14	1	5.000000	0.515000	2026-02-22 12:33:17.018	10	0.00	0.00	\N	17	e1ec7fac		Efectivo	0.0	0.0
15730	167	1	37.000000	5.239883	2026-02-23 14:25:50.784718	31	0.00	0.00	80	82	P-62	Pedido #62. 	Link de Pago	0.0	0
15731	153	2	45.000000	3.816580	2026-02-23 19:41:40.204336	29	5.00	0.00	\N	98	526e5748	Dcto: -$5.00 ($5.00)	Tarjeta	0.0	0.0
15732	191	3	15.000000	1.386579	2026-02-23 19:48:12.452858	29	0.00	0.00	\N	98	fdaa8461		Tarjeta	0.0	0.0
15733	185	3	45.000000	6.017169	2026-02-23 19:48:12.452858	29	0.00	0.00	\N	98	fdaa8461		Tarjeta	0.0	0.0
15734	172	3	15.000000	2.576859	2026-02-23 19:48:12.452858	29	0.00	0.00	\N	98	fdaa8461		Tarjeta	0.0	0.0
15735	173	4	32.000000	7.607236	2026-02-23 19:48:12.452858	29	0.00	0.00	\N	98	fdaa8461		Tarjeta	0.0	0.0
15736	80	1	5.000000	1.476613	2026-02-24 00:29:35.317458	3	0.00	0.00	67	91	P-55	Pedido #55. 	Transferencia	0.0	0
15737	191	3	15.000000	1.386579	2026-02-25 15:58:24.831494	29	0.00	0.00	\N	98	f4e74709		Transferencia	0.0	0.0
15738	185	1	15.000000	2.005723	2026-02-25 16:01:10.454172	29	0.00	0.00	\N	98	ae469795		Transferencia	0.0	0.0
15740	194	1	8.000000	1.409593	2026-02-25 16:37:01.327056	29	0.00	0.00	\N	98	78c26e54		Transferencia	0.0	0.0
15741	195	1	2.000000	0.288333	2026-02-25 16:48:04.709086	29	0.00	0.00	\N	99	12635e29		Transferencia	0.0	0.0
15742	185	11	165.000000	21.863633	2026-02-25 17:57:45.45368	29	0.00	0.00	\N	89	13a619b7		Transferencia	0.0	0.0
15743	191	1	5.000000	0.462193	2026-02-26 15:52:32.302382	29	0.00	0.00	\N	89	e6521341		Efectivo	5.0	0.0
15744	173	1	8.000000	1.901809	2026-02-26 10:20:48.582	29	0.00	0.00	\N	89	6f3c6a43		Efectivo	25.0	0.0
15745	195	1	2.000000	0.288333	2026-02-26 10:20:48.582	29	0.00	0.00	\N	89	6f3c6a43		Efectivo	25.0	0.0
15746	185	1	15.000000	1.987603	2026-02-26 10:20:48.582	29	0.00	0.00	\N	89	6f3c6a43		Efectivo	25.0	0.0
15747	184	1	8.000000	1.523865	2026-02-26 10:20:57.399	29	2.00	0.00	\N	89	432e8bb6	Dcto: -$2.00 ($2.00)	Transferencia	0.0	0.0
15748	191	1	5.000000	0.462193	2026-02-26 10:28:35.359	29	0.00	0.00	\N	89	4a529314		Transferencia	0.0	0.0
15749	185	1	15.000000	1.987603	2026-02-26 10:28:35.359	29	0.00	0.00	\N	89	4a529314		Transferencia	0.0	0.0
15750	172	1	5.000000	0.858953	2026-02-26 10:28:35.359	29	0.00	0.00	\N	89	4a529314		Transferencia	0.0	0.0
15751	198	6	90.000000	15.710574	2026-02-26 17:31:08.080657	32	0.00	0.00	84	100	d3ab07f5		Efectivo	0.0	0.0
15752	199	6	42.000000	7.755150	2026-02-26 11:42:26.404	32	0.00	0.00	84	100	34ebb7d6		Efectivo	0.0	0.0
15753	173	5	40.000000	9.509045	2026-03-03 20:16:27.887319	29	0.00	0.00	\N	89	1124d4f8		Transferencia	0.0	0.0
15754	184	3	30.000000	4.571595	2026-03-03 20:16:27.887319	29	0.00	0.00	\N	89	1124d4f8		Transferencia	0.0	0.0
15755	191	4	20.000000	1.848772	2026-03-03 20:16:27.887319	29	0.00	0.00	\N	89	1124d4f8		Transferencia	0.0	0.0
15756	185	2	30.000000	3.975206	2026-03-03 20:16:27.887319	29	0.00	0.00	\N	89	1124d4f8		Transferencia	0.0	0.0
15760	200	1	42.000000	0.000000	2026-01-15 00:00:00	36	0.00	0.00	\N	\N	IMP-1B456E	Importación Masiva IMP-1B456E	Efectivo	0	0
15761	200	1	42.000000	0.000000	2026-02-15 00:00:00	36	0.00	0.00	\N	\N	IMP-1B456E	Importación Masiva IMP-1B456E	Efectivo	0	0
15762	173	4	26.000000	7.607236	2026-03-06 15:23:11.173918	29	6.00	0.00	\N	66	1dfde29b	Dcto: -$6.00 ($6.00)	Transferencia	0.0	0.0
15763	173	2	12.000000	3.803618	2026-03-06 09:23:11.871	29	4.00	12.00	\N	67	bfb0430c	Dcto: -$4.00 ($4.00) | Canal (0.0% + $12): $12.00	Transferencia	0.0	0.0
15764	185	1	15.000000	1.987603	2026-03-06 15:30:20.022167	29	0.00	0.00	\N	70	816ece2c		Efectivo	15.0	0.0
15765	172	1	5.000000	0.858953	2026-03-06 09:30:21.021	29	0.00	0.00	\N	70	8b4a9df2		Transferencia	0.0	0.0
15766	173	1	8.000000	1.901809	2026-03-06 18:27:15.990028	29	0.00	0.00	\N	70	08d14a96		Transferencia	0.0	0.0
15767	13	1	5.000000	2.060000	2026-03-08 15:10:26.542887	10	0.00	0.00	\N	17	d889eaf3		Efectivo	0.0	0.0
15768	14	2	10.000000	1.030000	2026-03-08 15:10:26.542887	10	0.00	0.00	\N	17	d889eaf3		Efectivo	0.0	0.0
15769	174	1	5.000000	0.000000	2026-03-08 15:10:26.542887	10	0.00	0.00	\N	17	d889eaf3		Efectivo	0.0	0.0
15770	13	1	5.000000	2.060000	2026-03-08 09:34:18.322	10	0.00	0.00	\N	17	1d87b3d7		Efectivo	0.0	0.0
15771	78	1	5.000000	0.000000	2026-03-08 09:34:18.322	10	0.00	0.00	\N	17	1d87b3d7		Efectivo	0.0	0.0
15772	78	2	10.000000	0.000000	2026-03-08 09:52:36.506	10	0.00	0.00	\N	17	b8274960		Efectivo	0.0	0.0
15773	13	1	5.000000	2.060000	2026-03-08 09:52:36.506	10	0.00	0.00	\N	17	b8274960		Efectivo	0.0	0.0
15774	78	1	5.000000	0.000000	2026-03-08 10:19:30.317	10	0.00	0.00	\N	17	58734df6		Efectivo	0.0	0.0
15775	12	1	5.000000	1.618600	2026-03-08 10:19:30.317	10	0.00	0.00	\N	17	58734df6		Efectivo	0.0	0.0
15776	13	1	5.000000	2.060000	2026-03-08 10:25:31.856	10	0.00	0.00	\N	17	e498c409		Efectivo	0.0	0.0
15777	12	1	5.000000	1.618600	2026-03-08 10:25:31.856	10	0.00	0.00	\N	17	e498c409		Efectivo	0.0	0.0
15778	191	3	15.000000	1.386579	2026-03-08 23:07:15.868476	29	0.00	0.00	\N	98	f85eea6c		Transferencia	0.0	0.0
15779	173	5	40.000000	9.214055	2026-03-08 23:07:15.868476	29	0.00	0.00	\N	98	f85eea6c		Transferencia	0.0	0.0
15780	185	3	45.000000	5.962809	2026-03-08 23:07:15.868476	29	0.00	0.00	\N	98	f85eea6c		Transferencia	0.0	0.0
15781	193	2	30.000000	5.290762	2026-03-08 23:07:15.868476	29	0.00	0.00	\N	98	f85eea6c		Transferencia	0.0	0.0
15782	172	2	10.000000	1.717906	2026-03-08 23:07:15.868476	29	0.00	0.00	\N	98	f85eea6c		Transferencia	0.0	0.0
15783	195	3	6.000000	0.864999	2026-03-08 23:07:15.868476	29	0.00	0.00	\N	98	f85eea6c		Transferencia	0.0	0.0
15784	194	1	8.000000	1.409593	2026-03-08 23:07:15.868476	29	0.00	0.00	\N	98	f85eea6c		Transferencia	0.0	0.0
15785	201	1	15.000000	1.690162	2026-03-08 17:07:15.538	29	0.00	0.00	\N	98	bb74cdf4		Transferencia	0.0	0.0
15786	173	1	8.000000	1.842811	2026-03-08 17:07:15.538	29	0.00	0.00	\N	98	bb74cdf4		Transferencia	0.0	0.0
15787	116	1	3.000000	0.913068	2026-03-09 15:29:08.039141	3	0.00	0.00	60	91	P-65	Pedido #65. 	Efectivo	0.0	0
15788	82	1	5.000000	2.054903	2026-03-10 05:15:18.66442	3	0.00	0.00	83	91	P-68	Pedido #68. 	Efectivo	0.0	0
15789	145	2	6.000000	2.111508	2026-03-10 17:57:15.512072	3	0.00	0.00	83	91	P-67	Pedido #67. 	Efectivo	0.0	0
15790	185	1	15.000000	1.987603	2026-03-14 00:20:49.093922	29	0.00	0.00	\N	89	b0e3ec2a		Transferencia	0.0	0.0
15791	193	2	30.000000	5.290762	2026-03-14 00:20:49.093922	29	0.00	0.00	\N	89	b0e3ec2a		Transferencia	0.0	0.0
15792	172	13	65.000000	11.166389	2026-03-14 17:40:41.432735	29	0.00	0.00	\N	89	cb429482		Transferencia	0.0	0.0
15793	191	17	84.297521	7.739369	2026-03-17 03:15:00.450267	29	0.70	0.00	\N	89	6d4982f8	Dcto: -$3.00 ($3.00)	Transferencia	0.0	0.0
15794	194	1	7.933884	1.409593	2026-03-17 03:15:00.450267	29	0.07	0.00	\N	89	6d4982f8	Dcto: -$3.00 ($3.00)	Transferencia	0.0	0.0
15795	185	8	119.008264	15.088384	2026-03-17 03:15:00.450267	29	0.99	0.00	\N	89	6d4982f8	Dcto: -$3.00 ($3.00)	Transferencia	0.0	0.0
15796	172	7	34.710744	5.911829	2026-03-17 03:15:00.450267	29	0.29	0.00	\N	89	6d4982f8	Dcto: -$3.00 ($3.00)	Transferencia	0.0	0.0
15797	153	1	24.793388	1.911829	2026-03-17 03:15:00.450267	29	0.21	0.00	\N	89	6d4982f8	Dcto: -$3.00 ($3.00)	Transferencia	0.0	0.0
15798	195	2	3.966942	0.576666	2026-03-17 03:15:00.450267	29	0.03	0.00	\N	89	6d4982f8	Dcto: -$3.00 ($3.00)	Transferencia	0.0	0.0
15799	173	7	55.537190	12.899677	2026-03-17 03:15:00.450267	29	0.46	0.00	\N	89	6d4982f8	Dcto: -$3.00 ($3.00)	Transferencia	0.0	0.0
15800	193	1	14.876033	2.645381	2026-03-17 03:15:00.450267	29	0.12	0.00	\N	89	6d4982f8	Dcto: -$3.00 ($3.00)	Transferencia	0.0	0.0
15801	201	1	14.876033	1.690162	2026-03-17 03:15:00.450267	29	0.12	0.00	\N	89	6d4982f8	Dcto: -$3.00 ($3.00)	Transferencia	0.0	0.0
15802	201	1	15.000000	1.690162	2026-03-17 03:20:20.173913	29	0.00	0.00	\N	89	d4fb86ab		Transferencia	0.0	0.0
15803	172	1	5.000000	0.844547	2026-03-17 03:20:20.173913	29	0.00	0.00	\N	89	d4fb86ab		Transferencia	0.0	0.0
15804	194	1	8.000000	1.409593	2026-03-17 03:20:20.173913	29	0.00	0.00	\N	89	d4fb86ab		Transferencia	0.0	0.0
15805	185	2	30.000000	3.772096	2026-03-17 03:20:20.173913	29	0.00	0.00	\N	89	d4fb86ab		Transferencia	0.0	0.0
15806	193	1	15.000000	2.645381	2026-03-17 03:26:47.677114	29	0.00	0.00	\N	89	853df007		Transferencia	0.0	0.0
15807	173	1	8.000000	1.842811	2026-03-17 03:26:47.677114	29	0.00	0.00	\N	89	853df007		Transferencia	0.0	0.0
15808	191	1	5.000000	0.453123	2026-03-17 17:22:56.160818	29	0.00	0.00	\N	89	78517759		Transferencia	0.0	0.0
15809	172	1	5.000000	0.844547	2026-03-17 17:22:56.160818	29	0.00	0.00	\N	89	78517759		Transferencia	0.0	0.0
15810	116	1	5.500000	0.913068	2026-03-18 00:52:03.556344	3	0.00	0.00	92	14	P-80	Pedido #80. 	Efectivo	0.0	0
15811	116	1	3.000000	0.913068	2026-03-18 00:52:14.610745	3	0.00	0.00	87	14	P-70	Pedido #70. 	Efectivo	0.0	0
15812	144	1	3.000000	1.354866	2026-03-18 00:52:21.84323	3	0.00	0.00	92	14	P-79	Pedido #79. 	Efectivo	0.0	0
15813	144	1	5.500000	1.354866	2026-03-18 00:52:29.318505	3	0.00	0.00	91	14	P-78	Pedido #78. 	Efectivo	0.0	0
15814	144	1	3.000000	1.354866	2026-03-18 00:52:40.550165	3	0.00	0.00	90	14	P-74	Pedido #74. 	Efectivo	0.0	0
15815	202	1	5.698000	0.628812	2026-03-18 09:53:34.122	26	0.00	3.32	\N	71	ed10c568	Recargo Pago (3.6%): $0.52 [Cobrado] | Canal (25.0% + $5): $8.76	Efectivo	20.0	4.978
15816	203	2	9.324000	0.687988	2026-03-18 09:53:34.122	26	0.00	5.43	\N	71	ed10c568	Recargo Pago (3.6%): $0.52 [Cobrado] | Canal (25.0% + $5): $8.76	Efectivo	20.0	4.978
15817	185	1	15.000000	1.949574	2026-03-18 23:55:55.606051	29	0.00	0.00	\N	89	3bd442f0		Transferencia	0.0	0.0
15818	165	1	36.500000	12.739883	2026-03-21 17:59:41.56452	31	0.00	0.00	93	82	P-81	Pedido #81. 	Transferencia	0.0	0
15819	167	1	39.000000	5.239883	2026-03-21 22:32:57.276018	31	0.00	1.17	70	82	P-57	Pedido #57. 	Link de Pago	0.0	0
15820	177	1	35.000000	14.864883	2026-03-23 18:27:20.326061	31	0.00	0.00	65	82	P-47	Pedido #47. 	Transferencia	0.0	0
15821	168	1	37.000000	12.739883	2026-03-25 13:32:54.926594	31	0.00	0.00	94	82	P-82	Pedido #82. 	Efectivo	0.0	0
15822	200	1	42.000000	0.000000	2026-03-25 15:36:06.83441	36	0.00	0.00	85	101	7e4c3500		Tarjeta	0.0	0.0
15823	212	1	900.000000	0.000000	2026-03-27 00:29:10.059771	37	0.00	0.00	96	102	46dae6af		Link de Pago	0.0	0.0
15824	208	1	120.000000	0.000000	2026-03-27 00:35:53.150528	37	0.00	0.00	96	102	e5f50e5d		Link de Pago	0.0	0.0
15825	211	1	1200.000000	0.000000	2026-03-27 00:37:36.469107	37	0.00	0.00	97	103	98971c4c		Efectivo	0.0	0.0
15826	209	1	300.000000	0.000000	2026-03-27 00:42:42.460676	37	0.00	0.00	98	104	2ff92d25		Transferencia	0.0	0.0
15827	183	1	37.000000	10.731006	2026-03-27 13:20:06.137115	31	0.00	0.00	95	82	P-83	Pedido #83. 	Transferencia	0.0	0
15828	173	3	19.500000	5.528433	2026-03-27 16:49:55.00959	29	4.50	0.00	\N	66	b7fd45e3	Dcto: -$4.50 ($4.50)	Transferencia	0.0	0.0
15829	173	6	48.000000	10.351974	2026-03-27 11:59:29.51	29	0.00	0.00	\N	89	2361b9e6		Transferencia	0.0	0.0
15830	217	1	1500.000000	0.000000	2026-03-27 12:18:41.778	37	0.00	0.00	98	103	e596e774		Tarjeta	0.0	0.0
15831	173	3	18.000000	5.175987	2026-03-27 13:34:08.537	29	6.00	0.00	\N	89	afbbe6c4	Dcto: -$6.00 ($6.00)	Transferencia	0.0	0.0
15832	13	61	305.000000	125.660000	2026-03-27 17:41:12.23	10	0.00	0.00	\N	13	c7202aba		Efectivo	0.0	0.0
15833	14	50	250.000000	25.750000	2026-03-27 17:41:12.23	10	0.00	0.00	\N	13	c7202aba		Efectivo	0.0	0.0
15834	78	37	185.000000	0.000000	2026-03-27 17:41:12.23	10	0.00	0.00	\N	13	c7202aba		Efectivo	0.0	0.0
15835	12	43	215.000000	69.599800	2026-03-27 17:41:12.23	10	0.00	0.00	\N	13	c7202aba		Efectivo	0.0	0.0
15836	79	17	85.000000	0.000000	2026-03-27 17:54:37.916	10	0.00	0.00	\N	13	ede68085		Efectivo	0.0	0.0
15837	218	1	5.180000	1.046853	2026-03-28 12:01:33.579	26	0.00	0.00	\N	80	25f1d640	Recargo Pago (3.6%): $0.18 [Cobrado]	Tarjeta	0.0	0.0
15838	176	1	35.000000	9.564944	2026-03-29 17:39:33.419034	31	0.00	0.00	101	83	P-86	Pedido #86. 	Efectivo	0.0	0
15839	202	1	5.500000	0.628812	2026-03-30 00:46:15.540791	26	0.00	0.00	39	35	9471e9c6		Efectivo	10.0	4.5
15840	181	1	38.000000	7.452171	2026-03-30 19:36:30.617123	31	0.00	0.00	102	82	P-87	Pedido #87. 	Transferencia	0.0	0
15841	183	1	37.000000	10.731006	2026-03-31 20:24:14.829016	31	0.00	0.00	103	82	P-88	Pedido #88. 	Transferencia	0.0	0
15842	165	1	35.000000	12.739883	2026-04-01 20:34:07.741421	31	0.00	1.05	104	83	P-89	Pedido #89. 	Link de Pago	0.0	0
15843	173	5	40.000000	8.626645	2026-04-07 05:07:30.480263	29	0.00	0.00	\N	98	5ef028f9		Transferencia	0.0	0.0
15844	185	4	60.000000	7.798296	2026-04-06 23:07:30.071	29	0.00	0.00	\N	98	bd6bc48a		Transferencia	0.0	0.0
15845	185	1	15.000000	1.949574	2026-04-06 23:09:14.65	29	0.00	0.00	\N	98	db3b53fb		Transferencia	0.0	0.0
15846	195	1	2.000000	0.288333	2026-04-06 23:09:14.65	29	0.00	0.00	\N	98	db3b53fb		Transferencia	0.0	0.0
15847	172	2	10.000000	1.689094	2026-04-06 23:09:14.65	29	0.00	0.00	\N	98	db3b53fb		Transferencia	0.0	0.0
15848	153	3	75.000000	5.735487	2026-04-06 23:09:14.65	29	0.00	0.00	\N	98	db3b53fb		Transferencia	0.0	0.0
15849	191	2	10.000000	0.906246	2026-04-06 23:12:48.126	29	0.00	0.00	\N	89	baeb3e29		Transferencia	0.0	0.0
15850	173	7	50.000000	12.689747	2026-04-06 23:17:13.624	29	6.00	0.00	\N	89	7abcb9c7	Dcto: -$6.00 ($6.00)	Transferencia	0.0	0.0
15851	191	1	5.000000	0.453123	2026-04-06 23:18:01.885	29	0.00	0.00	\N	89	b29fc2c1		Transferencia	0.0	0.0
15852	217	1	1500.000000	0.000000	2026-04-07 18:26:03.783929	37	0.00	0.00	5	102	P-90	Pedido #90. 	Tarjeta	0.0	0
15853	217	1	1500.000000	0.000000	2026-04-07 18:32:14.171928	37	0.00	0.00	97	102	2d543b33		Efectivo	0.0	0.0
\.


--
-- Data for Name: suppliers; Type: TABLE DATA; Schema: public; Owner: emprend_db_y01w_user
--

COPY public.suppliers (supplier_id, user_id, name, contact_name, phone, notes) FROM stdin;
3	13	Super Selectos			
4	13	prueba26			
5	13	Diego			
6	3	super selectos			Creado desde Materia Prima
7	3	diseñarte			Creado desde Materia Prima
8	3	Mercado Urbano			Creado desde Materia Prima
9	4	Walmart			Creado desde Materia Prima
10	4	Súper selectos			Creado desde Materia Prima
11	4	Pricemart			Creado desde Materia Prima
12	4	Diseñarte			Creado desde Materia Prima
13	3	comagui			Creado desde Materia Prima
25	26	Cooperativa Cacaotera Local	\N	\N	\N
26	26	Distribuidora de Aceites Naturales	\N	\N	\N
27	26	Imprenta Eco-Labels	\N	\N	\N
28	26	Super Selectos	\N	\N	\N
37	3	Pao Carpio			Creado desde Materia Prima
40	29	RQuimica		78854682	Creado desde Materia Prima
41	29	Amazon			Creado desde Materia Prima
42	29	Pricesmart			Creado desde Materia Prima
43	29	Mokakao		71905110	Creado desde Materia Prima
44	29	Atilio			Creado desde Materia Prima
45	29	Printmakers			Creado desde Materia Prima
46	26	comagui	288544		Creado desde Materia Prima
47	31	Bolsas Impresas		70514672	Creado desde Materia Prima
48	31	Kay - Yiwu Fansha Glasses Co., Ltd.	Kay		Proveedor de lentes
49	31	Print And Go		72910069	
50	31	Val Melara		79212696	Fotografa
51	29	Variedades Evita			Creado desde Materia Prima
52	32	Finca Varsovia	Moises	78734422	Creado desde Materia Prima
53	32	Finca Varsovia	Moises	78734422	Creado desde Materia Prima
54	32	Amazon Kingrol	https://www.amazon.com/dp/B08YRJLFSP?ref_=ppx_printOD_title_dt_b_fed_asin_title_1_0		Creado desde Materia Prima
55	32	Color Ink	Yanira	70683148	Creado desde Materia Prima
57	3	doña Emerita			Creado desde Materia Prima
58	32	mercado de merliot			Creado desde Materia Prima
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: emprend_db_y01w_user
--

COPY public.users (id, username, password, is_admin, is_blocked, must_change_password, first_login, last_block_change, subscription_end_date, display_name, is_test_user) FROM stdin;
10	Melto	scrypt:32768:8:1$nymdiRDqDFROhmh9$87fbf7fdf8b1638eecd4fd73765c60f3b1b6e5090525491b92fc238dd34568c00beda67d2525a3c4d6fca10a12c31c14cb816b749f0696e7e87d0445b4b8dd43	f	f	f	2025-11-15 21:51:51.422002	\N	\N	Melto	f
4	canelea	scrypt:32768:8:1$aFAO3kmdON6bbdtF$df1a4070c523d67752591d995d44dc078825f79092cbab01ef199820762e431eee17b6173154e3b0b9b16048217ce0428aa401ce6639cce67ba3264e65fa497f	f	f	f	2026-01-02 18:09:54.698062	\N	\N	canelea	f
1	admin	scrypt:32768:8:1$X5GepXndP1QUmUnq$93755993be099948e4a46f50cdaa4dc645d1a620e55215145244980f8748fd2f42276567a0b457201afecb66b82f8806938591161fd6ede1e880288faffb9b0f	t	f	f	2025-11-13 23:03:54.959201	\N	\N	admin	f
19	Popups	scrypt:32768:8:1$PAKIkLyMqxKXOn8e$1534aacd5059ff738c515ef5ffe6f849259efc4ca2638f4cd1024ee504a45a14b3b68d2e1d76dc186ce6c6cc476ee6b7cf260025520595308454230db8da5dcc	f	f	f	2025-12-12 15:22:45.108296	\N	\N	\N	f
21	andresaguilar	scrypt:32768:8:1$K8HUfkkbWZiKHIyD$08f560c703bbf513e1e178569f24dbbd9111c4fed4f51499c7cceb5517b2f3926907a4f90e4036a65419c0a70facdd8ff48fa6197de1e7eec8cd25019e1e67a5	f	f	t	\N	\N	\N	\N	f
34	aleap2000	scrypt:32768:8:1$e78yd8DiZpprtqNZ$fcae5d5f31ec73df394ab6a1bf37cbab6430ab705077777308ce21a01ff1055ad3487e5f094be8e41cfd38b0f12ca2124f62bc5153d265433d0e3f2191bf203e	f	f	f	2026-03-04 02:55:52.939727	\N	2026-07-31	\N	f
13	modelo	scrypt:32768:8:1$WAX8JcX3dozGuRH5$358717fd43b3c45ab2586ef51847cc40f4169172c178f5d344c5bc16e9d699fd840365a07e210abc661a0d4bce32b0e900b1d645679ee76bdeaa98d5d26dce59	f	f	f	2025-11-23 22:49:49.66948	2025-11-23 23:27:33.139883	\N	Modelo	t
29	rapu	scrypt:32768:8:1$xuVLWAyy57B8pxZz$421fdfbd7ac25ecf21558ec4aacbcc71d3e1ccb10aa9974af115ab50a20a47de434469287397be9b2a91c87f7856c7c491620160a1708fbfcd6def1772e2bfaa	f	f	f	2026-01-29 17:58:29.506422	\N	2026-07-31	\N	f
31	Soleo	scrypt:32768:8:1$KxpXLkDrBcHliLuc$6b64b2a4a7b7c6c1690936bd96b46f3e1dded3e9544a7a5e533e1acfc4eb8a5aa59483d21c0199b63fc4de8cfcad5314e40d3cc0a2410cf4c06844a7f0223548	f	f	f	2026-02-04 03:30:58.684723	\N	\N	\N	f
3	piquetacho	scrypt:32768:8:1$RAAownktrKhMv3Lk$8ea6b309be159159395e8e1e055a0f13672dc98e0150d5b08a6ccf9539762e2c4309de65b43c04019063d681fdf44e68b6bd27ca3a61688207dfe0949614bd02	f	f	f	2025-11-18 02:22:26.675031	\N	\N	piquetacho	f
36	Alnovu	scrypt:32768:8:1$0r8Mdm3L1iTRFCpc$da27302c6bfe103cfd154b97459dab3e2d522e5ed76d0c0028eafdf0cac5a17e30e00a48186044dc8ae184d82f29c126c4dc1e14455a67ed3a17aff2ad69bed5	f	f	f	2026-03-05 16:07:32.772863	\N	\N	\N	f
17	Boldervintage	scrypt:32768:8:1$z6BSfkBp2tBv01eH$ac4e932658e2de4010fdf35c993ac492b6f601b360e723ddd27d99fdd2a28d5d840447e4794cea309188ac339b80a5fd7d6451420760c4fe3df5194211728760	f	f	f	2025-12-10 20:25:01.939233	\N	\N	\N	f
32	Samawa	scrypt:32768:8:1$N4FIZkS2QophQTPW$069fa7e0905274fa1f86d23de637e708f2053add1a6402dcd95239fb6d1bc8d368a45bcd1452b1d94a4040efa50041e3e08c86bed9363571cad90d0fce1873f0	f	f	f	2026-02-10 23:56:49.357417	\N	\N	\N	f
26	samawa_prueba	scrypt:32768:8:1$YZZ8rvBjmLeOo5Ir$76300dce692b46e8648332d33ed8b17f489617f4aca0c16a8de39a2d4eaa0c4980d754baf5e5fccc74188a2248108090379eb764aa5b2e72499e9fc0d88aede7	f	f	f	2026-01-22 00:20:17.107306	\N	\N	Emprendedor	t
37	modelo1	scrypt:32768:8:1$RwYAyH9W4dXAk6hW$6a644599fd9040a8a93380a75bc6a6906a10a5bafc78ac4903712135340682e3eda2898b768ca71f6039bbcd5ed0d7aa58eee40e5792566e395e87abdde4fee3	f	f	f	2026-03-26 22:23:31.049687	\N	\N	\N	t
35	prueba	scrypt:32768:8:1$WuOdjSNVe374C9Ik$1a002a137747d2b2631ed5331a45259de1de0e880986dc0a836f6c6cc0b875c0de09b8552d864824c26b518417b0dc77b666ff52eccdc205fa70efd5a18bce85	f	f	f	2026-03-04 02:49:53.621563	\N	2026-07-31	\N	t
38	spoonful_prueba	scrypt:32768:8:1$BmSQS88IhniDsWvz$672fa4f88a2cedd3be0a3cbde4c48c01c10cb1c62ecb6168ce0346821898eea2161f201408e9a7ca90c21be234f57efb6168566be9de3ac3cc97c4a9bbd7ebfa	f	f	t	\N	\N	2026-04-27	\N	t
40	Ohmydough	scrypt:32768:8:1$XtNTRAWQNF88JYN2$0a31a4042f5c7cb56ff0a7b9ed545f0fe7631e0ae536037e31e3df6f63a25512ae9189b9ecb1198de9bc0ea102034fb2651000899afc6f2aa2b3ed462ca9e728	f	f	f	2026-04-20 18:22:09.128465	\N	\N	\N	f
39	empowerme	scrypt:32768:8:1$9fki9JsZZNRIbBTi$d388a9b096156b8687534429f7db9a590c4e9837ffad48546dd19970ad4f9e41f4307cf0730848578a094e62177b234de481fad05994f491aa2fe6b13e916ce7	f	f	f	2026-04-22 23:38:03.33281	\N	\N	\N	f
\.


--
-- Name: categories_category_id_seq; Type: SEQUENCE SET; Schema: public; Owner: emprend_db_y01w_user
--

SELECT pg_catalog.setval('public.categories_category_id_seq', 69, true);


--
-- Name: channels_channel_id_seq; Type: SEQUENCE SET; Schema: public; Owner: emprend_db_y01w_user
--

SELECT pg_catalog.setval('public.channels_channel_id_seq', 108, true);


--
-- Name: clients_client_id_seq; Type: SEQUENCE SET; Schema: public; Owner: emprend_db_y01w_user
--

SELECT pg_catalog.setval('public.clients_client_id_seq', 117, true);


--
-- Name: consignment_stock_id_seq; Type: SEQUENCE SET; Schema: public; Owner: emprend_db_y01w_user
--

SELECT pg_catalog.setval('public.consignment_stock_id_seq', 27, true);


--
-- Name: expense_categories_expense_category_id_seq; Type: SEQUENCE SET; Schema: public; Owner: emprend_db_y01w_user
--

SELECT pg_catalog.setval('public.expense_categories_expense_category_id_seq', 80, true);


--
-- Name: expense_concepts_concept_id_seq; Type: SEQUENCE SET; Schema: public; Owner: emprend_db_y01w_user
--

SELECT pg_catalog.setval('public.expense_concepts_concept_id_seq', 151, true);


--
-- Name: expenses_expense_id_seq; Type: SEQUENCE SET; Schema: public; Owner: emprend_db_y01w_user
--

SELECT pg_catalog.setval('public.expenses_expense_id_seq', 1360, true);


--
-- Name: inventory_losses_loss_id_seq; Type: SEQUENCE SET; Schema: public; Owner: emprend_db_y01w_user
--

SELECT pg_catalog.setval('public.inventory_losses_loss_id_seq', 51, true);


--
-- Name: login_history_id_seq; Type: SEQUENCE SET; Schema: public; Owner: emprend_db_y01w_user
--

SELECT pg_catalog.setval('public.login_history_id_seq', 1, false);


--
-- Name: loss_reasons_reason_id_seq; Type: SEQUENCE SET; Schema: public; Owner: emprend_db_y01w_user
--

SELECT pg_catalog.setval('public.loss_reasons_reason_id_seq', 47, true);


--
-- Name: material_purchases_purchase_id_seq; Type: SEQUENCE SET; Schema: public; Owner: emprend_db_y01w_user
--

SELECT pg_catalog.setval('public.material_purchases_purchase_id_seq', 177, true);


--
-- Name: orders_order_id_seq; Type: SEQUENCE SET; Schema: public; Owner: emprend_db_y01w_user
--

SELECT pg_catalog.setval('public.orders_order_id_seq', 103, true);


--
-- Name: product_materials_product_material_id_seq; Type: SEQUENCE SET; Schema: public; Owner: emprend_db_y01w_user
--

SELECT pg_catalog.setval('public.product_materials_product_material_id_seq', 1120, true);


--
-- Name: products_product_id_seq; Type: SEQUENCE SET; Schema: public; Owner: emprend_db_y01w_user
--

SELECT pg_catalog.setval('public.products_product_id_seq', 226, true);


--
-- Name: raw_materials_material_id_seq; Type: SEQUENCE SET; Schema: public; Owner: emprend_db_y01w_user
--

SELECT pg_catalog.setval('public.raw_materials_material_id_seq', 427, true);


--
-- Name: sales_sale_id_seq; Type: SEQUENCE SET; Schema: public; Owner: emprend_db_y01w_user
--

SELECT pg_catalog.setval('public.sales_sale_id_seq', 15880, true);


--
-- Name: suppliers_supplier_id_seq; Type: SEQUENCE SET; Schema: public; Owner: emprend_db_y01w_user
--

SELECT pg_catalog.setval('public.suppliers_supplier_id_seq', 58, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: emprend_db_y01w_user
--

SELECT pg_catalog.setval('public.users_id_seq', 40, true);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (category_id);


--
-- Name: channels channels_pkey; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.channels
    ADD CONSTRAINT channels_pkey PRIMARY KEY (channel_id);


--
-- Name: clients clients_pkey; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.clients
    ADD CONSTRAINT clients_pkey PRIMARY KEY (client_id);


--
-- Name: consignment_stock consignment_stock_pkey; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.consignment_stock
    ADD CONSTRAINT consignment_stock_pkey PRIMARY KEY (id);


--
-- Name: consignment_stock consignment_stock_user_id_product_id_channel_id_key; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.consignment_stock
    ADD CONSTRAINT consignment_stock_user_id_product_id_channel_id_key UNIQUE (user_id, product_id, channel_id);


--
-- Name: expense_categories expense_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.expense_categories
    ADD CONSTRAINT expense_categories_pkey PRIMARY KEY (expense_category_id);


--
-- Name: expense_concepts expense_concepts_pkey; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.expense_concepts
    ADD CONSTRAINT expense_concepts_pkey PRIMARY KEY (concept_id);


--
-- Name: expenses expenses_pkey; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_pkey PRIMARY KEY (expense_id);


--
-- Name: inventory_losses inventory_losses_pkey; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.inventory_losses
    ADD CONSTRAINT inventory_losses_pkey PRIMARY KEY (loss_id);


--
-- Name: login_history login_history_pkey; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.login_history
    ADD CONSTRAINT login_history_pkey PRIMARY KEY (id);


--
-- Name: loss_reasons loss_reasons_pkey; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.loss_reasons
    ADD CONSTRAINT loss_reasons_pkey PRIMARY KEY (reason_id);


--
-- Name: material_purchases material_purchases_pkey; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.material_purchases
    ADD CONSTRAINT material_purchases_pkey PRIMARY KEY (purchase_id);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (order_id);


--
-- Name: product_materials product_materials_pkey; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.product_materials
    ADD CONSTRAINT product_materials_pkey PRIMARY KEY (product_material_id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (product_id);


--
-- Name: raw_materials raw_materials_pkey; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.raw_materials
    ADD CONSTRAINT raw_materials_pkey PRIMARY KEY (material_id);


--
-- Name: sales sales_pkey; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_pkey PRIMARY KEY (sale_id);


--
-- Name: suppliers suppliers_pkey; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_pkey PRIMARY KEY (supplier_id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- Name: categories categories_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: channels channels_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.channels
    ADD CONSTRAINT channels_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: clients clients_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.clients
    ADD CONSTRAINT clients_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: consignment_stock consignment_stock_channel_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.consignment_stock
    ADD CONSTRAINT consignment_stock_channel_id_fkey FOREIGN KEY (channel_id) REFERENCES public.channels(channel_id) ON DELETE CASCADE;


--
-- Name: consignment_stock consignment_stock_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.consignment_stock
    ADD CONSTRAINT consignment_stock_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id) ON DELETE CASCADE;


--
-- Name: expense_categories expense_categories_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.expense_categories
    ADD CONSTRAINT expense_categories_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: expense_concepts expense_concepts_expense_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.expense_concepts
    ADD CONSTRAINT expense_concepts_expense_category_id_fkey FOREIGN KEY (expense_category_id) REFERENCES public.expense_categories(expense_category_id) ON DELETE CASCADE;


--
-- Name: expense_concepts expense_concepts_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.expense_concepts
    ADD CONSTRAINT expense_concepts_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: expenses expenses_expense_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_expense_category_id_fkey FOREIGN KEY (expense_category_id) REFERENCES public.expense_categories(expense_category_id) ON DELETE SET NULL;


--
-- Name: expenses expenses_expense_concept_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_expense_concept_id_fkey FOREIGN KEY (expense_concept_id) REFERENCES public.expense_concepts(concept_id) ON DELETE SET NULL;


--
-- Name: expenses expenses_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: inventory_losses inventory_losses_reason_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.inventory_losses
    ADD CONSTRAINT inventory_losses_reason_id_fkey FOREIGN KEY (reason_id) REFERENCES public.loss_reasons(reason_id);


--
-- Name: inventory_losses inventory_losses_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.inventory_losses
    ADD CONSTRAINT inventory_losses_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: login_history login_history_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.login_history
    ADD CONSTRAINT login_history_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: loss_reasons loss_reasons_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.loss_reasons
    ADD CONSTRAINT loss_reasons_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: material_purchases material_purchases_material_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.material_purchases
    ADD CONSTRAINT material_purchases_material_id_fkey FOREIGN KEY (material_id) REFERENCES public.raw_materials(material_id) ON DELETE RESTRICT;


--
-- Name: material_purchases material_purchases_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.material_purchases
    ADD CONSTRAINT material_purchases_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.suppliers(supplier_id) ON DELETE SET NULL;


--
-- Name: material_purchases material_purchases_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.material_purchases
    ADD CONSTRAINT material_purchases_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: orders orders_channel_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_channel_id_fkey FOREIGN KEY (channel_id) REFERENCES public.channels(channel_id);


--
-- Name: orders orders_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(client_id);


--
-- Name: orders orders_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: product_materials product_materials_material_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.product_materials
    ADD CONSTRAINT product_materials_material_id_fkey FOREIGN KEY (material_id) REFERENCES public.raw_materials(material_id) ON DELETE CASCADE;


--
-- Name: product_materials product_materials_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.product_materials
    ADD CONSTRAINT product_materials_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id) ON DELETE CASCADE;


--
-- Name: product_materials product_materials_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.product_materials
    ADD CONSTRAINT product_materials_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: products products_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(category_id) ON DELETE SET NULL;


--
-- Name: products products_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: raw_materials raw_materials_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.raw_materials
    ADD CONSTRAINT raw_materials_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.suppliers(supplier_id) ON DELETE SET NULL;


--
-- Name: raw_materials raw_materials_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.raw_materials
    ADD CONSTRAINT raw_materials_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: sales sales_channel_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_channel_id_fkey FOREIGN KEY (channel_id) REFERENCES public.channels(channel_id);


--
-- Name: sales sales_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.clients(client_id);


--
-- Name: sales sales_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(product_id) ON DELETE SET NULL;


--
-- Name: sales sales_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: suppliers suppliers_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: emprend_db_y01w_user
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: DEFAULT PRIVILEGES FOR SEQUENCES; Type: DEFAULT ACL; Schema: -; Owner: postgres
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres GRANT ALL ON SEQUENCES TO emprend_db_y01w_user;


--
-- Name: DEFAULT PRIVILEGES FOR TYPES; Type: DEFAULT ACL; Schema: -; Owner: postgres
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres GRANT ALL ON TYPES TO emprend_db_y01w_user;


--
-- Name: DEFAULT PRIVILEGES FOR FUNCTIONS; Type: DEFAULT ACL; Schema: -; Owner: postgres
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres GRANT ALL ON FUNCTIONS TO emprend_db_y01w_user;


--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: -; Owner: postgres
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres GRANT ALL ON TABLES TO emprend_db_y01w_user;


--
-- PostgreSQL database dump complete
--

\unrestrict 8a5oS7aSKxaPA60EBw5JJB2DxfCDt4Nqg6FgJBYbJ6SdW41ZsjVuzMq97n0B0DU

