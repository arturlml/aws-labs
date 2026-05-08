# AWS vs Azure — Guia de Referência para DE

> Mapeamento direto baseado no perfil: DE com Azure Synapse + Databricks intermediário.
> Foco em serviços de dados. Atualizar conforme aprender mais sobre cada serviço AWS.

---

## Mapeamento de Serviços — Visão Geral

| Categoria | Azure | AWS | Nível de Equivalência |
|-----------|-------|-----|----------------------|
| **Object Storage** | ADLS Gen2 | S3 | ✅ Quase idêntico |
| **SQL Serverless** | Synapse Serverless SQL | Athena | ✅ Quase idêntico |
| **Metastore** | Hive Metastore (Databricks) | Glue Data Catalog | ✅ Quase idêntico |
| **ETL Visual** | Azure Data Factory | Glue Studio | ⚠️ Similar, diferentes |
| **Spark Gerenciado** | Synapse Spark / Databricks | Glue Jobs (Spark) / EMR | ⚠️ Similar |
| **Data Warehouse** | Synapse Dedicated Pool | Redshift | ✅ Similar |
| **Scheduler / Triggers** | ADF Trigger | EventBridge Scheduler | ✅ Similar |
| **Managed Database** | Azure SQL / Azure PostgreSQL | RDS | ✅ Quase idêntico |
| **Serverless Functions** | Azure Functions | Lambda | ✅ Quase idêntico |
| **Container Managed** | ACI / AKS | ECS Fargate / EKS | ✅ Similar |
| **Secrets** | Azure Key Vault | Secrets Manager | ✅ Quase idêntico |
| **Monitoring / Logs** | Azure Monitor | CloudWatch | ✅ Similar |
| **Identity / Access** | Azure AD + RBAC | IAM | ⚠️ Conceito similar, diferente na prática |
| **Notifications** | Azure Service Bus | SNS / SQS | ⚠️ Similar |
| **Data Catalog / Governance** | Azure Purview | Glue Data Catalog + Lake Formation | ⚠️ Purview é mais completo |
| **BI / Dashboards** | Power BI | QuickSight | ⚠️ Power BI é mais completo |

---

## Detalhes por serviço relevante

### S3 vs ADLS Gen2

| Aspecto | ADLS Gen2 | S3 |
|---------|-----------|-----|
| Modelo | Hierárquico (containers/diretórios reais) | Flat com prefixes (simulação de pastas) |
| Autenticação | Azure AD + SAS tokens | IAM roles + presigned URLs |
| Particionamento | Hive-style opcional | Hive-style (year=/month=) — padrão de mercado |
| Lifecycle | Access tiers (Hot/Cool/Archive) | Storage classes + Lifecycle rules |
| Custo storage | ~$0.018/GB/mês (Hot) | ~$0.023/GB/mês (Standard) |
| CLI | `az storage blob upload` | `aws s3 cp` |
| Permissão granular | ACLs + RBAC | Bucket policies + IAM |

**O que transfere diretamente:** estrutura de pastas, particionamento Hive, conceito de containers/buckets.  
**O que é diferente:** no Azure as "pastas" são reais (hierarquia verdadeira), no S3 são prefixes (chave do objeto).

---

### Athena vs Synapse Serverless SQL

| Aspecto | Synapse Serverless SQL | Athena |
|---------|----------------------|--------|
| Engine | Distributed SQL sobre ADLS | Presto/Trino sobre S3 |
| Cobrança | $5 por TB processado | $5 por TB escaneado |
| Formatos suportados | Parquet, CSV, JSON, Delta, ORC | Parquet, CSV, JSON, ORC, Avro |
| Delta Lake | Nativo | Não nativo (precisa Lake Formation ou workaround) |
| DDL | `CREATE EXTERNAL TABLE` ou `OPENROWSET` | `CREATE EXTERNAL TABLE` |
| Metastore | Synapse próprio | Glue Data Catalog |
| Schema-on-read | Sim | Sim |
| Output | Resultado na tela ou CETAS | Resultado na tela ou CTAS |
| CETAS / CTAS | `CREATE EXTERNAL TABLE AS SELECT` | `CREATE TABLE AS SELECT` |

**O que transfere diretamente:** conceito de external tables, schema-on-read, SQL padrão, CETAS/CTAS.  
**O que é diferente:** Athena não suporta Delta Lake nativamente; Synapse tem integração mais profunda com o ecossistema Microsoft.

---

### Glue Data Catalog vs Hive Metastore (Databricks)

| Aspecto | Hive Metastore (Databricks) | Glue Data Catalog |
|---------|-----------------------------|-------------------|
| O que armazena | Tabelas, databases, partições, schema | Idem |
| Quem usa | Databricks, Spark, Hive | Athena, EMR, Glue Jobs, Redshift Spectrum |
| Crawler | Não tem nativo (você registra manualmente) | Tem — descobre schema automaticamente |
| API | Thrift / REST | AWS API / boto3 |
| Custo | Incluído no cluster Databricks | $1/100k objetos/mês (primeiros 1M grátis) |
| Unity Catalog | Evolução do Hive Metastore no Databricks | Glue + Lake Formation = equivalente mais próximo |

**O que transfere diretamente:** conceito de databases, tables, partitions — é o mesmo modelo mental.  
**O que é diferente:** Glue Crawler é um diferencial — descobre schema sem você escrever DDL.

---

### Glue Jobs vs Databricks / Synapse Spark

| Aspecto | Databricks | Synapse Spark | Glue Jobs |
|---------|------------|---------------|-----------|
| Engine | Apache Spark | Apache Spark | Apache Spark |
| Gerenciamento cluster | Automático (cluster pools) | Automático (Spark pools) | Serverless (DPU-based) |
| Inicialização | Cluster precisa "aquecer" | Idem | Cold start ~2-3 min |
| Código | Python/Scala/R/SQL | Python/Scala/SQL | Python/Scala |
| Contexto | `spark` pronto | `spark` pronto | `GlueContext` wrapping SparkContext |
| IDE | Notebooks | Notebooks | Script editor (sem notebook) |
| Catálogo integrado | Unity Catalog / Hive | Synapse Catalog | Glue Data Catalog |
| Custo | Por DBU/hora | Por vCore/hora | Por DPU-hora |
| Delta Lake | Nativo | Nativo | Não nativo (suporte via conector) |

**O que transfere diretamente:** PySpark API — `df.filter()`, `df.groupBy()`, `df.write.parquet()` são idênticos.  
**O que é diferente:** No Glue você precisa inicializar `GlueContext`, não tem notebooks interativos como no Databricks.

---

### ADF Triggers vs EventBridge Scheduler

| Aspecto | ADF Trigger | EventBridge Scheduler |
|---------|-------------|----------------------|
| Tipos | Schedule, Tumbling window, Event-based, Custom | Schedule (cron/rate), Event-based |
| Cron syntax | Padrão cron | `cron(min hour day month day-of-week year)` |
| Dependency chains | Via pipeline activities | Via Glue Triggers (separado do EventBridge) |
| Target | ADF Pipeline | Qualquer serviço AWS (Lambda, Glue, ECS, Step Functions...) |
| Retry | Configurável no pipeline | Configurável no scheduler |
| Monitoramento | ADF Monitor | CloudWatch Logs |

**O que transfere diretamente:** conceito de cron schedule, trigger por evento.  
**O que é diferente:** na AWS, orquestração mais complexa usa Step Functions (equivalente ao Synapse Pipeline com múltiplas activities).

---

## IAM na prática (para quem vem do Azure)

No Azure, você gerencia permissões via **RBAC** (Role-Based Access Control) e **Azure AD**.  
Na AWS, você gerencia via **IAM** (Identity and Access Management).

### Mapeamento de conceitos

| Azure | AWS | Observação |
|-------|-----|------------|
| Service Principal | IAM Role (assumed by service) | Glue, Lambda, ECS usam roles |
| Managed Identity | IAM Role com trust policy | "Quem pode assumir esta role" |
| RBAC Role Assignment | IAM Policy attached to Role | "O que esta role pode fazer" |
| Azure AD User | IAM User | Para humanos — evitar em produção, usar SSO |
| Resource Group permission | IAM Policy com Resource ARN | Permissão granular por recurso |

### Exemplo prático — criar role para o Glue

No Azure você faria: criar Service Principal → dar role "Storage Blob Data Reader" no ADLS.

Na AWS:
```
1. Criar IAM Role
2. Trust policy: { "Service": "glue.amazonaws.com" }  ← quem pode assumir
3. Attach policy: AmazonS3ReadOnlyAccess              ← o que pode fazer
4. No Glue Job: selecionar essa role
```

---

## Comandos CLI equivalentes

| Operação | Azure CLI | AWS CLI |
|----------|-----------|---------|
| Upload arquivo | `az storage blob upload` | `aws s3 cp arquivo.csv s3://bucket/` |
| Listar arquivos | `az storage blob list` | `aws s3 ls s3://bucket/ --recursive` |
| Download arquivo | `az storage blob download` | `aws s3 cp s3://bucket/arquivo.csv ./` |
| Sincronizar pasta | `az storage blob sync` | `aws s3 sync ./pasta/ s3://bucket/pasta/` |
| Deletar arquivo | `az storage blob delete` | `aws s3 rm s3://bucket/arquivo.csv` |
| Criar database Spark | `CREATE DATABASE nome` | `CREATE DATABASE nome` (igual no Athena/Glue) |

---

## Modelo de custo comparado

| Operação | Azure | AWS |
|----------|-------|-----|
| Storage 1 TB/mês | ~$18 (ADLS Hot) | ~$23 (S3 Standard) |
| Query SQL serverless 1 TB | ~$5 (Synapse Serverless) | ~$5 (Athena) |
| Spark job 10 horas | Varia por vCore | ~$0.44/DPU-hora (G.1X) |
| Função serverless 1M invocações | ~$0.20 (Azure Functions) | ~$0.20 (Lambda) |

---

## Certificações relevantes

| Nível | Azure | AWS Equivalente |
|-------|-------|-----------------|
| Fundamentos | AZ-900 | AWS Cloud Practitioner (CLF-C02) |
| DE Associado | DP-203 (Data Engineer) | AWS Data Engineer Associate (DEA-C01) |
| DE Especialista | DP-500 (Analytics) | AWS Data Analytics Specialty (DAS-C01) |
| Arquiteto | AZ-305 | AWS Solutions Architect Associate (SAA-C03) |

**Recomendação para seu perfil:** DEA-C01 (Data Engineer Associate) — cobre S3, Athena, Glue, Redshift, e mais.
