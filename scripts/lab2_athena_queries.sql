-- ============================================================
-- LAB 2 — Athena: Queries de referência
-- Substituir: finance-datalake-<nome> pelo seu bucket real
-- ============================================================

-- ------------------------------------------------------------
-- SETUP: configurar output antes de qualquer query
-- Athena → Settings → Query result location:
--   s3://finance-datalake-<nome>/athena-results/
-- ------------------------------------------------------------


-- ============================================================
-- SEÇÃO 1 — Criar database
-- ============================================================

CREATE DATABASE IF NOT EXISTS finance;


-- ============================================================
-- SEÇÃO 2 — Tabela externa SEM partição (CSV simples)
-- Lê todos os arquivos no prefix, sem filtro de partição
-- ============================================================

CREATE EXTERNAL TABLE IF NOT EXISTS finance.transactions_raw (
  id        INT,
  card_name STRING,
  amount    DECIMAL(10,2),
  category  STRING,
  date      DATE
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
TBLPROPERTIES ('skip.header.line.count'='1')
LOCATION 's3://finance-datalake-<nome>/raw/transactions/';


-- ============================================================
-- SEÇÃO 3 — Queries básicas (tabela sem partição)
-- ============================================================

-- Visualizar primeiras linhas
SELECT * FROM finance.transactions_raw LIMIT 10;

-- Total gasto por categoria
SELECT
  category,
  COUNT(*)           AS num_transacoes,
  SUM(amount)        AS total_gasto,
  AVG(amount)        AS ticket_medio,
  MAX(amount)        AS maior_compra
FROM finance.transactions_raw
GROUP BY category
ORDER BY total_gasto DESC;

-- Gasto por mês
SELECT
  YEAR(date)   AS ano,
  MONTH(date)  AS mes,
  SUM(amount)  AS total_mensal
FROM finance.transactions_raw
GROUP BY YEAR(date), MONTH(date)
ORDER BY ano, mes;

-- Gasto por cartão
SELECT
  card_name,
  COUNT(*)    AS num_transacoes,
  SUM(amount) AS total_gasto
FROM finance.transactions_raw
GROUP BY card_name
ORDER BY total_gasto DESC;

-- Maiores transações
SELECT *
FROM finance.transactions_raw
ORDER BY amount DESC
LIMIT 5;

-- Transações de janeiro (SEM partição — escaneia TUDO)
-- Observar "Data scanned" nos resultados
SELECT *
FROM finance.transactions_raw
WHERE YEAR(date) = 2025 AND MONTH(date) = 1;


-- ============================================================
-- SEÇÃO 4 — Tabela externa COM partição Hive-style
-- Requer que os arquivos estejam em year=YYYY/month=MM/
-- ============================================================

CREATE EXTERNAL TABLE IF NOT EXISTS finance.transactions_partitioned (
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
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
TBLPROPERTIES ('skip.header.line.count'='1')
LOCATION 's3://finance-datalake-<nome>/raw/transactions/';

-- Registrar as partições (Athena não descobre CSV automaticamente)
MSCK REPAIR TABLE finance.transactions_partitioned;

-- Ver partições registradas
SHOW PARTITIONS finance.transactions_partitioned;


-- ============================================================
-- SEÇÃO 5 — Mesmas queries na tabela particionada
-- Comparar "Data scanned" com as queries da SEÇÃO 3
-- ============================================================

-- Transações de janeiro (COM partição — escaneia só year=2025/month=01)
SELECT *
FROM finance.transactions_partitioned
WHERE year = 2025 AND month = 1;

-- Total por mês usando filtro de partição
SELECT
  year,
  month,
  SUM(amount) AS total_mensal
FROM finance.transactions_partitioned
WHERE year = 2025
GROUP BY year, month
ORDER BY month;

-- Total geral (all partitions) — comparar data scanned vs transactions_raw
SELECT
  category,
  SUM(amount) AS total
FROM finance.transactions_partitioned
GROUP BY category
ORDER BY total DESC;


-- ============================================================
-- SEÇÃO 6 — Utilitários
-- ============================================================

-- Ver tabelas no database
SHOW TABLES IN finance;

-- Ver schema de uma tabela
DESCRIBE finance.transactions_raw;
DESCRIBE EXTENDED finance.transactions_partitioned;

-- Dropar tabela (não deleta dados no S3, só o metadata)
-- DROP TABLE IF EXISTS finance.transactions_raw;
