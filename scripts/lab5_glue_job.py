"""
Glue ETL Job — Finance Transactions: CSV → Parquet
Lab 5 do AWS Learning Journey

Substituir BUCKET_NAME pelo nome real do seu bucket S3.
Versão Glue: 4.0 (Spark 3.3 + Python 3.10)
"""

import sys
from awsglue.transforms import *
from awsglue.utils import getResolvedOptions
from pyspark.context import SparkContext
from awsglue.context import GlueContext
from awsglue.job import Job
from pyspark.sql.functions import col, year, month, when, trim, upper
from pyspark.sql.types import DecimalType, DateType, IntegerType
from datetime import datetime

# ── Configuração ──────────────────────────────────────────────────────────────

BUCKET_NAME = "finance-datalake-<nome>"   # SUBSTITUIR
INPUT_PATH  = f"s3://{BUCKET_NAME}/raw/transactions/"
OUTPUT_PATH = f"s3://{BUCKET_NAME}/processed/transactions_glue/"

# ── Inicialização Glue ────────────────────────────────────────────────────────

args = getResolvedOptions(sys.argv, ["JOB_NAME"])
sc   = SparkContext()
glueContext = GlueContext(sc)
spark = glueContext.spark_session
job   = Job(glueContext)
job.init(args["JOB_NAME"], args)

print(f"[{datetime.now()}] Job iniciado: {args['JOB_NAME']}")
print(f"  Input:  {INPUT_PATH}")
print(f"  Output: {OUTPUT_PATH}")

# ── Leitura ───────────────────────────────────────────────────────────────────

df_raw = spark.read \
    .option("header", "true") \
    .option("inferSchema", "true") \
    .csv(INPUT_PATH)

print(f"[{datetime.now()}] Linhas lidas: {df_raw.count()}")
print(f"  Schema detectado:")
df_raw.printSchema()

# ── Transformações ────────────────────────────────────────────────────────────

df_clean = df_raw \
    .withColumn("id",        col("id").cast(IntegerType())) \
    .withColumn("amount",    col("amount").cast(DecimalType(10, 2))) \
    .withColumn("date",      col("date").cast(DateType())) \
    .withColumn("card_name", trim(col("card_name"))) \
    .withColumn("category",  trim(upper(col("category")))) \
    .withColumn("year",      year(col("date"))) \
    .withColumn("month",     month(col("date")))

# Padronizar categorias para uppercase consistente
category_map = {
    "food":          "FOOD",
    "transport":     "TRANSPORT",
    "shopping":      "SHOPPING",
    "bills":         "BILLS",
    "entertainment": "ENTERTAINMENT",
    "health":        "HEALTH",
    "other":         "OTHER",
}

df_clean = df_clean.withColumn(
    "category",
    when(col("category") == "FOOD",          "FOOD")
    .when(col("category") == "TRANSPORT",    "TRANSPORT")
    .when(col("category") == "SHOPPING",     "SHOPPING")
    .when(col("category") == "BILLS",        "BILLS")
    .when(col("category") == "ENTERTAINMENT","ENTERTAINMENT")
    .when(col("category") == "HEALTH",       "HEALTH")
    .otherwise("OTHER")
)

# ── Validação e filtros ───────────────────────────────────────────────────────

# Remover linhas com dados inválidos
df_valid = df_clean.filter(
    col("amount").isNotNull() &
    (col("amount") > 0) &
    col("date").isNotNull() &
    col("card_name").isNotNull() &
    col("id").isNotNull()
)

invalid_count = df_raw.count() - df_valid.count()
print(f"[{datetime.now()}] Linhas válidas: {df_valid.count()} | Removidas: {invalid_count}")

# ── Estatísticas (aparecem nos CloudWatch Logs) ────────────────────────────────

print(f"\n[{datetime.now()}] Resumo por categoria:")
df_valid.groupBy("category") \
    .agg({"amount": "sum", "id": "count"}) \
    .orderBy("sum(amount)", ascending=False) \
    .show()

print(f"\n[{datetime.now()}] Resumo por mês:")
df_valid.groupBy("year", "month") \
    .agg({"amount": "sum"}) \
    .orderBy("year", "month") \
    .show()

# ── Escrita ───────────────────────────────────────────────────────────────────

df_valid.write \
    .mode("overwrite") \
    .partitionBy("year", "month") \
    .option("compression", "snappy") \
    .parquet(OUTPUT_PATH)

print(f"[{datetime.now()}] Escrita concluída em: {OUTPUT_PATH}")
print(f"  Partições geradas: year/month")
print(f"  Formato: Parquet + Snappy")

# ── Finalização ───────────────────────────────────────────────────────────────

job.commit()
print(f"[{datetime.now()}] Job finalizado com sucesso.")
