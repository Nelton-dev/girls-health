# Girls Health — Backend partilhado (Supabase)

PostgreSQL + Authentication + Row Level Security + sincronização.

## Estrutura (a criar nas fases seguintes)

```
supabase/
├── migrations/    # SQL: schema + RLS (fonte de verdade)
├── functions/     # Edge Functions: assistente, agregação de estatísticas
├── seed.sql       # dados iniciais (apenas, ex.: primeiro admin via procedimento manual)
└── config.toml
```

## Regras

- RLS activado em **todas** as tabelas (default deny)
- Separação rigorosa: dados privados das raparigas ≠ dados institucionais
- Estatísticas escolares apenas via funções `SECURITY DEFINER` (ver ADR-006 e ADR-007)
- Primeiro administrador: **procedimento manual controlado** — nunca
  credenciais fixas no código (ver ADR-007)

Estado: **não iniciado** — schema draft é da Fase 0/1.
