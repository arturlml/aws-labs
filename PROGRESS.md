# PROGRESS TRACKER — AWS Labs

> Atualize este arquivo conforme avança. Marque cada passo com `[x]` ao completar.
> Adicione notas pessoais nas seções indicadas — erros, insights, dúvidas.

---

## Status Geral

| Lab | Status | Iniciado | Concluído | Tempo Real |
|-----|--------|----------|-----------|------------|
| Lab 1 — S3 | ⬜ Não iniciado | — | — | — |
| Lab 2 — Athena Básico | ⬜ Não iniciado | — | — | — |
| Lab 3 — Athena Avançado | ⬜ Não iniciado | — | — | — |
| Lab 4 — Glue Crawler | ⬜ Não iniciado | — | — | — |
| Lab 5 — Glue ETL Job | ⬜ Não iniciado | — | — | — |
| Lab 6 — Pipeline Completo | ⬜ Não iniciado | — | — | — |

**Legenda:** ⬜ Não iniciado | 🔄 Em andamento | ✅ Concluído | ⏭️ Pulado

---

---

# LAB 1 — S3: Storage, Formatos e Particionamento

**Status:** ⬜ Não iniciado  
**Duração estimada:** 2h  
**Pré-requisito:** AWS account criada, AWS CLI instalado e configurado

### Objetivo
Entender S3 como data lake: criar bucket, organizar prefixes como se fossem pastas,
aplicar particionamento no estilo Hive (year=/month=) e configurar lifecycle policy.

### Contexto Azure
> S3 = ADLS Gen2. Prefixes no S3 = containers/diretórios no ADLS.
> Lifecycle policy = camadas hot/cool/archive do Azure Storage.

---

### Checklist

#### Fase 0 — Preparação da conta AWS
- [ ] Criar conta AWS (ou confirmar acesso)
- [ ] Ativar MFA no root account
- [ ] Criar IAM user admin (não usar root no dia a dia)
- [ ] Instalar AWS CLI: `winget install Amazon.AWSCLI`
- [ ] Rodar `aws configure` com Access Key + Secret Key do IAM user
- [ ] Testar: `aws s3 ls` (deve retornar vazio ou lista de buckets)
- [ ] Criar billing alarm no CloudWatch: Services → CloudWatch → Alarms → Billing → threshold $5

#### Fase 1 — Criar o bucket
- [ ] Console → S3 → Create bucket
- [ ] Nome: `finance-datalake-<seu-nome>` (anotar o nome exato abaixo)
- [ ] Region: `us-east-1`
- [ ] Block all public access: **habilitado** (deixar padrão)
- [ ] Bucket versioning: **Enable**
- [ ] Criar o bucket

> **Meu bucket name:** `finance-datalake-___________`

#### Fase 2 — Criar estrutura de prefixes
- [ ] Upload `data/transactions_2025_01.csv` para `raw/transactions/year=2025/month=01/`
- [ ] Upload `data/transactions_2025_02.csv` para `raw/transactions/year=2025/month=02/`
- [ ] Upload `data/transactions_2025_03.csv` para `raw/transactions/year=2025/month=03/`
- [ ] Criar prefix vazio `processed/` (upload de arquivo placeholder)
- [ ] Criar prefix vazio `athena-results/` (output das queries do Athena)
- [ ] Verificar estrutura: `aws s3 ls s3://finance-datalake-<nome>/raw/transactions/ --recursive`

#### Fase 3 — Explorar Storage Classes
- [ ] Selecionar um arquivo → Properties → Storage class → ver as opções disponíveis
- [ ] Entender diferença: Standard vs Intelligent-Tiering vs Glacier Instant Retrieval
- [ ] Verificar preços em: https://aws.amazon.com/s3/pricing/

#### Fase 4 — Lifecycle Policy
- [ ] Bucket → Management → Lifecycle rules → Create lifecycle rule
- [ ] Nome: `archive-old-raw-data`
- [ ] Prefix: `raw/`
- [ ] Regra: após 90 dias → mover para Intelligent-Tiering
- [ ] Criar a rule

#### Fase 5 — S3 via CLI (praticar)
- [ ] Listar bucket: `aws s3 ls s3://finance-datalake-<nome>/raw/ --recursive`
- [ ] Copiar arquivo: `aws s3 cp data/transactions_2025_01.csv s3://finance-datalake-<nome>/test/`
- [ ] Deletar arquivo: `aws s3 rm s3://finance-datalake-<nome>/test/ --recursive`
- [ ] Sincronizar pasta local: `aws s3 sync data/ s3://finance-datalake-<nome>/raw/transactions/`

---

### Conceitos-chave para absorver
- [ ] Entendo que S3 não tem pastas reais — são "prefixes" (chaves de objeto com `/`)
- [ ] Entendo partition pruning: `year=2025/month=01/` no prefix permite ao Athena ignorar outras partições
- [ ] Sei a diferença entre Storage Classes e quando usar cada uma
- [ ] Entendo o modelo de custo S3: storage ($/GB/mês) + requests ($/1000 requests)

### Limpeza
- Nada a deletar — arquivos pequenos ficam dentro do free tier (5 GB grátis)

### Minhas notas
```
Data: ___________
Tempo real gasto: ___________

O que foi mais difícil:


O que foi diferente do Azure:


Dúvidas para pesquisar depois:


```

---

---

# LAB 2 — Athena: SQL Serverless sobre S3

**Status:** ⬜ Não iniciado  
**Duração estimada:** 2h  
**Pré-requisito:** Lab 1 concluído (dados no S3)

### Objetivo
Criar tabelas externas no Athena apontando para arquivos no S3. Executar queries SQL
sem nenhum servidor, entender o modelo de custo por dado escaneado.

### Contexto Azure
> Athena = Synapse Serverless SQL Pool.
> External table no Athena = External table no Synapse apontando para ADLS.
> Diferença principal: Athena cobra por TB escaneado, Synapse cobra por TB processado — mesmo modelo.

---

### Checklist

#### Fase 1 — Configurar output do Athena
- [ ] Console → Athena → Settings (canto superior direito) → Manage
- [ ] Query result location: `s3://finance-datalake-<nome>/athena-results/`
- [ ] Salvar configuração
- [ ] Verificar: tentar abrir o Query Editor — deve funcionar sem erro

#### Fase 2 — Criar database
- [ ] No Query Editor, selecionar database: `default`
- [ ] Executar: `CREATE DATABASE finance;`
- [ ] Verificar: database `finance` aparece no painel esquerdo

#### Fase 3 — Tabela externa sem partição (CSV simples)
- [ ] Copiar query de `scripts/lab2_athena_queries.sql` — seção "Tabela sem partição"
- [ ] Ajustar o LOCATION para seu bucket
- [ ] Executar CREATE TABLE
- [ ] Verificar tabela criada no painel esquerdo
- [ ] Executar `SELECT * FROM finance.transactions_raw LIMIT 10;`
- [ ] Verificar: 10 linhas retornadas corretamente

#### Fase 4 — Queries básicas
- [ ] Executar query de total por categoria
- [ ] Executar query de gasto mensal
- [ ] Anotar "Data scanned" de cada query (aparece abaixo dos resultados)

> **Data scanned — query total por categoria:** `_______`  
> **Data scanned — query gasto mensal:** `_______`

#### Fase 5 — Tabela particionada
- [ ] Executar CREATE TABLE particionada (scripts/lab2_athena_queries.sql)
- [ ] Executar `MSCK REPAIR TABLE finance.transactions_partitioned;`
- [ ] Verificar partições: `SHOW PARTITIONS finance.transactions_partitioned;`
- [ ] Executar query com filtro de partição: `WHERE year=2025 AND month=1`
- [ ] Comparar "Data scanned" com a tabela sem partição

> **Data scanned — sem partição:** `_______`  
> **Data scanned — com partição (filtro month=1):** `_______`  
> **Redução:** `_______%`

#### Fase 6 — Explorar features
- [ ] Salvar uma query (botão "Save" no editor) — nomear "Summary por categoria"
- [ ] Ver histórico de queries: History tab
- [ ] Explorar: Athena → Workgroups → primary (ver configurações)

---

### Conceitos-chave para absorver
- [ ] Athena não armazena dados — é motor de query sobre S3
- [ ] Cobrança: $5 por TB escaneado (cada query mostra quanto escaneou)
- [ ] `MSCK REPAIR TABLE` descobre partições em tabelas CSV manualmente
- [ ] Filtrar por coluna de partição (`year`, `month`) evita escanear dados desnecessários
- [ ] `LOCATION` aponta para um prefix S3, não um arquivo específico

### Limpeza
- Nada a deletar — tabelas Athena são apenas metadata, não armazenam dados

### Minhas notas
```
Data: ___________
Tempo real gasto: ___________

Diferença de data scanned com/sem partição (quanto economizou?):


O que foi mais diferente do Synapse:


Dúvidas para pesquisar depois:


```

---

---

# LAB 3 — Athena Avançado: Parquet e Otimização de Custo

**Status:** ⬜ Não iniciado  
**Duração estimada:** 2h  
**Pré-requisito:** Lab 2 concluído

### Objetivo
Converter CSV para Parquet usando CTAS (Create Table As Select) direto no Athena.
Medir a diferença de performance e custo entre CSV e Parquet.

### Contexto Azure
> CTAS no Athena = CREATE TABLE AS SELECT no Synapse Serverless.
> Parquet comprimido com Snappy = mesmo formato que você provavelmente já usa no Databricks.
> Diferença: no Synapse você geralmente controla o formato via COPY INTO ou OPENROWSET.

---

### Checklist

#### Fase 1 — CTAS: CSV → Parquet
- [ ] Copiar query CTAS de `scripts/lab3_ctas_queries.sql`
- [ ] Ajustar LOCATION e database para seu ambiente
- [ ] Executar CTAS
- [ ] Verificar arquivos criados no S3: `s3://finance-datalake-<nome>/processed/transactions_parquet/`
- [ ] Anotar tamanho dos arquivos Parquet vs CSV original

> **Tamanho CSV original:** `_______`  
> **Tamanho Parquet gerado:** `_______`  
> **Redução de tamanho:** `_______%`

#### Fase 2 — Comparar performance
- [ ] Executar query de SUM no CSV: `SELECT SUM(amount) FROM finance.transactions_raw WHERE category = 'food';`
- [ ] Anotar data scanned
- [ ] Executar mesma query no Parquet
- [ ] Anotar data scanned

> **Data scanned — CSV:** `_______`  
> **Data scanned — Parquet:** `_______`  
> **Redução de custo:** `_______%`

#### Fase 3 — Workgroups (controle de custo)
- [ ] Athena → Workgroups → Create workgroup
- [ ] Nome: `finance-team`
- [ ] Configurar query result location: `s3://finance-datalake-<nome>/athena-results/`
- [ ] Ativar "Data usage controls" → Per query limit: 100 MB
- [ ] Tentar executar query que escana mais de 100MB (vai ser bloqueada — isso é o comportamento esperado)

#### Fase 4 — Explorar formatos alternativos
- [ ] Ler sobre ORC vs Parquet: quando usar cada um?
- [ ] Snappy vs ZSTD compression: diferença de taxa vs velocidade

---

### Conceitos-chave para absorver
- [ ] CTAS escreve resultado de query diretamente em S3 como tabela Parquet
- [ ] Parquet é colunar: queries que filtram colunas específicas escaneiam muito menos
- [ ] CSV é row-based: qualquer query precisa ler todas as colunas da linha
- [ ] Snappy = compressão rápida e leve (ideal para dados que são lidos com frequência)
- [ ] Workgroup limits protegem contra queries acidentais caras em produção

### Limpeza
- Arquivos Parquet gerados ficam dentro do free tier, pode manter para labs seguintes

### Minhas notas
```
Data: ___________
Tempo real gasto: ___________

Quanto o Parquet reduziu o data scanned na prática?


O formato colunar fez diferença visível nos seus dados pequenos?


Dúvidas para pesquisar depois:


```

---

---

# LAB 4 — Glue Crawler: Schema Discovery Automático

**Status:** ⬜ Não iniciado  
**Duração estimada:** 2h  
**Pré-requisito:** Labs 1-3 concluídos

### Objetivo
Usar o Glue Crawler para inferir schema de dados no S3 automaticamente e popular o
Glue Data Catalog. Entender o Catalog como metastore central da AWS.

### Contexto Azure
> Glue Crawler = Azure Purview scanner + ADF schema inference combinados.
> Glue Data Catalog = Hive Metastore (o mesmo que você usa no Databricks).
> No Databricks, quando você faz `spark.read.parquet(path)` e registra como tabela — o Catalog é onde essa metadata fica.

---

### Checklist

#### Fase 1 — Criar IAM Role para o Glue
- [ ] Console → IAM → Roles → Create role
- [ ] Trusted entity: AWS Service → Glue
- [ ] Adicionar policy managed: `AWSGlueServiceRole`
- [ ] Adicionar policy managed: `AmazonS3ReadOnlyAccess`
- [ ] Nome da role: `GlueLabRole`
- [ ] Anotar ARN da role criada

> **ARN da GlueLabRole:** `arn:aws:iam::___________:role/GlueLabRole`

#### Fase 2 — Criar Glue Database no Catalog
- [ ] Console → AWS Glue → Databases → Add database
- [ ] Nome: `finance_catalog`
- [ ] Description: `Data Catalog para labs finance DE`
- [ ] Criar

#### Fase 3 — Criar e rodar o Crawler
- [ ] Glue → Crawlers → Create crawler
- [ ] Nome: `finance-transactions-crawler`
- [ ] Data source: S3 → path: `s3://finance-datalake-<nome>/processed/transactions_parquet/`
- [ ] IAM role: `GlueLabRole`
- [ ] Target database: `finance_catalog`
- [ ] Frequência: `On demand` (rodar manualmente por enquanto)
- [ ] Criar crawler
- [ ] Clicar em "Run crawler"
- [ ] Aguardar status mudar para "Succeeded" (~2-3 min)

#### Fase 4 — Explorar resultado no Catalog
- [ ] Glue → Tables → selecionar tabela criada pelo crawler
- [ ] Ver: nome das colunas inferidas automaticamente
- [ ] Ver: tipos de dados detectados
- [ ] Ver: partições detectadas (year, month)
- [ ] Verificar se está correto vs o schema original

#### Fase 5 — Usar tabela do Catalog no Athena
- [ ] Abrir Athena → selecionar database `finance_catalog` no dropdown
- [ ] A tabela do Crawler deve aparecer listada
- [ ] Executar: `SELECT * FROM finance_catalog.transactions_parquet LIMIT 10;`
- [ ] Executar query de análise: total por categoria, total por mês
- [ ] Comparar: precisou escrever CREATE TABLE? (resposta: não — o Crawler fez isso)

#### Fase 6 — Rodar Crawler novamente com novos dados
- [ ] Upload de um arquivo adicional no S3 (pode ser uma cópia de um mês existente com nome diferente)
- [ ] Re-rodar o crawler
- [ ] Verificar que a nova partição foi detectada automaticamente

---

### Conceitos-chave para absorver
- [ ] Glue Data Catalog é o Hive Metastore da AWS — Athena, EMR e Redshift Spectrum todos leem dele
- [ ] Crawler = inferência automática de schema + registro no Catalog
- [ ] Sem Crawler: você escreve CREATE TABLE manualmente no Athena (Labs 2 e 3)
- [ ] Com Crawler: schema é descoberto e atualizado automaticamente — ideal para pipelines
- [ ] IAM Role do Glue precisa de permissão S3 para ler os dados

### Limpeza
- Manter Crawler e tabelas — serão usados no Lab 5

### Minhas notas
```
Data: ___________
Tempo real gasto: ___________

O schema inferido pelo Crawler foi 100% correto?


O que foi diferente do que esperava:


Comparando com o que você faz no Azure (Purview, ADF):


Dúvidas para pesquisar depois:


```

---

---

# LAB 5 — Glue ETL Job: Pipeline CSV → Parquet com PySpark

**Status:** ⬜ Não iniciado  
**Duração estimada:** 3h  
**Pré-requisito:** Lab 4 concluído (IAM Role GlueLabRole criada)

### Objetivo
Criar um Glue Job com script PySpark que lê CSV do S3, aplica transformações,
e escreve Parquet particionado. Este é o core de um pipeline DE na AWS.

### Contexto Azure
> Glue Job = Synapse Spark Pool + ADF Pipeline combinados, sem gerenciar cluster.
> O código PySpark é praticamente idêntico ao que você escreve no Databricks.
> Diferença: no Databricks você tem `spark` pronto, no Glue você inicializa via `GlueContext`.

---

### Checklist

#### Fase 1 — Explorar Glue Studio (Visual ETL)
- [ ] Glue → ETL Jobs → Visual ETL
- [ ] Arrastar: Data Source (S3) → Transform (ApplyMapping) → Data Target (S3)
- [ ] Configurar Source: apontar para `raw/transactions/`
- [ ] Ver o código PySpark gerado automaticamente (botão "Script")
- [ ] **NÃO executar** — só explorar a interface e entender o que gera

#### Fase 2 — Criar Job via script
- [ ] Glue → ETL Jobs → Script editor → Create new script
- [ ] Engine: Spark | Runtime: Glue 4.0 (Spark 3.3)
- [ ] Copiar script de `scripts/lab5_glue_job.py`
- [ ] Substituir bucket name no script pelo seu bucket real
- [ ] Salvar script

#### Fase 3 — Configurar o Job
- [ ] Nome: `finance-csv-to-parquet`
- [ ] IAM Role: `GlueLabRole`
- [ ] Glue version: Glue 4.0
- [ ] Language: Python 3
- [ ] Worker type: G.1X
- [ ] Number of workers: 2
- [ ] Job timeout: 10 (minutos) — proteção contra loops infinitos
- [ ] Max retries: 0 (durante desenvolvimento)
- [ ] Salvar job

#### Fase 4 — Executar e monitorar
- [ ] Clicar "Run"
- [ ] Glue → Jobs → selecionar job → aba "Runs"
- [ ] Verificar status: Starting → Running → Succeeded
- [ ] Clicar no run → "Output logs" → ver logs no CloudWatch
- [ ] Tempo esperado: 2-4 min para este dataset

> **Tempo de execução real:** `_______`  
> **DPU-horas consumidas:** `_______`

#### Fase 5 — Validar output no S3
- [ ] `aws s3 ls s3://finance-datalake-<nome>/processed/transactions_glue/ --recursive`
- [ ] Verificar: arquivos `.parquet` com estrutura `year=YYYY/month=MM/`
- [ ] Verificar tamanho dos arquivos gerados

#### Fase 6 — Validar no Athena
- [ ] Copiar query de criação de tabela de `scripts/lab3_ctas_queries.sql` (seção Glue output)
- [ ] Executar CREATE EXTERNAL TABLE apontando para `processed/transactions_glue/`
- [ ] `MSCK REPAIR TABLE`
- [ ] Executar: `SELECT year, month, SUM(amount) as total FROM ... GROUP BY year, month;`
- [ ] Resultado deve bater com os CSVs originais

#### Fase 7 — Adicionar transformação extra (desafio)
- [ ] Abrir o script do Glue Job
- [ ] Adicionar coluna calculada: `df.withColumn("amount_brl", col("amount") * 1.0)` (ou qualquer transformação)
- [ ] Adicionar filtro: remover transações com amount <= 0
- [ ] Adicionar log: `print(f"Total de linhas processadas: {df.count()}")`
- [ ] Re-executar o job
- [ ] Verificar log no CloudWatch com o print

---

### Conceitos-chave para absorver
- [ ] GlueContext é o wrapper AWS em volta do SparkContext — adiciona integração com S3/Catalog
- [ ] `partitionBy()` no write cria a estrutura de pastas `year=/month=` no S3 automaticamente
- [ ] DPU (Data Processing Unit) = unidade de custo do Glue (1 DPU = 4 vCPU + 16GB RAM)
- [ ] G.1X workers = 0.25 DPU cada — tamanho mínimo para desenvolvimento
- [ ] Glue 4.0 = Spark 3.3 — compatível com código Databricks moderno
- [ ] CloudWatch Logs = onde vão os prints e erros do job

### Limpeza
- Manter job e output para o Lab 6
- Se quiser economizar: não deixar jobs agendados

### Minhas notas
```
Data: ___________
Tempo real gasto: ___________

Diferença do código vs o que escrevo no Databricks:


O que o GlueContext adiciona que não existe no SparkContext puro:


Erros que encontrei durante a execução:


Dúvidas para pesquisar depois:


```

---

---

# LAB 6 — Pipeline Completo com EventBridge

**Status:** ⬜ Não iniciado  
**Duração estimada:** 2h  
**Pré-requisito:** Lab 5 concluído

### Objetivo
Automatizar o pipeline completo: EventBridge aciona o Glue Job no horário configurado,
o Job processa os dados, o Crawler atualiza o Catalog automaticamente.

### Contexto Azure
> EventBridge Scheduler = Azure Data Factory trigger (agendado ou por evento).
> Trigger "Job success" encadeado = ADF dependency chains entre activities.
> CloudWatch Alarm = Azure Monitor alert.

---

### Checklist

#### Fase 1 — Trigger por conclusão de Job
- [ ] Glue → Triggers → Add trigger
- [ ] Nome: `trigger-crawler-after-job`
- [ ] Trigger type: "Start after job events"
- [ ] Job: `finance-csv-to-parquet`
- [ ] Job events: "SUCCEEDED"
- [ ] Action: start crawler `finance-transactions-crawler`
- [ ] Ativar trigger

#### Fase 2 — Schedule diário via EventBridge
- [ ] Console → EventBridge → Schedules → Create schedule
- [ ] Nome: `finance-daily-etl`
- [ ] Schedule type: Recurring → Cron expression
- [ ] Cron: `cron(0 3 * * ? *)` — todo dia às 3h UTC (meia-noite BRT)
- [ ] Target: Glue → Start a Glue job run → selecionar `finance-csv-to-parquet`
- [ ] IAM: criar nova role ou usar existente com permissão `glue:StartJobRun`
- [ ] Criar schedule

#### Fase 3 — Testar o pipeline ponta a ponta
- [ ] Adicionar uma linha nova em `data/transactions_2025_03.csv`
- [ ] Upload do arquivo atualizado para S3 (sobrescrever o existente)
- [ ] Executar trigger manualmente: Glue → Triggers → selecionar → Actions → Run trigger
- [ ] Monitorar: Glue Jobs → Runs (Job executando)
- [ ] Monitorar: Glue → Crawlers → Runs (Crawler executando após Job)
- [ ] Validar no Athena: nova linha aparece nos resultados?

#### Fase 4 — CloudWatch: Observabilidade
- [ ] CloudWatch → Log groups → `/aws-glue/jobs/output`
- [ ] Ver logs do job mais recente
- [ ] CloudWatch → Alarms → Create alarm
- [ ] Métrica: Glue → glue.driver.aggregate.numFailedTask
- [ ] Threshold: >= 1 (qualquer falha)
- [ ] Action: SNS notification → criar tópico → adicionar seu email
- [ ] Confirmar email de inscrição SNS

#### Fase 5 — Fluxo final validado
Verificar que este fluxo funciona de ponta a ponta:
```
[ ] EventBridge Schedule (3h AM)
      ↓
[ ] Glue Job executa (CSV → Parquet)
      ↓ (on success, via Trigger)
[ ] Glue Crawler executa (atualiza Catalog)
      ↓
[ ] Athena tem dados atualizados para query
      ↓ (em caso de falha)
[ ] CloudWatch Alarm → Email via SNS
```

#### Fase 6 — Desativar schedule (limpeza)
- [ ] EventBridge → Schedules → selecionar `finance-daily-etl` → Disable
- [ ] (Não deletar — só desabilitar para preservar a configuração)

---

### Conceitos-chave para absorver
- [ ] EventBridge Scheduler substitui APScheduler, cron jobs e outras soluções in-app
- [ ] Triggers encadeados (job success → start crawler) são a forma AWS de fazer dependency
- [ ] SNS = serviço de notificação — CloudWatch envia alertas via SNS para email/Slack/etc
- [ ] Desabilitar schedule ≠ deletar — permite reativar sem reconfigurar

### Minhas notas
```
Data: ___________
Tempo real gasto: ___________

O pipeline funcionou ponta a ponta na primeira tentativa?


O que teve que ajustar:


Comparando com pipelines que você monta no ADF/Synapse:


O que você faria diferente num cenário de produção real:


```

---

---

# Conceitos-chave consolidados

> Preencher conforme for avançando nos labs. Uma frase por conceito.

## S3
- **Prefix:** 
- **Partition pruning:** 
- **Storage class:** 
- **Lifecycle policy:** 

## Athena
- **External table:** 
- **MSCK REPAIR TABLE:** 
- **CTAS:** 
- **Workgroup:** 
- **Data scanned:** 

## Glue
- **Data Catalog:** 
- **Crawler:** 
- **GlueContext:** 
- **DPU:** 
- **Trigger:** 

## IAM
- **Role:** 
- **Policy:** 
- **Trust relationship:** 

---

# Erros encontrados e soluções

> Adicionar aqui qualquer erro que encontrar durante os labs com a solução.

| Lab | Erro | Causa | Solução |
|-----|------|-------|---------|
| — | — | — | — |

---

# Próximos passos (após completar os 6 labs)

- [ ] Lab bônus: Lambda que processa CSV novo no S3 automaticamente (S3 event trigger)
- [ ] Lab bônus: Redshift Serverless — data warehouse sobre os dados Parquet do S3
- [ ] Lab bônus: QuickSight — dashboard visual conectado ao Athena
- [ ] Lab bônus: AWS Glue DataBrew — limpeza de dados visual (sem código)
- [ ] Lab bônus: Step Functions — orquestração mais complexa que EventBridge triggers
- [ ] Certificação: AWS Certified Data Engineer – Associate (DEA-C01)
