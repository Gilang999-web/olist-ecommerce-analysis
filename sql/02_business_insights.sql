-- ==============================================================================
-- PROJECT: Olist E-Commerce Data Analytics
-- FILE: 02_business_insights.sql
-- DESCRIPTION: Advanced Analytical SQL Queries Answering Core Business Questions
-- AUTHOR: Gilang Anugrah
-- ==============================================================================

-- ==============================================================================
-- PERTANYAAN BISNIS 1: PERFORMA PENJUALAN & TREN PERTUMBUHAN OMSET
-- ==============================================================================

-- 1.1 Tren Pendapatan Bulanan & Persentase Pertumbuhan (Month-over-Month / MoM Growth)
WITH monthly_sales AS (
    SELECT 
        o.order_purchase_year_month AS sales_month,
        COUNT(DISTINCT o.order_id) AS total_orders,
        ROUND(SUM(i.total_item_value), 2) AS total_revenue,
        ROUND(AVG(i.total_item_value), 2) AS avg_item_value,
        ROUND(SUM(i.total_item_value) / COUNT(DISTINCT o.order_id), 2) AS average_order_value
    FROM fact_orders o
    INNER JOIN fact_order_items i ON o.order_id = i.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY o.order_purchase_year_month
)
SELECT 
    sales_month,
    total_orders,
    total_revenue,
    average_order_value,
    -- Menghitung revenue bulan sebelumnya menggunakan Window Function LAG
    LAG(total_revenue, 1) OVER (ORDER BY sales_month) AS prev_month_revenue,
    -- Menghitung MoM Growth %
    ROUND(
        (total_revenue - LAG(total_revenue, 1) OVER (ORDER BY sales_month)) 
        / LAG(total_revenue, 1) OVER (ORDER BY sales_month) * 100, 
        2
    ) AS mom_revenue_growth_pct
FROM monthly_sales
ORDER BY sales_month;

-- 1.2 Top 10 Kategori Produk dengan Omset Tertinggi
SELECT 
    p.product_category_name_english AS product_category,
    COUNT(i.order_item_id) AS total_items_sold,
    ROUND(SUM(i.price), 2) AS total_product_revenue,
    ROUND(SUM(i.freight_value), 2) AS total_freight_revenue,
    ROUND(SUM(i.total_item_value), 2) AS total_gross_revenue,
    ROUND(SUM(i.total_item_value) * 100.0 / SUM(SUM(i.total_item_value)) OVER(), 2) AS revenue_share_pct
FROM fact_order_items i
INNER JOIN dim_products p ON i.product_id = p.product_id
INNER JOIN fact_orders o ON i.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.product_category_name_english
ORDER BY total_gross_revenue DESC
LIMIT 10;


-- ==============================================================================
-- PERTANYAAN BISNIS 2: EFISIENSI LOGISTIK & DAMPAK KETERLAMBATAN TERHADAP ULASAN
-- ==============================================================================

-- 2.1 Performa SLA & Tingkat Keterlambatan Pengiriman per Region Pembeli
SELECT 
    c.customer_region,
    COUNT(o.order_id) AS total_delivered_orders,
    ROUND(AVG(o.delivery_days), 2) AS avg_actual_delivery_days,
    ROUND(AVG(o.estimated_days), 2) AS avg_estimated_delivery_days,
    SUM(CASE WHEN o.is_delayed = 1 THEN 1 ELSE 0 END) AS delayed_orders_count,
    ROUND(SUM(CASE WHEN o.is_delayed = 1 THEN 1.0 ELSE 0.0 END) / COUNT(o.order_id) * 100, 2) AS late_delivery_rate_pct,
    ROUND(AVG(r.review_score), 2) AS avg_csat_review_score
FROM fact_orders o
INNER JOIN dim_customers c ON o.customer_id = c.customer_id
LEFT JOIN dim_order_reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_region
ORDER BY late_delivery_rate_pct DESC;

-- 2.2 Dampak Keterlambatan (Delay Range) terhadap Skor Rating Pelanggan
SELECT 
    CASE 
        WHEN o.delay_days <= 0 THEN 'Tepat Waktu / Lebih Cepat'
        WHEN o.delay_days > 0 AND o.delay_days <= 3 THEN 'Terlambat 1 - 3 Hari'
        WHEN o.delay_days > 3 AND o.delay_days <= 7 THEN 'Terlambat 4 - 7 Hari'
        ELSE 'Terlambat > 7 Hari (Kritis)'
    END AS delay_category,
    COUNT(o.order_id) AS total_orders,
    ROUND(AVG(r.review_score), 2) AS avg_review_score,
    ROUND(SUM(CASE WHEN r.review_score = 1 THEN 1.0 ELSE 0.0 END) / COUNT(o.order_id) * 100, 2) AS pct_1_star_reviews,
    ROUND(SUM(CASE WHEN r.review_score = 5 THEN 1.0 ELSE 0.0 END) / COUNT(o.order_id) * 100, 2) AS pct_5_star_reviews
FROM fact_orders o
INNER JOIN dim_order_reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
GROUP BY 
    CASE 
        WHEN o.delay_days <= 0 THEN 'Tepat Waktu / Lebih Cepat'
        WHEN o.delay_days > 0 AND o.delay_days <= 3 THEN 'Terlambat 1 - 3 Hari'
        WHEN o.delay_days > 3 AND o.delay_days <= 7 THEN 'Terlambat 4 - 7 Hari'
        ELSE 'Terlambat > 7 Hari (Kritis)'
    END
ORDER BY avg_review_score DESC;


-- ==============================================================================
-- PERTANYAAN BISNIS 3: KETIMPANGAN GEOGRAFIS PASOKAN & BEBAN ONGKOS KIRIM
-- ==============================================================================

-- 3.1 Matriks Arus Pengiriman Antar-Wilayah (Seller Region -> Customer Region)
SELECT 
    s.seller_region,
    c.customer_region,
    COUNT(i.order_id) AS total_items_shipped,
    ROUND(AVG(i.freight_value), 2) AS avg_freight_cost,
    ROUND(AVG(i.freight_ratio * 100), 2) AS avg_freight_burden_pct,
    ROUND(AVG(o.delivery_days), 2) AS avg_delivery_days
FROM fact_order_items i
INNER JOIN fact_orders o ON i.order_id = o.order_id
INNER JOIN dim_sellers s ON i.seller_id = s.seller_id
INNER JOIN dim_customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY s.seller_region, c.customer_region
ORDER BY total_items_shipped DESC;


-- ==============================================================================
-- PERTANYAAN BISNIS 4: RETENSI PELANGGAN & PERILAKU PEMBELI BERULANG
-- ==============================================================================

-- 4.1 Perbandingan Nilai Pembeli Berulang (Repeat Buyers) vs Pembeli 1 Kali
SELECT 
    c.customer_type,
    COUNT(DISTINCT c.customer_unique_id) AS total_unique_customers,
    COUNT(DISTINCT o.order_id) AS total_orders_placed,
    ROUND(SUM(i.total_item_value), 2) AS total_revenue_contribution,
    ROUND(SUM(i.total_item_value) * 100.0 / SUM(SUM(i.total_item_value)) OVER(), 2) AS revenue_share_pct,
    ROUND(SUM(i.total_item_value) / COUNT(DISTINCT o.order_id), 2) AS average_order_value
FROM dim_customers c
INNER JOIN fact_orders o ON c.customer_id = o.customer_id
INNER JOIN fact_order_items i ON o.order_id = i.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_type;

-- 4.2 Analisis Ukuran Keranjang Belanja (Basket Size Distribution)
SELECT 
    CASE 
        WHEN i.total_order_items = 1 THEN '1 Barang (Single Item)'
        WHEN i.total_order_items BETWEEN 2 AND 3 THEN '2 - 3 Barang'
        WHEN i.total_order_items BETWEEN 4 AND 6 THEN '4 - 6 Barang'
        ELSE '> 6 Barang (Bulk Purchase)'
    END AS basket_size_category,
    COUNT(DISTINCT i.order_id) AS total_orders,
    ROUND(COUNT(DISTINCT i.order_id) * 100.0 / (SELECT COUNT(DISTINCT order_id) FROM fact_order_items), 2) AS order_percentage,
    ROUND(SUM(i.total_item_value), 2) AS total_revenue_generated,
    ROUND(AVG(i.total_item_value), 2) AS avg_item_spending
FROM fact_order_items i
GROUP BY 
    CASE 
        WHEN i.total_order_items = 1 THEN '1 Barang (Single Item)'
        WHEN i.total_order_items BETWEEN 2 AND 3 THEN '2 - 3 Barang'
        WHEN i.total_order_items BETWEEN 4 AND 6 THEN '4 - 6 Barang'
        ELSE '> 6 Barang (Bulk Purchase)'
    END
ORDER BY total_orders DESC;


-- ==============================================================================
-- PERTANYAAN BISNIS 5: PREFERENSI PEMBAYARAN & DINAMIKA CICILAN BARANG MAHAL
-- ==============================================================================

-- 5.1 Pangsa Pasar Metode Pembayaran & Rata-rata Nilai Transaksi (Ticket Size)
SELECT 
    p.payment_type,
    COUNT(p.order_id) AS total_transactions,
    ROUND(COUNT(p.order_id) * 100.0 / SUM(COUNT(p.order_id)) OVER(), 2) AS transaction_share_pct,
    ROUND(SUM(p.payment_value), 2) AS total_payment_value,
    ROUND(SUM(p.payment_value) * 100.0 / SUM(SUM(p.payment_value)) OVER(), 2) AS value_share_pct,
    ROUND(AVG(p.payment_value), 2) AS avg_ticket_size,
    ROUND(AVG(p.payment_installments), 1) AS avg_installments
FROM fact_order_payments p
GROUP BY p.payment_type
ORDER BY total_payment_value DESC;

-- 5.2 Hubungan antara Tier Harga Produk dengan Perilaku Cicilan Pembayaran
SELECT 
    i.price_tier,
    p.installment_tier,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(AVG(p.payment_value), 2) AS avg_order_payment,
    ROUND(AVG(r.review_score), 2) AS avg_csat_score
FROM fact_order_items i
INNER JOIN fact_orders o ON i.order_id = o.order_id
INNER JOIN fact_order_payments p ON o.order_id = p.order_id
LEFT JOIN dim_order_reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
GROUP BY i.price_tier, p.installment_tier
ORDER BY 
    CASE i.price_tier
        WHEN 'Budget (<50)' THEN 1
        WHEN 'Mid-range (50-150)' THEN 2
        WHEN 'Premium (150-500)' THEN 3
        WHEN 'Luxury (>500)' THEN 4
    END,
    total_orders DESC;

