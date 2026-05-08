# Troubleshooting — Erros encontrados e soluções

> Documenta erros reais encontrados durante os labs.
> Útil para não repetir o mesmo erro e para revisitar quando necessário.

---

## Como usar este arquivo

Quando encontrar um erro:
1. Identifica o lab e o passo
2. Cola a mensagem de erro exata
3. Descreve o que estava tentando fazer
4. Anota a causa (depois de descobrir)
5. Anota a solução

---

## Template

```
### [Lab X — Passo Y] Título do erro

**Data:** ___________
**Mensagem de erro:**
```
(cole o erro aqui)
```

**O que estava tentando fazer:**


**Causa:**


**Solução:**


---
```

---

## Erros conhecidos comuns (para referência)

### [Lab 1] "BucketAlreadyExists" ao criar S3 bucket

**Causa:** Nome de bucket S3 é global — outro usuário AWS já usou esse nome.  
**Solução:** Adicionar sufixo único ao nome, ex: `finance-datalake-artur-2025` ou com os últimos dígitos do account ID.

---

### [Lab 2] "Query not supported..." no Athena

**Causa:** Output location não configurado antes de executar queries.  
**Solução:** Athena → Settings → Manage → configurar S3 output location antes de qualquer query.

---

### [Lab 2] MSCK REPAIR TABLE não encontra partições

**Causa:** Arquivos não estão no formato `year=YYYY/month=MM/` exato.  
**Solução:** Verificar prefixes no S3 — precisam ser exatamente `year=2025/month=01/` (com zero à esquerda no mês).

---

### [Lab 4] Crawler termina mas não cria tabela

**Causa:** IAM Role não tem permissão de `glue:CreateTable` no Data Catalog.  
**Solução:** Verificar que a role tem `AWSGlueServiceRole` managed policy. Essa policy inclui permissões de Catalog.

---

### [Lab 5] Glue Job falha com "Access Denied" no S3

**Causa:** IAM Role do job não tem permissão de leitura/escrita no bucket.  
**Solução:** Adicionar `AmazonS3FullAccess` temporariamente para debug, depois restringir para o bucket específico.

---

### [Lab 5] Glue Job falha com "No module named 'awsglue'"

**Causa:** Tentando executar o script localmente fora do ambiente Glue.  
**Solução:** Scripts Glue precisam rodar dentro do ambiente Glue (console ou via `aws glue start-job-run`). Para desenvolvimento local, usar `--local` mode com AWS Glue Libraries instaladas.

---

### [Lab 6] EventBridge trigger não dispara o Glue Job

**Causa:** IAM Role do EventBridge não tem permissão `glue:StartJobRun`.  
**Solução:** Criar IAM Role para o EventBridge com policy `AWSGlueServiceRole` ou policy custom com `glue:StartJobRun`.

---

## Seus erros

(adicionar aqui conforme for encontrando)
