import json
import os
import pandas as pd
import psycopg2

from psycopg2.extras import execute_values
from sqlalchemy import create_engine, text

RAW_PATH = "/opt/airflow/raw/raw_sociolla_products.json"


def get_engine():

    user = os.getenv("POSTGRES_USER", "postgres")
    password = os.getenv("POSTGRES_PASSWORD", "postgres")
    host = os.getenv("POSTGRES_HOST", "postgres")
    port = os.getenv("POSTGRES_PORT", "5432")
    db = os.getenv("POSTGRES_DB", "sociolla_dw")

    conn_str = (
        f"postgresql+psycopg2://"
        f"{user}:{password}@{host}:{port}/{db}"
    )

    return create_engine(conn_str)


def get_raw_connection():

    return psycopg2.connect(
        host=os.getenv("POSTGRES_HOST", "postgres"),
        port=os.getenv("POSTGRES_PORT", "5432"),
        user=os.getenv("POSTGRES_USER", "postgres"),
        password=os.getenv("POSTGRES_PASSWORD", "postgres"),
        dbname=os.getenv("POSTGRES_DB", "sociolla_dw"),
    )


def create_schemas():

    try:

        engine = get_engine()

        with engine.begin() as conn:

            conn.execute(
                text("CREATE SCHEMA IF NOT EXISTS raw")
            )

            conn.execute(
                text("CREATE SCHEMA IF NOT EXISTS staging")
            )

            conn.execute(
                text("CREATE SCHEMA IF NOT EXISTS marts")
            )

        print("✓ Schema PostgreSQL siap")

    except Exception as e:

        print(f"Error create_schemas: {e}")
        raise


def load_to_postgres():

    try:

        #Validasi file
        if not os.path.exists(RAW_PATH):

            raise FileNotFoundError(
                f"File tidak ditemukan"
            )

        # Read JSON
        with open(RAW_PATH, encoding="utf-8") as f:
            data = json.load(f)

        # Convert ke DataFrame

        df = pd.DataFrame(data)

        for col in df.columns:

            df[col] = df[col].apply(
                lambda x: json.dumps(
                    x,
                    ensure_ascii=False
                )
                if isinstance(x, (dict, list))
                else (
                    None if pd.isna(x)
                    else x
                )
            )
        # Tambahkan metadata
        df["loaded_at"] = pd.Timestamp.now()

        # Create schema
        create_schemas()

        # PostgreSQL connection
        conn = get_raw_connection()
        cursor = conn.cursor()

        # Drop table lama
        cursor.execute("""
            DROP TABLE IF EXISTS
            raw.sociolla_products
            CASCADE
        """)

        # Create table
        columns_sql = ", ".join(
            [f'"{col}" TEXT' for col in df.columns]
        )

        create_table_query = f"""
            CREATE TABLE raw.sociolla_products (
                {columns_sql}
            )
        """

        cursor.execute(create_table_query)

        # Insert data
        values = [
            tuple(map(str, row))
            for row in df.values
        ]

        insert_query = f"""
            INSERT INTO raw.sociolla_products
            ({",".join([f'"{c}"' for c in df.columns])})
            VALUES %s
        """

        execute_values(
            cursor,
            insert_query,
            values
        )

        conn.commit()

        cursor.close()
        conn.close()


    except Exception as e:

        print(f"Error load_to_postgres: {e}")
        raise


if __name__ == "__main__":

    create_schemas()
    load_to_postgres()