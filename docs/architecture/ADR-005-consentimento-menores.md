# ADR-005: Consentimento e protecção de utilizadoras menores de idade

- **Status:** Aprovada — 2026-11-30
- **Contexto:** Público-alvo: raparigas estudantes de escolas secundárias — majoritariamente **menores de idade**. Dados de saúde sexual/reprodutiva são dados sensíveis (RGPD/PDPM Moçambique, princípios do ODS 5).

## Decisão

### 1. Faixa etária e consentimento

| Idade | Registo | Consentimento |
|---|---|---|
| ≥ 18 anos | Registo livre | Próprio |
| < 18 anos | Registo com **ano de nascimento** (não data exacta — ver §2) | **Do responsável legal**, capturado de forma prática |

**Mecanismo de consentimento (menores):**
1. Durante o registo, a app pergunta: "Tens menos de 18 anos?"
2. Se sim: fluxo de consentimento do responsável — inicialmente **code-based**: a app gera um código; o responsável introduz o código na app (ou aprova por link/email OTP enviado ao responsável). Sem consentimento → conta com **modo educativo limitado** (biblioteca sem registo de dados pessoais/clínicos), ou não cria conta.
3. O registo do consentimento (timestamp, método, versão da política) é guardado em `consent_records` — **auditável, nunca editável**, eliminável apenas com a conta.
4. Revogação: o responsável ou a utilizadora pode revogar → suspensão de novos dados clínicos + fluxo de eliminação (ADR-004 §4).

*Implementação inicial pode ser simplificada (consentimento assinalado + política aceite), mas o modelo de dados fica preparado para o código de responsável — decidir na Fase 2 com a equipa jurídica/comunitária.*

### 2. Minimização de dados

- **Não recolher:** nome completo, data de nascimento exacta, escola no perfil da rapariga, contacto do responsável no perfil clínico, localização.
- Idade representada como **ano de nascimento** ou faixa etária (suficiente para contexto clínico; impede identificação).
- Afiliação institucional: **nunca** associar `user_id` → escola de forma individualizável no dashboard (ver ADR-006 — só agregados).
- Dados clínicos só existem se a rapariga os criar activamente (nada de inferência automática).

### 3. Conteúdo e linguagem

- Aviso permanente: a app é **educativa e de apoio, não substitui profissional de saúde** (ADR-008).
- Conteúdo sensível (violência de género, gravidez precoce, IST) com aviso de contexto seguro e acesso rápido a linhas de ajuda locais.
- Nudges nunca alarmistas nem estigmatizantes (identidade visual "dignified" do DESIGN.md).

### 4. Partilha com terceiros

- **Zero** analytics publicitários, zero SDKs de terceiros para rastreamento.
- Estatísticas institucionais apenas agregadas e anónimas (ADR-006).
- Nenhum dado de menores é partilhado com a escola de forma identificável — nem para "acompanhamento pedagógico".

### 5. Transparência

- Política de privacidade em pt-MZ simples e legível (versão resumida visual dentro da app + completa no dashboard/site).
- Ecrã "Os teus dados": o que é guardado, onde, como exportar (ADR-003 §7) e eliminar (ADR-004 §4).

## Alternativas consideradas

- **Sem registo de idade:** impossível — consentimento e contexto clínico exigem-no.
- **Data de nascimento exacta:** rejeitado por minimização (§2).
- **Consentimento só do responsável:** impraticável offline/em contextos de baixa literacia digital → haverá sempre modo limitado sem conta.

## Consequências

- UX de registo tem dois ramos (adulto/menor) — desenhar com cuidado na Fase 2.
- `consent_records` entra no data-dictionary como tabela de auditoria.
- Revisão jurídica da política antes da distribuição do APK (Fase 4).
