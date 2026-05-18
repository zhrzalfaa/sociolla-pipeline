# scripts/extract.py
import requests
import pandas as pd
import json
import os

# Mengambil data dari API
URL = "https://catalog-api5.sociolla.com/v3/products"
HEADERS = {"User-Agent": "Mozilla/5.0"}

# Path raw data
RAW_PATH = "/opt/airflow/raw/raw_sociolla_products.json"

def extract_all():
    all_products = []

    for skip in range(0, 500, 100):
        params = {"skip": skip, "limit": 100}
        response = requests.get(URL, params=params, headers=HEADERS, timeout=10)
        data = response.json()
        products = data.get("data", [])

        for product in products:
            if isinstance(product, dict):
                all_products.append(product)

    # Simpan ke JSON
    os.makedirs(os.path.dirname(RAW_PATH), exist_ok=True)
    df = pd.DataFrame(all_products)
    df.to_json(RAW_PATH, orient="records", indent=4, force_ascii=False)

    print("Data JSON telah disimpan")

if __name__ == "__main__":
    extract_all()