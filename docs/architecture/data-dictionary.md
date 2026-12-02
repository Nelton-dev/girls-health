# Data Dictionary — Girls Health

- **Status:** Rascunho para revisão — 2026-11-30
- **Âmbito:** Contrato canónico de dados partilhado por **Flutter (app)**, **Supabase (backend)** e **React (dashboard)**.
- **Fonte de verdade de schema:** `supabase/migrations/` (a criar). Este documento descreve o contrato; em divergência, a migration + esta doc devem ser corrigidas em conjunto.

## Convenções

- `id`: **uuid gerado no dispositivo** (offline-first) — `gen_random_uuid()` só como fallback servidor.
- Timestamps: `timestamptz`, UTC. Escrita em formato ISO-8601.
- Todas as tabelas: `created_at`, `updated_at`, `deleted_at` (soft delete, ADR-003 §6), `client_version` (int, desempate LWW).
- RLS **activado em todas** (ADR-007). Coluna `user_id` em tabelas privadas = dono.
- IDs de negócio (datas, tipos) nunca são chaves de sync.

## Classificação

| Classe | Significado | Acesso Flutter | Acesso Dashboard |
|---|---|---|---|
| **PRIVADO** | Dados clínicos/pessoais da utilizadora | CRUD próprio (RLS dono) | **NUNCA** |
| **CONTEÚDO** | Material educativo publicado | SELECT (publicado) | CRUD (gestão) |
| **INSTITUCIONAL** | Escolas/administrativos | NUNCA | CRUD (admin) |
| **AGREGADO** | Estatísticas anónimas | NUNCA | Só via RPC (ADR-006) |
| **AUDITORIA** | Registos de consentimento/uso | INSERT próprio | NUNCA (só via agregação) |

---

## 1. Tabelas PRIVADO (Flutter ⇄ Supabase)

### `profiles`
| Campo | Tipo | Notas |
|---|---|---|
| id | uuid PK | = auth.users.id |
| display_name | text | nome/alcunha — não é nome legal completo |
| birth_year | int | **ano** de nascimento (ADR-005 §2) — não data exacta |
| language | text | default `pt-MZ` |
| onboarding_completed | bool | |
| cycle_avg_length | int | default 28 — usado em previsões |
| cycle_avg_duration | int | duração média da menstruação (dias) |
| reminder_settings | jsonb | preferências de alertas (ADR-008 §4) |

*Sem: escola, contacto do responsável, localização.*

### `cycle_entries`
| Campo | Tipo | Notas |
|---|---|---|
| id | uuid PK | gerado no dispositivo |
| user_id | uuid FK | RLS dono |
| start_date | date | primeiro dia da menstruação |
| end_date | date NULL | último dia registado |
| flow_intensity | text NULL | leve/moderado/intenso |
| notes | text NULL | **append-only** — ver ADR-003 §5 |

*Previsões (fase, próxima, fértil, atraso) são **calculadas no cliente** a partir destes registos — não são guardadas como verdade do servidor.*

### `diary_entries`
| Campo | Tipo | Notas |
|---|---|---|
| id | uuid PK | |
| user_id | uuid FK | |
| entry_date | date | |
| mood | text NULL | humor (enum de app) |
| pain_level | int NULL | 0–10 |
| pain_locations | text[] NULL | |
| food_notes | text NULL | |
| physical_activity | text NULL | |
| sleep_hours | numeric NULL | |
| free_notes | text NULL | texto livre da utilizadora |
| symptoms | jsonb NULL | lista estruturada |

**Append-only.** Texto livre é dado sensível — nunca sai do escopo PRIVADO.

> **Demo offline (ADR-009):** no app Flutter actual, o diário vive numa única tabela drift local `daily_moods` (humor, hidratação, fluxo, sintomas, sinais de alerta, notas), com um registo por dia. É o embrião de `diary_entries` + `symptom_logs` + `hydration_logs`; o mapeamento é feito quando o sync entrar (fase 2/3).

### `symptom_logs`
| Campo | Tipo | Notas |
|---|---|---|
| id | uuid PK | |
| user_id | uuid FK | |
| logged_at | timestamptz | |
| symptom_code | text | vocabulário controlado (enum) |
| severity | int | 1–5 |
| context | text NULL | ex.: "antes da menstruação" |

### `hydration_logs`
| Campo | Tipo | Notas |
|---|---|---|
| id | uuid PK | |
| user_id | uuid FK | |
| log_date | date | |
| glasses | int | meta diária em `profiles.reminder_settings` |

*Estado substituível → LWW (ADR-003 §5).*

### `consent_records` (AUDITORIA)
| Campo | Tipo | Notas |
|---|---|---|
| id | uuid PK | |
| user_id | uuid FK | |
| consent_type | text | ex.: `parental`, `privacy_policy`, `terms` |
| granted | bool | revogação = novo registo `granted=false` |
| method | text | `otp_code`, `parent_code`, `self_declared` |
| policy_version | text | versão da política aceite |
| recorded_at | timestamptz | **nunca editável** (append-only) |

## 2. Tabelas CONTEÚDO (Flutter SELECT ⇄ dashboard CRUD)

### `content_categories`
| Campo | Tipo | Notas |
|---|---|---|
| id | uuid PK | |
| slug | text UNIQUE | ex.: `saude-menstrual`, `nutricao`, `anemia`… (10 temas do PDF) |
| title_pt | text | |
| sort_order | int | |

### `content`
| Campo | Tipo | Notas |
|---|---|---|
| id | uuid PK | |
| category_id | uuid FK | |
| title | text | |
| summary | text | |
| body_md | text | markdown |
| language | text | `pt-MZ`, `sw`, … |
| media_urls | jsonb | imagens locais/CDN |
| status | text | `draft` → `in_review` → `approved` → `published` (**ADR-008 §2**) |
| reviewed_by | uuid NULL | **exigido se `published`** — constraint SQL |
| reviewed_at | timestamptz NULL | |
| reviewed_by_role | text NULL | ex.: `medico`, `enfermeiro` |
| version | int | alteração publicada volta a `in_review` |
| estimated_minutes | int | tempo de leitura (badge do mockup) |

### `assistant_kb`
| Campo | Tipo | Notas |
|---|---|---|
| id | uuid PK | |
| question | text | pergunta frequente |
| answer | text | resposta aprovada |
| sources | jsonb | referências validadas |
| language | text | |
| status | text | mesmo fluxo de `content` |
| reviewed_by / reviewed_at | | **obrigatório para `approved`** (ADR-008) |

## 3. Tabelas INSTITUCIONAL (dashboard CRUD)

### `institutions`
| Campo | Tipo | Notas |
|---|---|---|
| id | uuid PK | |
| name | text | ex.: "Escola Secundária de Nametil" |
| type | text | `escola`, `instituto`, `centro-juvenil`… |
| district / province | text | |
| active | bool | |

### `institution_admins`
| Campo | Tipo | Notas |
|---|---|---|
| institution_id | uuid FK | |
| user_id | uuid FK | auth.users.id do **admin** |
| role | text | `admin`, `viewer` |

*Usado por `get_institution_stats` para validar membership (ADR-007 §3.4).*

## 4. Tabelas de uso / agregação

### `usage_events` (INSERT pelo Flutter; SELECT negado a todos os clientes)
| Campo | Tipo | Notas |
|---|---|---|
| id | uuid PK | |
| user_id | uuid FK | usado só para contagem distinta **interna** |
| event_type | text | `content_view`, `search`, `assistant_qa`, `app_open` |
| content_id | uuid NULL | |
| metadata | jsonb | sem texto livre, sem dados clínicos |
| occurred_at | timestamptz | |

**O dashboard nunca lê esta tabela directamente** — apenas RPCs agregadas com k=10 (ADR-006).

## 5. RPCs (funções) — ver ADR-007 §3

| Função | Retorna | Notas |
|---|---|---|
| `get_platform_stats()` | totais agregados | k-anonimato aplicado |
| `get_institution_stats(institution_id)` | agregados da escola | valida membership + k=10 |
| `get_content_performance(...)` | uso agregado de conteúdo | ranking de temas |

Nenhuma retorna `user_id`, datas individuais ou texto livre.

## 6. Regras de sync (resumo — ADR-003)

| Regra | Valor |
|---|---|
| Push | UPSERT idempotente por `id` + `client_version` |
| Retry | backoff exponencial + jitter, fila persistente |
| Conflitos | append-only: tudo aceite; estado: LWW; conteúdo: servidor autoritativo |
| Eliminação | tombstone `deleted_at` (90 dias) |
| Pull | incremental por `updated_at` + reconciliação semanal |

## 7. Mapa Flutter (features) → tabelas

| Feature Flutter | Tabelas |
|---|---|
| Registo/perfil | `profiles`, `consent_records` |
| Ciclo/calendário | `cycle_entries` (+ cálculo local) |
| Diário | `diary_entries` |
| Sintomas | `symptom_logs` |
| Hidratação | `hydration_logs` |
| Biblioteca | `content`, `content_categories` (SELECT) |
| Assistente | `assistant_kb` (SELECT) + `usage_events` (INSERT) |
| Alertas | `profiles.reminder_settings` + notificações locais |

Dashboard (React): `content*`, `assistant_kb`, `institutions*` (CRUD) + RPCs de agregação.
