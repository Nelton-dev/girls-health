# ADR-006: Anonimização e prevenção de identificação indirecta

- **Status:** Aprovada — 2026-11-30
- **Contexto:** O painel escolar mostra estatísticas (nº de utilizadoras, temas pesquisados, frequência). Em escolas pequenas, **grupos pequenos identificam indivíduos** (ex.: "1 utilizadora, 14 anos, tema: gravidez" = identificação directa na prática).

## Decisão

### 1. Princípio: agregação obrigatória, nunca micro-dados

- O dashboard **nunca** recebe linhas individuais — só funções/vistas de agregação (ADR-007).
- Nenhuma estatística é servida com dimensões que permitam reidentificação.

### 2. Regra de grupo mínimo (k-anonimato)

- **Limiar padrão: k = 10.** Qualquer corte agregado com **menos de 10 indivíduos** é **suprimido** ("—" / "dados insuficientes"), não mostrado como valor exacto.
- Exemplos de cortes respeitados: escola, tema, faixa etária, semana.
- Aplicado **na função de agregação** (servidor), não no cliente — impossível contornar chamando a RPC com outros parâmetros.

### 3. Regras de supressão e agrupamento

| Regra | Detalhe |
|---|---|
| Supressão em células pequenas | Contagem < k → suprimir valor (§2) |
| Supressão em totais | Se suprimir células, totais também não podem ser derivados por subtração → arredondar/omitir totais quando detetam células suprimidas |
| Arredondamento | Contagens exibidas arredondadas (ex.: múltiplos de 5) quando < 50 |
| Datas | Agregar por semana/mês — nunca dia exacto em cortes pequenos |
| Faixas etárias | Só faixas (ex.: 13–15, 16–18) — nunca idade única |
| Temas | Contagens por tema ok; nunca "pesquisa X do usuário Y" |

### 4. Limites por tipo de métrica

- **Nº de utilizadoras activas:** contagem distinta — permitida (não é atributo sensível isolado), sujeita a arredondamento em escolas pequenas.
- **Temas mais pesquisados:** ranking agregado por escola/global, suprimindo células < k.
- **Frequência de utilização:** distribuições agregadas (sem individuação).
- **Nunca no dashboard:** dias exactos de menstruação, notas de diário, sintomas individuais, registos de humor, texto livre, dados de conteúdo do assistente por utilizadora.

### 5. Diferenciação de papéis

- Os agregados servidos ao dashboard **não são reutilizáveis** para reconstruir micro-dados (§2–4).
- Contagens muito pequenas mesmo em nível global (ex.: < k utilizadoras na plataforma toda) também suprimidas — evita inferência por exclusão.

### 6. Reidentificação proibida

- Contractualmente e tecnicamente: o admin **não tem acesso** a tabelas privadas (ADR-007) — não há caminho para cruzar agregados com individuais.
- Exportações de relatório herdam as mesmas supressões.

## Alternativas consideradas

- **k = 5:** demasiado baixo para contexto escolar pequeno (Moçambique: turmas de 40–60, mas subgrupos por tema/idade fácil de partir).
- **k = 20:** mais seguro, mas destrói utilidade em escolas pequenas → **k = 10** é compromisso aprovado; configurável por feature flag se a revisão jurídica pedir mais.
- **Diferencial privacy:** mais forte, mas complexidade e ruído desnecessário para o caso de uso (painel agregado) → k-anonimato + supressão cobre o risco.

## Consequências

- Funções de agregação testadas com casos-limite (escola com 3 utilizadoras → tudo suprimido).
- ADR-007 deve garantir que o `dashboard_admin` só executa estas funções.
- UI do dashboard preparada para mostrar "dados insuficientes" sem quebrar layout.
