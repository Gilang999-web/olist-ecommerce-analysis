-- ==============================================================================
-- PROJECT: Olist E-Commerce Data Analytics
-- FILE: 01_create_tables_mysql.sql
-- DESCRIPTION: Relational Data Model (Star Schema) DDL Definition for MySQL 8.0+
-- AUTHOR: Gilang Anugrah
-- ==============================================================================

CREATE DATABASE IF NOT EXISTS olist_ecommerce
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE olist_ecommerce;

-- ==============================================================================
-- 1. DIMENSION TABLES (Tabel Dimensi - Entitas & Konteks)
-- ==============================================================================

-- 1.1 Tabel Dimensi Geolocation (Titik Koordinat Referensi)
CREATE TABLE IF NOT EXISTS dim_geolocation (
    geolocation_zip_code_prefix VARCHAR(10) PRIMARY KEY,
    geolocation_lat NUMERIC(10, 6) NOT NULL,
    geolocation_lng NUMERIC(10, 6) NOT NULL,
    geolocation_city VARCHAR(100) NOT NULL,
    geolocation_state VARCHAR(2) NOT NULL,
    geolocation_region VARCHAR(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 1.2 Tabel Dimensi Pelanggan (Customers)
CREATE TABLE IF NOT EXISTS dim_customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50) NOT NULL,
    customer_zip_code_prefix VARCHAR(10) NOT NULL,
    customer_city VARCHAR(100) NOT NULL,
    customer_state VARCHAR(2) NOT NULL,
    customer_region VARCHAR(50) NOT NULL,
    customer_order_count INT DEFAULT 1,
    customer_type VARCHAR(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 1.3 Tabel Dimensi Penjual / Toko Mitra (Sellers)
CREATE TABLE IF NOT EXISTS dim_sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_zip_code_prefix VARCHAR(10) NOT NULL,
    seller_city VARCHAR(100) NOT NULL,
    seller_state VARCHAR(2) NOT NULL,
    seller_region VARCHAR(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 1.4 Tabel Dimensi Katalog Produk (Products)
CREATE TABLE IF NOT EXISTS dim_products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_category_name_english VARCHAR(100) NOT NULL,
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT DEFAULT 0,
    product_weight_g NUMERIC(10, 2),
    product_length_cm NUMERIC(10, 2),
    product_height_cm NUMERIC(10, 2),
    product_width_cm NUMERIC(10, 2),
    product_weight_kg NUMERIC(10, 2),
    product_volume_cm3 NUMERIC(12, 2),
    size_category VARCHAR(50) NOT NULL,
    has_photos SMALLINT DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ==============================================================================
-- 2. FACT & TRANSACTION TABLES (Tabel Fakta - Transaksi & Ukuran Finansial)
-- ==============================================================================

-- 2.1 Tabel Fakta Transaksi Pesanan (Orders)
CREATE TABLE IF NOT EXISTS fact_orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50) NOT NULL,
    order_status VARCHAR(50) NOT NULL,
    order_purchase_timestamp DATETIME NOT NULL,
    order_approved_at DATETIME NULL,
    order_delivered_carrier_date DATETIME NULL,
    order_delivered_customer_date DATETIME NULL,
    order_estimated_delivery_date DATETIME NOT NULL,
    delivery_days NUMERIC(10, 2) NULL,
    estimated_days NUMERIC(10, 2) NOT NULL,
    delay_days NUMERIC(10, 2) NULL,
    is_delayed SMALLINT NULL,
    order_purchase_year INT NOT NULL,
    order_purchase_month INT NOT NULL,
    order_purchase_month_name VARCHAR(20) NOT NULL,
    order_purchase_year_month VARCHAR(7) NOT NULL,
    order_purchase_day_name VARCHAR(20) NOT NULL,
    order_purchase_hour INT NOT NULL,
    order_purchase_time_of_day VARCHAR(20) NOT NULL,
    INDEX idx_orders_customer_id (customer_id),
    INDEX idx_orders_purchase_date (order_purchase_timestamp),
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES dim_customers(customer_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2.2 Tabel Fakta Detail Barang Pesanan (Order Items)
CREATE TABLE IF NOT EXISTS fact_order_items (
    order_id VARCHAR(50) NOT NULL,
    order_item_id INT NOT NULL,
    product_id VARCHAR(50) NOT NULL,
    seller_id VARCHAR(50) NOT NULL,
    shipping_limit_date DATETIME NOT NULL,
    price NUMERIC(10, 2) NOT NULL,
    freight_value NUMERIC(10, 2) NOT NULL,
    total_item_value NUMERIC(10, 2) NOT NULL,
    freight_ratio NUMERIC(10, 4) NOT NULL,
    price_tier VARCHAR(50) NOT NULL,
    total_order_items INT NOT NULL,
    is_multi_item SMALLINT NOT NULL,
    is_multi_seller SMALLINT NOT NULL,
    PRIMARY KEY (order_id, order_item_id),
    INDEX idx_items_product_id (product_id),
    INDEX idx_items_seller_id (seller_id),
    CONSTRAINT fk_items_order FOREIGN KEY (order_id) REFERENCES fact_orders(order_id),
    CONSTRAINT fk_items_product FOREIGN KEY (product_id) REFERENCES dim_products(product_id),
    CONSTRAINT fk_items_seller FOREIGN KEY (seller_id) REFERENCES dim_sellers(seller_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2.3 Tabel Fakta Pembayaran Pesanan (Order Payments)
CREATE TABLE IF NOT EXISTS fact_order_payments (
    order_id VARCHAR(50) NOT NULL,
    payment_sequential INT NOT NULL,
    payment_type VARCHAR(50) NOT NULL,
    payment_installments INT NOT NULL DEFAULT 1,
    payment_value NUMERIC(10, 2) NOT NULL,
    is_installment SMALLINT NOT NULL,
    installment_tier VARCHAR(50) NOT NULL,
    is_split_payment SMALLINT NOT NULL,
    PRIMARY KEY (order_id, payment_sequential),
    INDEX idx_payments_order_id (order_id),
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES fact_orders(order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2.4 Tabel Dimensi / Fakta Ulasan Pelanggan (Order Reviews - 1-to-1 dengan Orders)
CREATE TABLE IF NOT EXISTS dim_order_reviews (
    review_id VARCHAR(50) NOT NULL,
    order_id VARCHAR(50) PRIMARY KEY,
    review_score INT NOT NULL,
    review_comment_title VARCHAR(255) NULL,
    review_comment_message TEXT NULL,
    review_creation_date DATETIME NOT NULL,
    review_answer_timestamp DATETIME NOT NULL,
    survey_response_days NUMERIC(10, 2) NOT NULL,
    review_sentiment VARCHAR(50) NOT NULL,
    has_comment SMALLINT NOT NULL,
    INDEX idx_reviews_order_id (order_id),
    CONSTRAINT fk_reviews_order FOREIGN KEY (order_id) REFERENCES fact_orders(order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
