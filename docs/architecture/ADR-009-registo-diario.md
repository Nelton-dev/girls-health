# ADR-009: Registo diário e sintomas (offline, local)

- **Status:** Aprovada — 2026-12-02 (fase 2, demo)
- **Contexto:** A fase 2 introduz o diário íntimo com fluxo, humor, sintomas e notas. É o tipo de dado mais sensível da app: pode revelar saúde menstrual, gravidez, violência ou sofrimento mental. Ao mesmo tempo, a app tem de continuar útil offline e a escola/dashboard nunca pode receber dados individuais (ADR-006/007).

## Decisão

### 1. Um registo por dia, local

O diário usa a tabela drift local `daily_moods`, alargada na versão 2 do schema:

| Campo | Tipo | Notas |
|---|---|---|
| `day` | date | chave de facto; um registo por dia (normalizado à meia-noite) |
| `score` | int 0–4 | humor (já existia no Início) |
| `glasses_of_water` | int 0–20 | hidratação (já existia) |
| `flow` | int 0–4 | 0 sem fluxo, 1 manchas, 2 ligeiro, 3 médio, 4 forte |
| `symptoms_json` | text (JSON) | ids do catálogo de sintomas |
| `alert_signs_json` | text (JSON) | ids do catálogo de sinais de alerta |
| `notes` | text NULL | notas livres, opcionais |
| `updated_at` | datetime NULL | auditoria local |

- **Migração v1→v2:** `ALTER TABLE` aditivo (`flow`, `symptoms_json`, `alert_signs_json`, `notes`, `updated_at`), sem perda de dados.
- **Upsert manual** (`soft delete` + insert) mantém o comportamento simples e testável do resto da BD local.
- O mini-card de humor/hidratação do Início (`upsertMood`) **preserva** fluxo, sintomas, alertas e notas — nunca apaga o diário.

### 2. Catálogo fechado de sintomas e sinais

- Sintomas e sinais são **ids estáveis** definidos em `diary/diary_logic.dart` (Dart puro), agrupados em corpo / humor e energia / outros.
- Ids em inglês técnico (`cramps`, `fatigue`, …) e rótulos em pt-MZ — prontos para i18n e para o vocabulário controlado do backend (`symptom_code`).
- Listas JSON desconhecidas ou corrompidas são ignoradas na leitura (`decodeIds` devolve vazio), nunca rebentam a UI.

### 3. Sinais de alerta = orientação, nunca diagnóstico

- Incluem dor incapacitante, sangramento que enche um penso em <1 h, febre ≥38 °C, desmaio, corrimento anormal, sangramento na gravidez e amenorreia ≥3 meses.
- Ao marcar qualquer sinal, a UI mostra **encaminhamento explícito**: *"Isto não é um diagnóstico. Procura um centro de saúde ou um profissional de saúde."*
- Nenhuma combinação de sintomas produz uma "doença provável" ou pontuação de risco. A app não substitui avaliação clínica (ADR-008 §1/§4).

### 4. Privacidade

- Dados **só locais** nesta fase (ADR-003/004). Não há envio para Supabase nem exposição ao dashboard.
- O ecrã do diário diz, de forma visível: *"O teu diário fica só neste telemóvel. A escola nunca vê estes registos."*
- O dashboard institucional continua limitado a agregados com k=10 (ADR-006); não existe RPC nem rota que devolva diários individuais.

### 5. UI

- Nova aba **Diário** (5.ª tab) e atalhos "Sintomas" / "Diário íntimo" no Início.
- Navegação por dia (até hoje), gravação explícita, confirmação e histórico dos últimos 30 dias.
- O histórico mostra apenas data, humor, fluxo, contagem de sintomas e presença de alerta — sem expor notas de outros dias na lista.

## Alternativas consideradas

- **Tabelas separadas `diary_entries` + `symptom_logs` já na demo:** rejeitado — mais complexidade de migração/sync sem benefício imediato; o schema local é mapeável mais tarde.
- **Campo de texto para sintomas:** rejeitado — impossibilita agregação futura e aumenta risco de dados livres identificáveis.
- **Mostrar "possível diagnóstico" a partir dos sintomas:** rejeitado — viola ADR-008 e é perigoso em saúde.
- **Guardar notas no dashboard:** rejeitado — dados privados; a escola só vê agregados.

## Consequências

- Ao introduzir sync (fase 2/3), mapear: `day → entry_date`, `score → mood`, `flow → flow_intensity`, `symptoms_json → symptoms`, `alert_signs_json → symptoms/alertas`, `notes → free_notes`; manter semântica append-only/soft-delete do ADR-003.
- Testes obrigatórios: catálogos sem ids duplicados, serialização tolerante, preservação de campos no upsert de humor, ordenação do histórico.
- Checklist de disclaimers (ADR-008 §4) passa a incluir o ecrã Diário.
