# Girls Health — Dashboard Web (React)

**Área administrativa e institucional.** Não é uma versão web da aplicação móvel.

- Stack: React + TypeScript + Vite, Tailwind CSS 4, Motion for React,
  React Router, Lucide React, Recharts, Plus Jakarta Sans
- Estado: **por migrar** — o código React actual vive na raiz do repositório
  e será movido para aqui na Fase 5

## Responsabilidades

- Login administrativo (Supabase Auth, role `dashboard_admin`)
- Estatísticas **anónimas e agregadas** (nunca dados individuais)
- Relatórios e exportação
- Gestão de conteúdos (biblioteca, dicas, base do assistente)
- Acompanhamento de instituições/escolas

## Restrições rígidas

- **Nunca** implementar registo menstrual individual, diário ou sintomas
- **Nunca** ler dados privados das utilizadoras (garantido por RLS)
- Dados de escolas sempre **agregados e anónimos** (ver ADR-006)

Veja `docs/architecture/ADR-007-rls-permissoes.md`.
