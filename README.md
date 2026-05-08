# AWS Learning Journey — S3 + Athena + Glue

## Sobre este repositório

Documentação completa da jornada de aprendizado AWS com foco em engenharia de dados.
Cada lab é independente mas se constrói sobre o anterior. Todos os labs usam o mesmo
dataset de transações financeiras para manter contexto familiar.

**Perfil:** Data Engineer com experiência em Azure Synapse + Databricks intermediário  
**Foco:** Equivalentes AWS para DE — S3 (ADLS), Athena (Synapse Serverless), Glue (ADF + Spark)  
**Meta:** Completar todos os 6 labs e ter um pipeline end-to-end funcional na AWS

---

## Arquitetura final do pipeline

```
CSV files (local)
      │
      ▼
S3 raw/                         ← Lab 1: armazenamento, particionamento
  └── transactions/
        ├── year=2025/month=01/
        ├── year=2025/month=02/
        └── year=2025/month=03/
      │
      ▼
Athena (queries ad-hoc)         ← Labs 2 e 3: SQL serverless sobre S3
      │
      ▼
Glue Crawler                    ← Lab 4: schema discovery automático
  └── Data Catalog (metastore)
      │
      ▼
Glue ETL Job (PySpark)          ← Lab 5: transformação CSV → Parquet
      │
      ▼
S3 processed/                   ← dados limpos, particionados, comprimidos
  └── transactions_parquet/
        ├── year=2025/month=01/
        ├── year=2025/month=02/
        └── year=2025/month=03/
      │
      ▼
Athena (queries otimizadas)
      │
      ▼
EventBridge Scheduler           ← Lab 6: orquestração automática diária
  └── Glue Job → Crawler → Athena pronto
```

---

## Sequência de Labs

| # | Lab | Foco | Duração Est. | Status |
|---|-----|------|-------------|--------|
| 1 | [S3 — Storage e Particionamento](notes/lab1_notes.md) | Bucket, prefixes, lifecycle | 2h | ⬜ Não iniciado |
| 2 | [Athena Básico](notes/lab2_notes.md) | External tables, SQL serverless | 2h | ⬜ Não iniciado |
| 3 | [Athena Avançado](notes/lab3_notes.md) | CTAS, Parquet, custo | 2h | ⬜ Não iniciado |
| 4 | [Glue Crawler](notes/lab4_notes.md) | Schema discovery, Data Catalog | 2h | ⬜ Não iniciado |
| 5 | [Glue ETL Job](notes/lab5_notes.md) | PySpark, transformação, escrita | 3h | ⬜ Não iniciado |
| 6 | [Pipeline Completo](notes/lab6_notes.md) | EventBridge, orquestração | 2h | ⬜ Não iniciado |

**Total estimado:** ~13h (2 semanas, 1-2h/dia)

---

## Estrutura de arquivos

```
aws-labs/
  README.md                    ← este arquivo (visão geral)
  PROGRESS.md                  ← tracker detalhado com checkboxes
  aws_vs_azure.md              ← mapeamento Azure → AWS (referência rápida)
  scripts/
    lab2_athena_queries.sql    ← todas as queries do Lab 2
    lab3_ctas_queries.sql      ← queries CTAS do Lab 3
    lab5_glue_job.py           ← script PySpark do Glue Job
  data/
    transactions_2025_01.csv   ← dados de jan/2025
    transactions_2025_02.csv   ← dados de fev/2025
    transactions_2025_03.csv   ← dados de mar/2025
  notes/
    lab1_notes.md              ← notas pessoais Lab 1
    lab2_notes.md              ← notas pessoais Lab 2
    lab3_notes.md              ← notas pessoais Lab 3
    lab4_notes.md              ← notas pessoais Lab 4
    lab5_notes.md              ← notas pessoais Lab 5
    lab6_notes.md              ← notas pessoais Lab 6
    concepts.md                ← conceitos-chave aprendidos
    troubleshooting.md         ← erros encontrados e soluções
```

---

## Configurações AWS (preencher na Fase 0)

```
AWS Account ID  : ___________________________
Region          : us-east-1
S3 Bucket       : finance-datalake-___________  (substituir pelo nome único)
Glue Database   : finance_catalog
Athena Database : finance
IAM Role Glue   : GlueLabRole
```

---

## Controle de custos

| Serviço | Free Tier | Limite Mensal | Gasto Acumulado |
|---------|-----------|---------------|-----------------|
| S3 Storage | 5 GB | — | $0 |
| S3 Requests | 20.000 GET / 2.000 PUT | — | $0 |
| Athena | — | $5/TB escaneado | $0 |
| Glue Catalog | 1M objetos | — | $0 |
| Glue Job | 1 DPU-hora/mês grátis | — | $0 |
| EventBridge | 14M eventos/mês grátis | — | $0 |
| Lambda | 1M invocações/mês grátis | — | $0 |
| **TOTAL** | | | **$0** |

> Dica: crie um billing alarm no CloudWatch para $5 — se passar disso, algo deu errado.

---

## Links úteis

- [AWS Free Tier](https://aws.amazon.com/free/)
- [AWS Skill Builder (labs guiados gratuitos)](https://skillbuilder.aws)
- [Athena pricing](https://aws.amazon.com/athena/pricing/)
- [Glue pricing](https://aws.amazon.com/glue/pricing/)
- [AWS Workshops](https://workshops.aws)
- [Documentação Glue PySpark](https://docs.aws.amazon.com/glue/latest/dg/aws-glue-programming-python.html)
- [Athena SQL Reference](https://docs.aws.amazon.com/athena/latest/ug/ddl-sql-reference.html)
