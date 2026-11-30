# ADR-007: RLS, funções SECURITY DEFINER e administração

- **Status:** Aprovada — 2026-11-30
- **Contexto:** Separação rigorosa entre dados privados das raparigas (Flutter) e dados institucionais (dashboard). Erros em funções `SECURITY DEFINER` são a via clássica de bypass de RLS — exigem revisão cuidadosa.

## Decisão

### 1. Modelo de papéis

| Papel | Origem | Acesso |
|---|---|---|
| `anon` | sem login | nada (só OTP de autenticação) |
| `authenticated` (rapariga) | Flutter, Email OTP | **apenas os próprios registos** (RLS `auth.uid() = user_id`) + leitura de conteúdo publicado |
| `dashboard_admin` | React, Email OTP + claim | **apenas** funções de agregação + gestão de conteúdo + gestão de instituições |
| `service_role` | server-side apenas | **nunca** em cliente (nem Flutter nem React) |

- Role do admin: `app_metadata.role = 'dashboard_admin'` (não editável pelo utilizador — só via admin do Supabase).
- RLS **activado em 100% das tabelas**, default deny (sem policy = sem acesso).

### 2. Matriz de policies (resumo)

| Tabela | authenticated (rapariga) | dashboard_admin |
|---|---|---|
| `profiles`, `cycle_entries`, `diary_entries`, `symptom_logs`, `hydration_logs`, `consent_records` | `ALL` só com `auth.uid() = user_id` | **nenhuma policy** → negado |
| `usage_events` | `INSERT` próprio (anónimo na leitura) | **nenhuma** → negado |
| `content`, `content_categories`, `assistant_kb` | `SELECT` (publicado) | `ALL` (gestão) |
| `institutions`, `institution_members` | **nenhuma** | `ALL` |
| vistas/agregados | não expostas | só via RPC (§3) |

Ver `docs/architecture/data-dictionary.md` para a matriz completa por tabela.

### 3. Funções SECURITY DEFINER — checklist obrigatório

Toda função `SECURITY DEFINER` nova passa por este checklist **antes de commit** (registado em review):

1. **`search_path` fixado:** `SET search_path = public, pg_temp` (ou esquema dedicado) — impedir hijack via objetos no path do chamador.
2. **Owner mínimo:** a função deve ser owned por role **sem** acesso directo a tabelas privadas além do necessário (ideal: role dedicada `stats_definer` sem LOGIN).
3. **Validação de permissões DENTRO da função:** `auth.jwt() -> 'app_metadata' ->> 'role' = 'dashboard_admin'` verificado explicitamente no corpo — não depender só do GRANT/REVOKE (defesa em profundidade).
4. **Membership institucional validado:** para métricas por escola, a função verifica que a instituição existe e que o chamador tem acesso a ela (tabela `institution_admins`) — nunca aceitar `institution_id` sem validação.
5. **Parâmetros validados:** tipos, ranges, `NULL` handling; entrada do utilizador nunca entra em SQL dinâmico sem parametrização.
6. **Retorno mínimo:** só agregados; **nunca** `record` com `user_id`, datas individuais ou texto livre (ADR-006).
7. **Supressão aplicada dentro da função:** regra k=10 (ADR-006) no retorno — o cliente não pode pedir o valor exacto.
8. **SECURITY INVOKER quando possível:** usar `SECURITY INVOKER` + policies para tudo o que não exija elevação; `DEFINER` só quando comprovadamente necessário (agregação cross-user).
9. **Revogação de EXECUTE:** `REVOKE ... FROM PUBLIC; GRANT EXECUTE` apenas aos roles necessários.
10. **Testes de regressão:** tentativas de bypass (role errado, parâmetro manipulado, função chamada por authenticated) devem falhar — automatizar no CI de migrations.

**Funções previstas (inicial):**
- `get_platform_stats()` → globais (k-anonimato aplicado)
- `get_institution_stats(institution_id uuid)` → validação §4 membership + k=10
- `get_content_performance(...)` → uso agregado de conteúdo
- Nenhuma função retorna linha individual de dados privados.

### 4. Administração — primeiro admin (decisão 8 aprovada)

- **Nunca** credenciais fixas no código, seed ou migrations (`admin@...`/password hardcoded proibido).
- **Procedimento manual controlado:**
  1. Criar utilizador normal via fluxo OTP padrão (como qualquer utilizador).
  2. Um humano com acesso ao **Supabase Dashboard** (ou CLI autenticada) define `app_metadata.role = 'dashboard_admin'` desse utilizador — passo auditável, feito uma vez.
  3. Registar em `docs/architecture/` quem/ quando (sem segredos).
- Acesso de **superadmin ao Supabase** é credencial humana (gestor de projecto), fora do repo.
- Alterações de role futuras seguem o mesmo passo manual (nunca via app).

### 5. Higiene de migrations

- Toda migration com RLS inclui teste de bypass no mesmo PR.
- `GRANT` explícito por tabela/role — sem grants genéricos a `authenticated` além do necessário.
- Revisão humana obrigatória de qualquer `SECURITY DEFINER` (checklist §3).

## Alternativas consideradas

- **Vistas materializadas + refresh cron** para agregados (em vez de funções): complementar se performance exigir — mantém-se como optimização futura, não muda o modelo de segurança.
- **Service role no dashboard:** rejeitado — daria acesso total a dados privados; violaria a separação.
- **Admin via app Flutter:** rejeitado — dashboard é a área institucional.

## Consequências

- Checklist §3 vira item de PR obrigatório (documentar em CONTRIBUTING/CI).
- Testes E2E de segurança na Fase 7: autenticar como rapariga e como admin e tentar acessos cruzados (devem falhar).
- `institution_admins` é pré-requisito de `get_institution_stats` (entrar no data-dictionary).
