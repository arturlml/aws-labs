-- ============================================================
-- LAB 3 — Athena CTAS: CSV → Parquet com particionamento
-- Substituir: finance-datalake-<nome> pelo seu bucket real
-- ============================================================


-- ============================================================
-- SEÇÃO 1 — CTAS: criar tabela Parquet a partir do CSV
-- Equivalente ao CETAS do Synapse Serverless
-- ============================================================

-- Converter CSV → Parquet com particionamento automático
-- CTAS escreve os arquivos diretamente no S3
CREATE TABLE finance.transactions_parquet
WITH (
  format              = 'PARQUET',
  parquet_compression = 'SNAPPY',
  partitioned_by      = ARRAY['year', 'month'],
  external_location   = 's3://finance-datalake-<nome>/processed/transactions_parquet/'
)
AS
SELECT
  id,
  card_name,
  amount,
  category,
  date,
  YEAR(date)  AS year,
  MONTH(date) AS month
FROM finance.transactions_raw
WHERE amount > 0;  -- remove transações inválidas

-- Verificar tabela criada
SELECT * FROM finance.transactions_parquet LIMIT 10;
SHOW PARTITIONS finance.transactions_parquet;


-- ============================================================
-- SEÇÃO 2 — Comparação de custo: CSV vs Parquet
-- Rodar cada query e comparar "Data scanned"
-- ============================================================

-- [CSV] Total por categoria — anota o data scanned
SELECT category, SUM(amount) AS total
FROM finance.transactions_raw
GROUP BY category
ORDER BY total DESC;

-- [Parquet] Total por categoria — anota o data scanned
SELECT category, SUM(amount) AS total
FROM finance.transactions_parquet
GROUP BY category
ORDER BY total DESC;

-- [CSV] Filtro por coluna — anota o data scanned
SELECT *
FROM finance.transactions_raw
WHERE amount > 200;

-- [Parquet] Filtro por coluna — anota o data scanned
-- Parquet é colunar: não precisa ler colunas que não estão no SELECT
SELECT id, card_name, amount
FROM finance.transactions_parquet
WHERE amount > 200;


-- ============================================================
-- SEÇÃO 3 — CTAS com ORC (alternativa ao Parquet)
-- ============================================================

CREATE TABLE finance.transactions_orc
WITH (
  format              = 'ORC',
  orc_compression     = 'SNAPPY',
  partitioned_by      = ARRAY['year', 'month'],
  external_location   = 's3://finance-datalake-<nome>/processed/transactions_orc/'
)
AS
SELECT
  id,
  card_name,
  amount,
  category,
  date,
  YEAR(date)  AS year,
  MONTH(date) AS month
FROM finance.transactions_raw;

-- Comparar data scanned: Parquet vs ORC
SELECT category, SUM(amount) AS total
FROM finance.transactions_orc
GROUP BY category;


-- ============================================================
-- SEÇÃO 4 — Tabela externa para output do Glue Job (Lab 5)
-- Rodar DEPOIS de completar o Lab 5
-- ============================================================

CREATE EXTERNAL TABLE IF NOT EXISTS finance.transactions_glue (
  id        INT,
  card_name STRING,
  amount    DECIMAL(10,2),
  category  STRING,
  date      DATE
)
PARTITIONED BY (
  year  INT,
  month INT
)
STORED AS PARQUET
LOCATION 's3://finance-datalake-<nome>/processed/transactions_glue/';

-- Registrar partições do output do Glue Job
MSCK REPAIR TABLE finance.transactions_glue;

-- Validar que os dados do Glue batem com os do CSV original
SELECT year, month, SUM(amount) AS total_glue
FROM finance.transactions_glue
GROUP BY year, month
ORDER BY year, month;

-- Comparar com tabela original
SELECT YEAR(date) AS year, MONTH(date) AS month, SUM(amount) AS total_raw
FROM finance.transactions_raw
GROUP BY YEAR(date), MONTH(date)
ORDER BY year, month;


-- ============================================================
-- SEÇÃO 5 — Utilitários e análises extras
-- ============================================================

-- Ver properties de uma tabela (confirmar formato Parquet)
SHOW TBLPROPERTIES finance.transactions_parquet;

-- Analisar estatísticas por partição
SELECT
  year,
  month,
  COUNT(*)            AS num_transacoes,
  SUM(amount)         AS total,
  AVG(amount)         AS ticket_medio,
  MIN(amount)         AS menor,
  MAX(amount)         AS maior
FROM finance.transactions_parquet
GROUP BY year, month
ORDER BY year, month;

-- Top 3 categorias por mês
SELECT *
FROM (
  SELECT
    year,
    month,
    category,
    SUM(amount)                                          AS total,
    RANK() OVER (PARTITION BY year, month ORDER BY SUM(amount) DESC) AS ranking
  FROM finance.transactions_parquet
  GROUP BY year, month, category
)
WHERE ranking <= 3
ORDER BY year, month, ranking;
