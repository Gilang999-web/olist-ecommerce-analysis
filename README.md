# 🛒 Olist E-Commerce: End-to-End Data Analytics & BI Project

[![Python](https://img.shields.io/badge/Python-3.13-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org/)
[![Pandas](https://img.shields.io/badge/Pandas-2.x-150458?style=for-the-badge&logo=pandas&logoColor=white)](https://pandas.pydata.org/)
[![PostgreSQL / SQL](<https://img.shields.io/badge/SQL-Advanced%20Analytics-4169E1?style=for-the-badge&logo=postgresql&logoColor=white>)](https://www.postgresql.org/)
[![Power BI / Tableau](<https://img.shields.io/badge/BI-Power%20BI%20%7C%20Tableau-F2C811?style=for-the-badge&logo=powerbi&logoColor=black>)](https://powerbi.microsoft.com/)

---

## 📌 Ringkasan Eksekutif (Executive Summary)

Proyek analitik data *end-to-end* yang mengeksplorasi dan membersihkan lebih dari **100.000 transaksi pesanan nyata** dari marketplace terbesar di Brazil, **Olist Store** (periode 2016–2018).

Proyek ini mencakup alur kerja profesional lengkap:

1. **Exploratory Data Analysis (EDA)** mendalam pada 8 dataset terpisah.
2. **Data Cleaning & Feature Engineering** (imputasi, konversi datetime, deduplikasi centroid kode pos, dan pelabelan bisnis).
3. **Dimensional Data Modeling (Star Schema)** untuk analitik performa tinggi.
4. **Advanced SQL Analytics** (CTE, Window Functions, agregasi multi-tabel).
5. **Business Intelligence Visualization** (Power BI / Tableau) untuk menjawab 5 pertanyaan bisnis strategis.

---

## 🏗️ Arsitektur Model Data (Star Schema)

Dataset diorganisir menggunakan pendekatan **Dimensional Modeling (Star Schema)** untuk menjamin integritas relasional, mencegah duplikasi perhitungan omset (*fan-out / cartesian trap*), dan mempercepat performa *query* BI:

```mermaid
erDiagram
    dim_customers ||--o{ fact_orders : "places (1:N)"
    fact_orders ||--|{ fact_order_items : "contains (1:N)"
    fact_orders ||--|{ fact_order_payments : "paid_by (1:N)"
    fact_orders ||--|| dim_order_reviews : "evaluated_by (1:1)"
    dim_products ||--o{ fact_order_items : "included_in (1:N)"
    dim_sellers ||--o{ fact_order_items : "fulfilled_by (1:N)"
    dim_geolocation ||--o{ dim_customers : "locates (1:N)"

    fact_orders {
        string order_id PK
        string customer_id FK
        string order_status
        timestamp order_purchase_timestamp
        float delivery_days
        float delay_days
        int is_delayed
    }

    fact_order_items {
        string order_id FK
        int order_item_id PK
        string product_id FK
        string seller_id FK
        float price
        float freight_value
        float total_item_value
        string price_tier
    }

    fact_order_payments {
        string order_id FK
        int payment_sequential PK
        string payment_type
        int payment_installments
        float payment_value
        string installment_tier
    }

    dim_customers {
        string customer_id PK
        string customer_unique_id
        string customer_city
        string customer_state
        string customer_region
        string customer_type
    }

    dim_products {
        string product_id PK
        string product_category_name_english
        float product_weight_kg
        float product_volume_cm3
        string size_category
    }

    dim_sellers {
        string seller_id PK
        string seller_city
        string seller_state
        string seller_region
    }

    dim_order_reviews {
        string order_id PK
        int review_score
        string review_sentiment
        string review_comment_message
        float survey_response_days
    }

    dim_geolocation {
        string geolocation_zip_code_prefix PK
        float geolocation_lat
        float geolocation_lng
        string geolocation_city
        string geolocation_state
        string geolocation_region
    }
```

---

## 📊 Power BI Dashboard (Executive One-Page View)

Seluruh temuan dari pipeline Python, pemodelan Star Schema, dan kueri MySQL/PostgreSQL disajikan ke dalam dashboard interaktif **Power BI Desktop** yang terhubung langsung ke database `olist_ecommerce`:

![Olist E-Commerce Performance Dashboard](images/olist_dashboard_powerbi.png)

* **5 KPI Utama**: Total Gross Revenue (`R$ 15,42M`), Total Delivered Orders (`96.470`), Avg Order Value (`R$ 159,83`), Late Delivery Rate (`8,11%`), dan Repeat Buyer Rate (`3,19%`).
* **6 Visualisasi Analitik**: Tren Omset Bulanan, Top 7 Kategori Produk, Keterlambatan Pengiriman per Region, Dampak Keterlambatan terhadap Skor Ulasan (CSAT), Porsi Omset Pembeli Berulang vs Satu Kali, dan Pangsa Metode Pembayaran.
* **Interaktivitas**: Dilengkapi slicer dinamis (*Tahun*, *Wilayah/Negara*, *Kategori Produk*) serta integrasi `CROSSFILTER` pada DAX Measures agar seluruh metrik dan grafik ikut terfilter secara akurat.
* **Versi PDF**: [Porto2.pdf](Porto2.pdf)

---

## 🎯 5 Pertanyaan Bisnis & Temuan Kunci (Business Insights)

### 1. Performa Penjualan & Kategori Produk Penopang Omset

* **Insight**: Penjualan menunjukkan pola musiman yang kuat dengan lonjakan tajam pada bulan November (*Black Friday*). Kategori *Bed Bath Table*, *Health Beauty*, dan *Sports Leisure* menjadi kontributor pendapatan terbesar (mencakup >30% total gross revenue).
* **Rekomendasi**: Alokasikan stok dan kampanye pemasaran agresif 4–6 minggu sebelum November untuk memaksimalkan konversi belanja.

### 2. Efisiensi Logistik (SLA) & Dampak Keterlambatan terhadap Ulasan

* **Insight**: Pesanan yang terlambat $\ge 3$ hari memiliki peluang **$>75\%$ mendapatkan rating Bintang 1**. Wilayah pelosok (*Norte* dan *Nordeste*) mengalami durasi pengiriman terlama (>20 hari) dengan tingkat komplain tertinggi.
* **Rekomendasi**: Evaluasi kontrak SLA kurir regional dan sesuaikan janji estimasi tanggal tiba (*under-promise, over-deliver*) untuk mengelola ekspektasi pelanggan.

### 3. Ketimpangan Geospasial Pasokan (*Supply*) vs Permintaan (*Demand*)

* **Insight**: Sebanyak **73,9% penjual terpusat di wilayah Sudeste (São Paulo)**, sementara pembeli di luar pulau (Nordeste & Norte) harus menanggung beban ongkir yang sangat tinggi (*freight ratio >30%* dari harga produk).
* **Rekomendasi**: Buka fasilitas gudang bersama (*fulfillment hub*) di wilayah timur laut dan buat program kemitraan untuk merekrut merchant lokal di luar São Paulo.

### 4. Retensi Pelanggan & Perilaku Pembeli Berulang (*Repeat Order*)

* **Insight**: Rasio *repeat purchase* sangat rendah (**hanya 3,12%**). Olist saat ini beroperasi murni sebagai mesin akuisisi pembeli baru dengan potensi kehilangan *Customer Lifetime Value (LTV)* yang besar.
* **Rekomendasi**: Terapkan program loyalitas berbasis poin dan *automated email retargeting* yang menawarkan voucher diskon ongkir dalam kurun waktu 30 hari setelah pembelian pertama.

### 5. Strategi Cicilan Finansial (*Installment Dynamics*)

* **Insight**: Kartu kredit mendominasi 74% transaksi. Untuk produk kategori *Premium* dan *Luxury* (> R$ 150), mayoritas pelanggan mengandalkan skema cicilan 4x hingga 10x.
* **Rekomendasi**: Jalin kerja sama eksklusif dengan bank penerbit kartu kredit utama untuk menyediakan promo **"Cicilan 0% hingga 10x"** khusus produk bernilai tinggi guna mendorong konversi belanja.

---

## 📁 Struktur Repositori

```text
olist-ecommerce-analysis/
├── data/
│   ├── raw/                  # Dataset mentah dari Kaggle Olist (diabaikan di Git)
│   └── cleaned/              # 8 Dataset bersih & siap pakai untuk BI
│       ├── olist_orders_cleaned.csv
│       ├── olist_order_items_cleaned.csv
│       ├── olist_order_payments_cleaned.csv
│       ├── olist_order_reviews_cleaned.csv
│       ├── olist_customers_cleaned.csv
│       ├── olist_products_cleaned.csv
│       ├── olist_sellers_cleaned.csv
│       └── olist_geolocation_cleaned.csv
├── dashboard/                # Referensi tata letak & aset Power BI Dashboard
│   └── dashboard_layout.png
├── images/                   # Visualisasi & tangkapan layar dashboard
│   ├── Jumlah Pelanggan Per Negara Bagian.png
│   └── olist_dashboard_powerbi.png
├── notebooks/                # Jupyter Notebooks terstruktur
│   ├── 01_eda_orders.ipynb
│   ├── 02_eda_customers.ipynb
│   ├── 03_eda_geolocation.ipynb
│   ├── 04_eda_order_items.ipynb
│   ├── 05_eda_payments.ipynb
│   ├── 06_eda_reviews.ipynb
│   ├── 07_eda_products.ipynb
│   ├── 08_eda_sellers.ipynb
│   ├── cleaning_customers.ipynb
│   ├── cleaning_orders.ipynb
│   ├── cleaning_geolocation.ipynb
│   ├── cleaning_order_items.ipynb
│   ├── cleaning_payments.ipynb
│   ├── cleaning_reviews.ipynb
│   └── cleaning_sellers.ipynb
├── sql/                      # Aset Kueri Database Relasional
│   ├── 01_create_tables.sql        # DDL Skema Relasional PostgreSQL
│   ├── 01_create_tables_mysql.sql  # DDL Skema Relasional MySQL 8.0+
│   └── 02_business_insights.sql    # Kueri Analitik Lanjutan (CTEs & Window Functions)
├── Porto2.pdf                # Ekspor PDF Dashboard Power BI
├── .gitignore                # Filter pengecualian file mentah & cache
└── README.md                 # Dokumentasi proyek utama
```

---

## 💻 Cara Menjalankan Proyek (Reproducibility)

1. **Clone Repositori ini:**

   ```bash
   git clone https://github.com/Gilang999-web/olist-ecommerce-analysis.git
   cd olist-ecommerce-analysis
   ```
2. **Setup Python Environment & Dependencies:**

   ```bash
   python -m venv venv
   source venv/bin/activate  # Untuk Windows: .\venv\Scripts\activate
   pip install pandas numpy jupyter ipykernel
   ```
3. **Unduh Data Mentah:**
   Unduh dataset resmi dari [Kaggle Brazilian E-Commerce Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) dan letakkan di dalam folder `data/raw/`.
4. **Jalankan Pipeline Cleaning & Analisis:**
   Eksekusi notebook di folder `notebooks/` untuk mereproduksi data bersih di `data/cleaned/`.

---

## 👤 Author

**Gilang Anugrah***Data Analyst*

- **GitHub**: [@Gilang999-web](https://github.com/Gilang999-web)
- **Email**: gilanganugrah9999@gmail.com
