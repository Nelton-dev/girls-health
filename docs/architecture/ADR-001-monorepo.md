# ADR-001: Monorepo

- **Status:** Aprovada — 2026-11-30
- **Contexto:** Girls Health tem três camadas (Flutter, React, Supabase) que partilham o mesmo contrato de dados. O repositório actual contém apenas o template React.

## Decisão

Utilizar um **monorepo** com a seguinte estrutura:

```
girls-health/
├── apps/
│   ├── mobile/       # Flutter (produto principal)
│   └── dashboard/    # React (área institucional)
├── supabase/         # migrations, edge functions, config
├── docs/
│   ├── architecture/ # ADRs + data-dictionary
│   ├── design/
│   └── requirements/
└── [configs raiz]    # git, ci, lint compartilhado
```

## Alternativas consideradas

| Alternativa | Porquê rejeitada |
|---|---|
| Multirepo (repo Flutter separado) | Deriva de contrato: schema Supabase + RLS mudam em sincronia com as duas aplicações; mudanças atómicas impossíveis entre repos |
| Repo só Flutter + dashboard noutro | Idem; custo de CI e revisão duplicada |

## Consequências

- **Positivas:** mudanças de schema atómicas com os dois clientes; uma só fonte de verdade (`supabase/migrations` + `docs/architecture/data-dictionary.md`); CI única.
- **Negativas:** toolchains mistas (Dart + Node) — mitigado por `.gitignore` dedicado e estrutura `apps/` isolada; repo maior.
- O template React actual mantém-se na raiz até à **Fase 5**, quando migra para `apps/dashboard/`.

## Regras de layout

- Nada de código de um app no directório do outro.
- Artefactos de build nunca commitados (`.gitignore` já cobre `build/`, `.dart_tool/`, `dist/`).
- Segredos nunca no repo (`.env*`, `key.properties`, `*.jks`, `*.keystore` ignorados).
