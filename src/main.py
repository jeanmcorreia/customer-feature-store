import pandas as pd
import sqlalchemy

# Conexão com o banco
engine = sqlalchemy.create_engine("sqlite:///data/database.db")
with open('sql/feature_store_cliente.sql') as open_file:
    query = open_file.read()

dates = [
    '2025-01-01',
    '2025-02-01',
    '2025-03-01',
    '2025-04-01',
    '2025-05-01',
    '2025-06-01',
    '2025-07-01',
    '2025-08-01',
    '2025-09-01'
]

for i in dates:
    with engine.begin() as conn:
        conn.exec_driver_sql(
            f"""
            DELETE
            FROM feature_store_cliente
            WHERE dtRef = '{i}'
            """
        )
    
    df = pd.read_sql(query.format(date=i), engine)
    
    df.to_sql("feature_store_cliente", engine, index=False, if_exists="append")

print('Feature Store concluída com sucesso!')