# ADR-002: Stack tecnológica

- **Status:** Aprovada — 2026-11-30
- **Contexto:** Definir a stack completa das três camadas, com o APK Flutter como produto principal.

## Decisão

### 1. App Mobile — Flutter (produto principal)

| Camada | Tecnologia |
|---|---|
| Framework | Flutter + Dart |
| Distribuição | APK Android (sideload/loja) |
| Estado | **Riverpod** |
| Armazenamento local | **Drift + SQLite** (offline-first) |
| Navegação | go_router |
| Backend/sync | supabase_flutter |
| Rede | connectivity_plus |
| Sessão/segredos | flutter_secure_storage |
| Notificações | flutter_local_notifications (locais, funcionam offline) |
| Modelos | freezed + json_serializable |
| Datas/i18n | intl (pt-MZ + línguas locais) |
| Gráficos | fl_chart |

### 2. Dashboard Web — React (área institucional)

| Camada | Tecnologia |
|---|---|
| Framework | React 19 + TypeScript 6 + Vite 8 |
| Estilo | Tailwind CSS 4 |
| Animação | Motion for React (`motion`) |
| Routing | React Router 7 |
| Ícones | Lucide React |
| Gráficos | **Recharts** |
| Tipografia | Plus Jakarta Sans |
| Backend | @supabase/supabase-js (apenas aggregates + gestão de conteúdo) |

### 3. Backend partilhado — Supabase

PostgreSQL · Authentication · Row Level Security · Edge Functions · Sync.

### 4. Autenticação

- **Email OTP inicialmente** (código de verificação por email).
- Autenticação por telefone: **avaliar posteriormente** (custos SMS, cobertura).

### 5. Ambiente de desenvolvimento (decisão explícita)

- Flutter SDK + ferramentas Android **de linha de comandos**.
- **Sem Android Studio. Sem emulador.**
- **Dispositivo de teste físico: Samsung A16 4G** (depuração via USB/adb).
- Android SDK parcial já presente em `~/Android/Sdk` (build-tools 34/35, platform android-35, cmdline-tools, adb).
- **Falta instalar (Fase 1):** Flutter SDK + JDK (OpenJDK 17/21) + `ANDROID_HOME`.

## Alternativas consideradas

- **Estado Flutter:** Bloc (mais boilerplate), Provider (menos reativo) → **Riverpod** escolhido por testabilidade e DI integrada.
- **BD local:** sqflite (SQL crua), Hive (não é SQLite) → **Drift** escolhido por tipo-segado, migrações e queries reactivas.
- **Gráficos dashboard:** chart.js, nivo → **Recharts** escolhido por composição declarativa React.
- **Auth:** telefone OTP primeiro (contexto Moçambique) → adiado por custo/dependência de SMS; email OTP é auto-contido.

## Consequências

- Dois toolchains no monorepo (mitigado por ADR-001).
- Testes Android exclusivamente em dispositivo físico — pipeline de testes manuais/adb directos.
- Recharts + Motion só entram na Fase 5/6 (dashboard); Flutter só na Fase 1.
