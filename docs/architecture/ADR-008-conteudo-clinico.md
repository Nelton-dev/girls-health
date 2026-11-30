# ADR-008: Previsões menstruais, conteúdo clínico e assistente

- **Status:** Aprovada — 2026-11-30
- **Contexto:** A app calcula previsões do ciclo e responde perguntas de saúde. Dois riscos: (1) apresentar estimativas como certezas/diagnóstico/contracepção; (2) apresentar conteúdo educativo como "informação clínica validada" sem revisão de profissionais competentes.

## Decisão

### 1. Previsões ≠ diagnóstico ≠ contracepção (ajuste 6 obrigatório)

**Regra de linguagem em toda a app (UI, conteúdo, assistente):**

- Previsões do ciclo são sempre rotuladas como **estimativas** baseadas no histórico da utilizadora — nunca como certeza.
- **Proibido** qualquer afirmação do tipo:
  - "Estás grávida" / "Não estás grávida" (o app não diagnostica);
  - "Isto evita gravidez" / "Podes confiar em não engravidar" (não é método contraceptivo);
  - interpretação de atraso como diagnóstico (atraso pode ter N causas — incluir aviso sempre que atraso > X dias sugerir pesquisa de causa clínica, com encaminhamento).
- **Sempre visível no ecrã do ciclo:** nota tipo *"As previsões são estimativas e não substituem aconselhamento médico. Não uses esta app para planeamento contraceptivo."* (já existe esboço no `code.html` — "As previsões são estimativas baseadas nos teus registos." — reforçar com a parte contraceptiva).
- Período fértil apresentado como **janela estimada**, com o mesmo disclaimer.
- Se sinais de alerta (dor severa, sangramento muito intenso, atraso com testes positivos, etc.) → **encaminhamento explícito para profissional de saúde** — nunca gestão de "caso clínico" pela app.

**Implementação:**
- Componente `PredictionDisclaimer` obrigatório em todos os ecrãs com previsões (checklist de UI).
- String centralizada (i18n) para consistência — não copiar/colar texto solto.

### 2. Conteúdo educativo validado (ajuste 7 obrigatório)

**Biblioteca (`content`) — fluxo obrigatório:**

```
draft → in_review → approved → published
```

- Nenhum conteúdo vai a `published` sem:
  1. **Revisão clínica** por profissional competente (médico/enfermeiro/especialista em saúde pública) — campo `reviewed_by` + `reviewed_at` + `reviewed_by_role`;
  2. Revisão editorial (linguagem, adequação cultural/local — pt-MZ e línguas locais);
  3. Versão registada (`version`) — alterações a conteúdo publicado voltam ao fluxo.
- O dashboard gestiona este fluxo (campo de estado + revisão) — publicar sem `reviewed_by` **bloqueado** (constraint na BD: `status = 'published'` exige `reviewed_by IS NOT NULL`).
- Estado inicial da biblioteca: conteúdos só entram com revisão — **não usar "validado" em nenhum sítio sem que o fluxo tenha corrido** (o `code.html` diz "Informações validadas por especialistas" — esse claim só é verdadeiro após o fluxo; até lá, copy alternativa: "Conteúdo educativo revisto").

**Base do assistente (`assistant_kb`):**

- Mesmo fluxo de revisão que §2 (fontes citadas, revisão clínica obrigatória).
- Apenas itens `approved` entram no contexto do assistente.

### 3. Assistente virtual — limites rígidos

- **Base de conhecimento = `assistant_kb` (revisado)** — sem respostas inventadas fora da base.
- Toda resposta exibe: *"Informação educativa. Não substitui consulta com profissionais de saúde."*
- Perguntas fora da base → resposta padrão de encaminhamento (para profissional/linha de ajuda), nunca especulação.
- Sem interpretação individualizada de sintomas ("o teu caso indica...") — sempre informação geral.
- Registo mínimo de interacção para melhoria de conteúdo (sem expor texto a admins — ver ADR-006; se logado, apenas métricas agregadas de "pergunta sem resposta" para enriquecer a base).
- Modo offline: usa cópia local de `assistant_kb` aprovado — mesmo disclaimer.

### 4. Disclaimers obrigatórios (inventário)

| Ecrã/feature | Disclaimer |
|---|---|
| Ciclo/previsões/calendário | estimativas ≠ diagnóstico ≠ contracepção (§1) |
| Diário/sintomas | não é diagnóstico; sinais de alerta → profissional |
| Assistente | não substitui consulta (§3) |
| Biblioteca | conteúdo educativo revisto (§2) — "validado" só após fluxo |
| Registo geral | política + modo educativo (ADR-005) |

## Alternativas consideradas

- **Previsões silenciosas (sem disclaimer):** rejeitado — o risco de leitura como certeza é alto no público-alvo.
- **Assistente LLM livre:** rejeitado — alucinação em saúde é inaceitável; base revisada + guardrails.
- **"Validado por especialistas" desde logo:** rejeitado — marketing ahead of process; usar copy honesta até o fluxo correr (§2).

## Consequências

- Constraint SQL (`published` exige `reviewed_by`) — incluir na migration inicial do content.
- UI da Fase 3 (assistente/biblioteca) depende do fluxo de revisão do dashboard (Fase 6) — no MVP, seed de conteúdo revisado manualmente com revisão registada.
- Checklist de disclaimers entra no QA da Fase 4.
