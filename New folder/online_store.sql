-- Script untuk membuat database online_store
-- Jalankan di pgAdmin Query Tool pada database online_store
-- Dibuat ulang dan diperbaiki pada 30 Mei 2025

-- Atur zona waktu ke WIB (Asia/Jakarta)
SET TIME ZONE 'Asia/Jakarta';

-- Hapus tabel jika sudah ada untuk mencegah konflik
DROP TABLE IF EXISTS public.detailpengiriman CASCADE;
DROP TABLE IF EXISTS public.detail_pesanan CASCADE;
DROP TABLE IF EXISTS public.pengiriman CASCADE;
DROP TABLE IF EXISTS public.pembayaran CASCADE;
DROP TABLE IF EXISTS public.pesanan CASCADE;
DROP TABLE IF EXISTS public.alamat_pengguna CASCADE;
DROP TABLE IF EXISTS public.produk CASCADE;
DROP TABLE IF EXISTS public.kategori CASCADE;
DROP TABLE IF EXISTS public.pengguna CASCADE;

-- Tabel: pengguna
CREATE TABLE public.pengguna (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    email character varying(255) NOT NULL,
    password character varying(255) NOT NULL,
    phone character varying(20),
    is_seller boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone
);

ALTER TABLE public.pengguna OWNER TO postgres;

CREATE SEQUENCE public.pengguna_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.pengguna_id_seq OWNER TO postgres;
ALTER SEQUENCE public.pengguna_id_seq OWNED BY public.pengguna.id;

ALTER TABLE ONLY public.pengguna ALTER COLUMN id SET DEFAULT nextval('public.pengguna_id_seq'::regclass);

-- Tabel: alamat_pengguna
CREATE TABLE public.alamat_pengguna (
    id integer NOT NULL,
    user_id integer,
    full_name character varying(255) NOT NULL,
    phone character varying(20) NOT NULL,
    address_line1 character varying(255) NOT NULL,
    address_line2 character varying(255),
    city character varying(100) NOT NULL,
    province character varying(100) NOT NULL,
    postal_code character varying(20) NOT NULL,
    country character varying(100) NOT NULL,
    is_default boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone
);

ALTER TABLE public.alamat_pengguna OWNER TO postgres;

CREATE SEQUENCE public.alamat_pengguna_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.alamat_pengguna_id_seq OWNER TO postgres;
ALTER SEQUENCE public.alamat_pengguna_id_seq OWNED BY public.alamat_pengguna.id;

ALTER TABLE ONLY public.alamat_pengguna ALTER COLUMN id SET DEFAULT nextval('public.alamat_pengguna_id_seq'::regclass);

-- Tabel: kategori
CREATE TABLE public.kategori (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    image character varying(255),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone
);

ALTER TABLE public.kategori OWNER TO postgres;

CREATE SEQUENCE public.kategori_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.kategori_id_seq OWNER TO postgres;
ALTER SEQUENCE public.kategori_id_seq OWNED BY public.kategori.id;

ALTER TABLE ONLY public.kategori ALTER COLUMN id SET DEFAULT nextval('public.kategori_id_seq'::regclass);

-- Tabel: produk
CREATE TABLE public.produk (
    id integer NOT NULL,
    name character varying(255) NOT NULL,
    description text,
    price numeric(15,2) NOT NULL,
    category_id integer,
    user_id integer,
    stock integer DEFAULT 0,
    is_featured boolean DEFAULT false,
    image character varying(255),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone
);

ALTER TABLE public.produk OWNER TO postgres;

CREATE SEQUENCE public.produk_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.produk_id_seq OWNER TO postgres;
ALTER SEQUENCE public.produk_id_seq OWNED BY public.produk.id;

ALTER TABLE ONLY public.produk ALTER COLUMN id SET DEFAULT nextval('public.produk_id_seq'::regclass);

-- Tabel: pesanan
CREATE TABLE public.pesanan (
    id integer NOT NULL,
    user_id integer,
    address_id integer,
    subtotal numeric(15,2) NOT NULL,
    shipping_cost numeric(15,2) NOT NULL,
    tax numeric(15,2) NOT NULL,
    total numeric(15,2) NOT NULL,
    payment_id integer,
    status character varying(50) DEFAULT 'pending'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone
);

ALTER TABLE public.pesanan OWNER TO postgres;

CREATE SEQUENCE public.pesanan_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.pesanan_id_seq OWNER TO postgres;
ALTER SEQUENCE public.pesanan_id_seq OWNED BY public.pesanan.id;

ALTER TABLE ONLY public.pesanan ALTER COLUMN id SET DEFAULT nextval('public.pesanan_id_seq'::regclass);

-- Tabel: detail_pesanan
CREATE TABLE public.detail_pesanan (
    id integer NOT NULL,
    order_id integer,
    product_id integer,
    quantity integer NOT NULL,
    price numeric(15,2) NOT NULL,
    subtotal numeric(15,2) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE public.detail_pesanan OWNER TO postgres;

CREATE SEQUENCE public.detail_pesanan_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.detail_pesanan_id_seq OWNER TO postgres;
ALTER SEQUENCE public.detail_pesanan_id_seq OWNED BY public.detail_pesanan.id;

ALTER TABLE ONLY public.detail_pesanan ALTER COLUMN id SET DEFAULT nextval('public.detail_pesanan_id_seq'::regclass);

-- Tabel: pembayaran
CREATE TABLE public.pembayaran (
    id integer NOT NULL,
    order_id integer,
    payment_method character varying(50) NOT NULL,
    amount numeric(15,2) NOT NULL,
    status character varying(50) DEFAULT 'pending'::character varying,
    payment_date timestamp without time zone,
    card_last_four character varying(4),
    card_exp_date character varying(7),
    transaction_id character varying(255),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone
);

ALTER TABLE public.pembayaran OWNER TO postgres;

CREATE SEQUENCE public.pembayaran_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.pembayaran_id_seq OWNER TO postgres;
ALTER SEQUENCE public.pembayaran_id_seq OWNED BY public.pembayaran.id;

ALTER TABLE ONLY public.pembayaran ALTER COLUMN id SET DEFAULT nextval('public.pembayaran_id_seq'::regclass);

-- Tabel: pengiriman
CREATE TABLE public.pengiriman (
    id integer NOT NULL,
    order_id integer,
    tracking_number character varying(100),
    carrier character varying(100) NOT NULL,
    status character varying(50) DEFAULT 'processing'::character varying,
    shipped_at timestamp without time zone,
    delivered_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone
);

ALTER TABLE public.pengiriman OWNER TO postgres;

CREATE SEQUENCE public.pengiriman_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.pengiriman_id_seq OWNER TO postgres;
ALTER SEQUENCE public.pengiriman_id_seq OWNED BY public.pengiriman.id;

ALTER TABLE ONLY public.pengiriman ALTER COLUMN id SET DEFAULT nextval('public.pengiriman_id_seq'::regclass);

-- Tabel: detailpengiriman
CREATE TABLE public.detailpengiriman (
    id integer NOT NULL,
    shipping_id integer,
    status character varying(50) NOT NULL,
    location character varying(255),
    description text,
    "timestamp" timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE public.detailpengiriman OWNER TO postgres;

CREATE SEQUENCE public.detailpengiriman_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.detailpengiriman_id_seq OWNER TO postgres;
ALTER SEQUENCE public.detailpengiriman_id_seq OWNED BY public.detailpengiriman.id;

ALTER TABLE ONLY public.detailpengiriman ALTER COLUMN id SET DEFAULT nextval('public.detailpengiriman_id_seq'::regclass);

-- Insert Data ke Tabel kategori
INSERT INTO public.kategori (id, name, description, image, created_at, updated_at) VALUES
(1, 'Electronics', 'Electronic devices and gadgets', NULL, '2025-05-17 10:10:59.687019', NULL),
(2, 'Fashion', 'Clothing, shoes, and accessories', NULL, '2025-05-17 10:10:59.687019', NULL),
(3, 'Home & Living', 'Furniture, decor, and home appliances', NULL, '2025-05-17 10:10:59.687019', NULL),
(4, 'Sports', 'Sports equipment and activewear', NULL, '2025-05-17 10:10:59.687019', NULL);

SELECT pg_catalog.setval('public.kategori_id_seq', 4, true);

-- Insert Data ke Tabel pengguna
INSERT INTO public.pengguna (id, name, email, password, phone, is_seller, created_at, updated_at) VALUES
(1, 'Oktavian Febrianto', 'febri@gmail.com', 'febri123', '081234567890', true, '2025-05-17 11:03:30.123791', NULL),
(2, 'Dina Lestari', 'dina@gmail.com.com', 'dina123', '082345678901', true, '2025-05-17 11:03:30.123791', NULL),
(3, 'Budi Santoso', 'budi@gmail.com', 'abc12345', '083456789012', true, '2025-05-17 11:03:30.123791', NULL),
(4, 'Siti Nurhaliza', 'siti@gmail.com', 'siti123', '081345678912', false, '2025-05-17 11:03:30.123791', NULL),
(5, 'Andre Wijaya', 'andre@gmail.com', 'pass1234', '081298765432', false, '2025-05-17 11:03:30.123791', NULL),
(6, 'Rina Kartika', 'rina@gmail.com', 'qwerty', '082198761234', false, '2025-05-17 11:03:30.123791', NULL),
(7, 'Yusuf Alamsyah', 'yusuf@gmail.com', '12345678', '081234123456', true, '2025-05-17 11:03:30.123791', NULL),
(8, 'Nina Sari', 'nina@gmail.com', 'secretpass', '083456789101', false, '2025-05-17 11:03:30.123791', NULL),
(9, 'Rahmat Hidayat', 'rahmat@gmail.com', 'rahmat2023', '081233344455', false, '2025-05-17 11:03:30.123791', NULL),
(10, 'Intan Permata', 'intan@gmail.com', 'intanpass', '082211223344', true, '2025-05-17 11:03:30.123791', NULL),
(11, 'f', 'febriduasatu@gmail.com', '$2y$12$eeFYc4atfWXg33Cqlpa/h.8pUblG79Y4DindFn0c5TCFn6u57dUFO', '081357642730', true, '2025-05-18 12:56:58.975498', NULL),
(12, 'Pradipta Ega', 'pradipta@gmail.com', '$2y$12$.1EjbLVFAXTHCXWGw2ruT.h31bABNaJUDmiYXajOZP.DMVhBc8soC', NULL, true, '2025-05-18 14:04:25.268247', NULL),
(13, 'Oktavian Febrianto', 'okta@gmail.com', '$2y$12$mV2D.Ueu5DsEladvU1flfOsTtiU2lqXLiuMcJg0jbBUBqZ0XWOTNq', '081357642730', true, '2025-05-20 08:11:34.749626', NULL),
(14, 'Arya', 'arya@gmail.com', '$2y$12$rhuOezyQ4UP1lMfIZgmbwOgn1qG2j91DiJf0jVPpKk9HxMQY.JJmq', '081357642730', true, '2025-05-21 17:06:41.041283', NULL),
(15, 'Pradipta', 'pradipta1@gmail.com', '$2y$12$qGoHHtTG.CFVAtrWGgH76OgsdjaAA6C1.6JO.wh2wF6xCMybSkPXa', '813576427309', true, '2025-05-22 12:39:22.209439', NULL),
(16, 'Pradipta', 'pradipta3@gmail.com', '$2y$12$dX2hjoruzrItPkmu77nJaeXjm//M0TCkdlOf0sYmb/vghsERxFrX6', '081357642730', true, '2025-05-22 14:12:59.554535', NULL),
(17, 'Oktavian Febrianto', 'oktavianf@it.student.pens.ac.id', '$2y$12$HtSghIfhfvE4SOTsTM079OUzRsCKXgpxtiLrxtIBwLLYCJZUXt5AG', '081357642730', true, '2025-05-26 23:14:52.372613', NULL);

SELECT pg_catalog.setval('public.pengguna_id_seq', 17, true);

-- Insert Data ke Tabel produk
INSERT INTO public.produk (id, name, description, price, category_id, user_id, stock, is_featured, image, created_at, updated_at) VALUES
(11, 'Wireless Headphones', 'High-quality wireless headphones with noise cancellation technology.', 1500000.00, 1, 1, 50, true, 'img/watch.jpg', '2025-05-17 11:03:37.175989', NULL),
(12, 'Casual T-Shirt', 'Comfortable cotton t-shirt for everyday wear.', 249000.00, 2, 1, 100, true, 'img/tshirt.jpg', '2025-05-17 11:03:37.175989', NULL),
(13, 'Smart Watch', 'Fitness tracker and smartwatch with heart rate monitoring.', 899000.00, 1, 2, 75, true, 'img/watch.jpg', '2025-05-17 11:03:37.175989', NULL),
(14, 'Coffee Maker', 'Automatic coffee maker for home and office use.', 750000.00, 3, 2, 40, true, 'img/coffeemaker.jpg', '2025-05-17 11:03:37.175989', NULL),
(15, 'Running Shoes', 'Lightweight shoes for sports and daily activities.', 499000.00, 4, 1, 80, false, 'img/shoes.jpg', '2025-05-17 11:03:37.175989', NULL),
(16, 'Bluetooth Speaker', 'Portable Bluetooth speaker with deep bass.', 599000.00, 1, 3, 60, false, 'img/speaker.jpg', '2025-05-17 11:03:37.175989', NULL),
(17, 'Backpack', 'Durable backpack suitable for travel or school.', 329000.00, 2, 2, 30, false, 'img/backpack.jpg', '2025-05-17 11:03:37.175989', NULL),
(18, 'Desk Lamp', 'LED desk lamp with adjustable brightness.', 199000.00, 3, 3, 25, false, 'img/lamp.jpg', '2025-05-17 11:03:37.175989', NULL),
(19, 'Basketball', 'Official size basketball made of premium rubber.', 219000.00, 4, 1, 45, false, 'img/basketball.jpg', '2025-05-17 11:03:37.175989', NULL),
(20, 'Sunglasses', 'UV protection sunglasses with modern design.', 159000.00, 2, 3, 70, false, 'img/sunglasses.jpg', '2025-05-17 11:03:37.175989', NULL),
(21, 'Swallow', 'swallow', 90000.00, 3, 15, 90, true, 'img/coffemaker.jpg', '2025-05-22 15:27:53.055567', NULL),
(22, 'Swallow', 'swallow', 90000.00, 3, 16, 90, true, 'img/coffemaker.jpg', '2025-05-22 15:28:23.393073', NULL);

SELECT pg_catalog.setval('public.produk_id_seq', 22, true);

-- Tambahkan Primary Key dan Unique Constraints
ALTER TABLE ONLY public.pengguna
    ADD CONSTRAINT pengguna_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.pengguna
    ADD CONSTRAINT pengguna_email_key UNIQUE (email);

ALTER TABLE ONLY public.alamat_pengguna
    ADD CONSTRAINT alamat_pengguna_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.kategori
    ADD CONSTRAINT kategori_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.produk
    ADD CONSTRAINT produk_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.pesanan
    ADD CONSTRAINT pesanan_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.detail_pesanan
    ADD CONSTRAINT detail_pesanan_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.pembayaran
    ADD CONSTRAINT pembayaran_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.pengiriman
    ADD CONSTRAINT pengiriman_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.detailpengiriman
    ADD CONSTRAINT detailpengiriman_pkey PRIMARY KEY (id);

-- Tambahkan Foreign Key Constraints
ALTER TABLE ONLY public.alamat_pengguna
    ADD CONSTRAINT alamat_pengguna_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.pengguna(id) ON DELETE CASCADE;

ALTER TABLE ONLY public.produk
    ADD CONSTRAINT produk_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.kategori(id);

ALTER TABLE ONLY public.produk
    ADD CONSTRAINT produk_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.pengguna(id) ON DELETE CASCADE;

ALTER TABLE ONLY public.pesanan
    ADD CONSTRAINT pesanan_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.pengguna(id) ON DELETE SET NULL;

ALTER TABLE ONLY public.pesanan
    ADD CONSTRAINT pesanan_address_id_fkey FOREIGN KEY (address_id) REFERENCES public.alamat_pengguna(id) ON DELETE SET NULL;

ALTER TABLE ONLY public.detail_pesanan
    ADD CONSTRAINT detail_pesanan_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.pesanan(id) ON DELETE CASCADE;

ALTER TABLE ONLY public.detail_pesanan
    ADD CONSTRAINT detail_pesanan_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.produk(id) ON DELETE SET NULL;

ALTER TABLE ONLY public.pembayaran
    ADD CONSTRAINT pembayaran_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.pesanan(id) ON DELETE CASCADE;

ALTER TABLE ONLY public.pengiriman
    ADD CONSTRAINT pengiriman_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.pesanan(id) ON DELETE CASCADE;

ALTER TABLE ONLY public.detailpengiriman
    ADD CONSTRAINT detailpengiriman_shipping_id_fkey FOREIGN KEY (shipping_id) REFERENCES public.pengiriman(id) ON DELETE CASCADE;