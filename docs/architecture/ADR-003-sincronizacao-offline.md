# ADR-003: Estratégia de sincronização offline

- **Status:** Aprovada — 2026-11-30
- **Contexto:** A app deve funcionar 100% sem Internet e sincronizar quando houver ligação. Escola com acesso limitado é a norma, não a excepção.

## Decisão

Arquitectura de **sync orientada a fila (queue-based) com upsert idempotente e resolução de conflitos por regra por tabela.**

### 1. Modelo de dados de sync

Todas as tabelas sincronizadas têm:

| Coluna | Tipo | Função |
|---|---|---|
| `id` | uuid | **Gerado no dispositivo** (offline-first) — identidade estável |
| `user_id` | uuid | dono (RLS) |
| `created_at` | timestamptz | |
| `updated_at` | timestamptz | relógio lógico para pull |
| `deleted_at` | timestamptz NULL | **soft delete (tombstone)** — nunca apagamentos físicos durante sync |
| `client_version` | integer | versão incrementada por cada escrita local (desempate) |

### 2. Fila de sincronização (local)

Tabela `sync_queue` no SQLite:

```
id | table_name | record_id | operation (UPSERT|DELETE) | payload_json |
created_at | attempts | last_error | status (PENDING|IN_FLIGHT|FAILED|DONE)
```

- Toda escrita local acontece **primeiro no SQLite** e enfileira-se.
- O UI nunca espera pela rede (latência zero offline).

### 3. Idempotência

- **Push = UPSERT por `id`** (chave primária uuid do dispositivo). Repetir o mesmo push é inócuo — efeito exactamente o mesmo.
- Operações marcadas `DONE` só depois de ACK do servidor (HTTP 2xx).
- Número `client_version` permite ao servidor descartar envios antigos (ignora se `remote.client_version >= incoming`).

### 4. Repetição de operações falhadas (retry)

- Retry com **backoff exponencial + jitter** (1s, 2s, 4s… máx. 5 min).
- Falha transiente → `PENDING` com `attempts++`.
- Falha permanente (4xx, exceção de schema) → `FAILED` com `last_error` visível em "Estado de sincronização" (o utilizador pode forçar retry).
- **Nunca** perder a operação: a fila persiste entre arranques da app.
- Limite de tamanho da fila sem drenagem → alerta de diagnóstico (não silencioso).

### 5. Conflitos

| Tipo de tabela | Regra |
|---|---|
| **Append-only** (diário, sintomas, registos de ciclo) | Sem conflito — múltiplas inserções são todas válidas |
| **Estado substituível** (perfil, metas de hidratação do dia, definições) | **Last-Write-Wins** por (`updated_at`, `client_version`) |
| **Conteúdo remoto** (biblioteca, dicas) | O servidor é autoritativo — o cliente nunca escreve conteúdo publicado |

- Conflitos LWW desempates: `updated_at` igual → `client_version` maior; ainda empate → `id` do servidor vence (determinístico em ambos os lados).
- **Nunca merge silencioso de dados clínicos** — se um conflito não for resolvível por regra, prefere-se manter a versão local e registar o conflito em log para revisão.

### 6. Eliminações

- Eliminação local → **tombstone** (`deleted_at`), nunca remoção física.
- Push envia a operação `DELETE` → servidor marca `deleted_at` (soft delete).
- Pull propaga tombstones → o cliente remove da vista (o registo pode ficar no SQLite para auditoria até limpeza).
- **Limpeza de tombstones:** após N dias (90) com sync confirmado, o servidor pode arquivar; o cliente apaga físicamente apenas locais com tombstone confirmado.

### 7. Recuperação de dados

- **Pull incremental:** cursor `last_pulled_at` por tabela — baixa `updated_at > cursor`.
- **Reconciliação periódica:** pull completo (sem cursor) semanal ou quando detectada divergência (ex.: contagem local ≠ remota).
- **Reparação:** se um registo local tiver `sync_status` inconsistente, re-enfileira a partir do registo-fonte (o SQLite é a verdade local; o servidor é a verdade remota — reconciliação por regras acima).
- **Perda de dispositivo:** dados recriáveis a partir do Supabase no novo login (pull completo automático após autenticação).
- **Exportação manual:** opção "Exportar os meus dados" (JSON/CSV) como rede de segurança última.

### 8. Disparador de sync

- `connectivity_plus` deteta ligação → drena a fila (push) e faz pull.
- Sync periódico em foreground (ex.: 15 min) + no arranque da app.
- Backoff global quando offline (não tentar a cada tick).

## Alternativas consideradas

- **CRDTs / sync bidireccional complexo:** over-engineering para este domínio — regras por tabela cobrem 100% dos casos.
- **Last-Write-Wins global:** rejeitado para dados clínicos append-only (perderia registos de diário).
- **Escrita directa na rede (sem fila):** falha offline — inaceitável para o requisito central.

## Consequências

- `sync_queue` é infraestrutura crítica → testar idempotência e retry (Fase 2).
- Soft deletes em tudo → crescimento de dados; plano de arquivamento (§6).
- UI deve mostrar estado de sync de forma honesta ("por sincronizar", "falhou"), nunca esconder falhas.
