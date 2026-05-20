# Sociolla Product Pipeline

> Project data engineering end-to-end mulai dari ekstraksi data REST API hingga dashboard Power BI yang mencakup analisis inventory dan brand performance untuk Sociolla. Dalam project ini saya menggunakan Python dengan membangun pipeline dengan mengekstrak data API, memproses JSON menjadi database terstruktur di PostgreSQL, kemudian menggunakan dbt untuk mentransformasikan data menjadi model fact dan dimension untuk kebutuhan analisis. Tahap terakhir adalah membuat dashboard bisnis interaktif menggunakan Power BI guna mengidentifikasi key insights serta memberikan solusi bisnis.

---

## Tech Stack

- Docker and Airflow for orchestration
- Python for data preprocessing
- PostgreSQL as the data warehouse
- dbt for transformation (staging > intermediate > marts)
- Power BI for dashboards
---

## Pipeline Flow

### 1. Extract & Load (Airflow)
- Melakukan request ke **Sociolla REST API** untuk mengambil data produk, SKU, dan kategori
- Data di load ke **PostgreSQL** sebagai raw data (`raw.sociolla_products`)
- Airflow DAG dijadwalkan secara mingguan untuk menjaga data tetap up to date

### 2. Transform (dbt)

#### Staging Layer

 `stg_products`  
 `stg_products_combinations`  
|`stg_products_categories`

#### Intermediate Layer

 `int_product_inventory`  
 `int_product_category`  
|`int_product_base`
|`int_brand_base`
|`bridge_product_category`

#### Marts Layer

`dim_product`
`dim_brand`
`dim_category`
`dim_sku` 
`dim_date`
`fact_product_snapshot` 
`fact_sku_snapshot` 


## Pipeline Overview

![Aiflow Orchestrarion](assets/airflow.png)

---

### 3. Visualisasi (Power BI)

#### Inventory Analysis Dashboard
- **KPI Cards**: Avg Stock per SKU, Low Stock SKU, Out of Stock SKU, Product Expired, Avg Rating
- **Availability Status** : Donut chart: in_stock / low_stock / out_of_stock
- **% OOS by Category** : Horizontal bar chart kategori dengan stok habis tertinggi
- **Days to Expire vs Stock** : Scatter plot untuk BPOM expiry tracker
- **Product Expiry Table** : Detail produk mendekati expired beserta brand dan hari tersisa
- **Filter**: Brand & Category

#### Brand Performance Dashboard
- **KPI Cards**: Total Product, Total Brand, Total Review, Avg Rating
- **Rating Breakdown**: Effectiveness, Packaging, Texture, Value for Money
- **Top 10 Brands by Repurchase Score** : Bar chart
- **Top 10 Categories by Repurchase Score** : Bar chart
- **Price vs Repurchase Rate (%)** : Scatter plot korelasi harga dan loyalitas
- **Total Product by Brand Country** : Treemap distribusi produk per negara brand
- **Filter**: Brand & Category
---

## Key Insights

- **486 produk** aktif dari **126 brand** dengan **449K+ total review**
- **Avg Rating 4.71** : produk Sociolla mendapat rating tinggi secara konsisten
- **Skintific** : menjadi brand dengan repurchase score tertinggi
- **Acne / Pimple** : adalah kategori dengan repurchase score terbaik
- **1.502 SKU** sudah out of stock dan **241 produk** mendekati hari expireds
- **Indonesia** mendominasi sebagai negara yang memiliki produk terbanyak
- **Rating “Value for Money”** menjadi kateori rating tertinggi, dan dilihat dari perbandingan harga memang produk-produk dengan harga under 100k memiliki repurchase rate hampir 100%

## Bussiness Solutions

- Melakukan clearance / flash sale untuk 241 produk yang mendekati expired
- Restock kategori Acne Treatment & Sunscreen karena banyak product yang out of stock padahal repurchase score terbaik
- Memastikan stock product dari Skintific aman karena repurchase score tinggi
- Kategori rating "Value for Money"  sebagai materi marketing di semua channel
- Melakukan campaign “Local Beauty Brand” karena Indonesia menjadi negara yang memiliki produk terbanyak.

## Dashboard Preview

![Inventory Dashboard](assets/inventory.png)
![Brand Performance Dashboard](assets/brandperformance.png)

---

## How to Run

### Prerequisites
- Python 3.8+
- Docker
- Apache Airflow
- PostgreSQL
- dbt
- Power BI Desktop

### Steps

```bash

# 1. Jalankan Airflow + PostgreSQL via Docker
docker-compose up -d

# 2. Setup Airflow 
airflow dags trigger sociolla_pipeline.py
```


## Author

**Zahrah Zalfah Aslim**  
(https://linkedin.com/in/zahrah-zalfah-aslim)



**Project ini dibuat sebagai portfolio data engineering**
