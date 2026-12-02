# Checklist de disclaimers (ADR-008 §4) — QA da demo

Estado por ecrã/feature do app Flutter. Marcar ✅ quando presente e visível;
❌ quando em falta. Rever antes da demo (Dia 4).

| # | Ecrã/feature | Disclaimer obrigatório | Estado | Onde no código |
|---|---|---|---|---|
| 1 | Início — cartão do ciclo | estimativas ≠ diagnóstico ≠ contracepção | ✅ | `features/home/widgets/cycle_card.dart` (nota ADR-008) |
| 2 | Início — dica/artigos | conteúdo educativo revisto | ✅ | `features/home/home_page.dart` (rodapé) |
| 3 | Calendário — fases previstas | estimativas ≠ diagnóstico ≠ contracepção | ✅ | `features/calendar/calendar_page.dart` (bloque de legenda) |
| 4 | Aprender — biblioteca | conteúdo educativo **revisto** ("validado" só após fluxo de revisão) | ✅ | `features/learn/learn_page.dart` (nota ADR-008) |
| 5 | Perfil — modo demo | modo educativo + não substitui profissionais | ✅ | `features/profile/profile_page.dart` (aviso amarelo) |
| 6 | Perfil — privacidade | dados locais, escola nunca vê dados individuais | ✅ | `features/profile/profile_page.dart` |
| 7 | Diário/sintomas | não é diagnóstico; sinais de alerta → profissional | ✅ | `features/diary/diary_page.dart` (aviso de privacidade + bloco de sinais de alerta) |
| 8 | Assistente | não substitui consulta | ❌ | Fase 2 (assistente) |
| 9 | Registo geral/consentimento | política + modo educativo (ADR-005) | ❌ | Fluxo de registo (fase posterior) |

## Regras de linguagem (§1) — verificação manual

- [x] Nenhum texto afirma grávida/não grávida.
- [x] Nenhum texto afirma evitar/previne gravidez.
- [x] Previsões sempre com palavra "estimativa/prevista", nunca "certo".
- [x] Atraso apresentado com encaminhamento, nunca com causa diagnóstica.
- [x] Janela fértil rotulada como "estimada".
- [x] Copy da biblioteca usa "revisto", não "validado por especialistas"
      (fluxo de revisão clínica ainda não correu — ADR-008 §2).

## Dashboard (institucional)

- [x] Nenhuma página mostra dados individuais de menstruação (ADR-006).
- [x] Células agregadas com <10 utilizadores mostram "—" (supressão k=10).
- [x] Dados marcados como demonstração.
