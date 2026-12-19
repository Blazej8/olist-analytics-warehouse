import os
from pathlib import Path
import pandas as pd
from sqlalchemy import create_engine

DB_USER = os.getenv("DB_USER", "data_engineer")
DB_PASSWORD = os.getenv("DB_PASSWORD", "supersecret")
DB_HOST = os.getenv("DB_HOST", "postgres")
DB_PORT = os.getenv("DB_PORT", "5432")
DB_NAME = os.getenv("DB_NAME", "ecommerce")

DATA_DIR = Path("/app/data/raw")
SCHEMA = "raw"

def main():
    csv_files = sorted(DATA_DIR.glob("*.csv"))
    if not csv_files:
        print(f"Brak plików CSV w {DATA_DIR}. Wrzuć tam dane z Kaggle i spróbuj ponownie.")
        return

    engine = create_engine(
        f"postgresql+psycopg2://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
    )

    for file_path in csv_files:
        # Np. olist_orders_dataset.csv -> orders
        table_name = (
            file_path.stem
            .replace("olist_", "")
            .replace("_dataset", "")
        )
        print(f"Ładuję {file_path.name} -> {SCHEMA}.{table_name} ...")
        df = pd.read_csv(file_path)
        df.to_sql(
            name=table_name,
            con=engine,
            schema=SCHEMA,
            if_exists="replace",
            index=False,
            chunksize=10000,
            method="multi",
        )
        print(f"  Załadowano {len(df)} wierszy.")

    print("Gotowe! Wszystkie pliki są w bazie.")

if __name__ == "__main__":
    main()
