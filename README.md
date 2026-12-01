# Girls Health

Aplicação educativa de saúde menstrual para meninas, com foco em escolas em
Moçambique. **Modo demonstração** — offline-first, sem nuvem obrigatória.

## Componentes

| Componente | Pasta | Descrição |
|---|---|---|
| **App móvel (produto principal)** | `apps/mobile` | Flutter/Android — registo de ciclo, calendário, diário, sintomas, biblioteca educativa, assistente |
| **Dashboard institucional** | `apps/dashboard` | React + Vite — estatísticas **agregadas e anónimas**, relatórios, gestão de conteúdo |
| **Backend** | `supabase/` | Contratos Supabase (fase posterior) |
| **Documentação** | `docs/` | ADRs, dicionário de dados, design |

## Princípios inegociáveis

1. **O dashboard NUNCA vê dados individuais** — apenas agregados anónimos com
   supressão k=10 (grupos com <10 utilizadores mostram "—").
2. **Previsões ≠ diagnóstico ≠ contracepção** — avisos ADR-008 em todo o
   conteúdo sensível.
3. **Conteúdo clínico revisto por profissionais** antes de publicação.
4. **Paleta aprovada** (não os tokens Material 3): ver
   `docs/design/stitch_girls_health_mobile_dashboard/DIVERGENCIA-PALETA.md`.

## Setup

```bash
# Ambiente Flutter (Flutter 3.50, JDK 21, Android SDK 36)
source scripts/flutter-env.sh

# App móvel
cd apps/mobile && flutter pub get && flutter run

# Dashboard
cd apps/dashboard && npm install && npm run dev   # http://localhost:5173

# Análise/testes
cd apps/mobile && flutter analyze && flutter test
cd apps/dashboard && npm run build
```

## Build do APK

```bash
source scripts/flutter-env.sh
cd apps/mobile
flutter build apk --debug     # saída: build/app/outputs/flutter-apk/app-debug.apk
flutter build apk --release   # assinatura p/ distribuição (Dia 4)
```

## Estrutura do repositório

```
apps/mobile/     # Flutter — app Android
apps/dashboard/  # React — painel institucional
docs/architecture/  # ADR-001..008, dicionário de dados
docs/design/        # Direção visual + divergência de paleta
docs/requirements/  # Requisitos do concurso
scripts/        # flutter-env.sh (definir variáveis de ambiente)
supabase/       # Contratos de backend (fase posterior)
```
