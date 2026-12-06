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
flutter build apk --debug              # desenvolvimento (pesado, ~185 MB)
flutter build apk --release --split-per-abi   # entrega/demo (~19 MB por ABI)
```

Saída: `build/app/outputs/flutter-apk/app-<abi>-release.apk`
(arm64-v8a é o do Samsung A16).

## Atualizações dentro da app

A app consulta a release mais recente em
`Nelton-dev/girls-health-releases` (repositório público só com APKs) e, se
houver versão nova, descarrega o APK da ABI do telemóvel, valida o SHA-256 e
abre o instalador Android.

Para publicar uma versão:

1. Subir `version:` em `apps/mobile/pubspec.yaml` (ex.: `1.0.4+5`).
2. Publicar a release (build + checksums + upload):
   `./scripts/publish-release.sh "1.0.4+5" "Notas da versão"`
3. Manter a mesma keystore — o Android só aceita a atualização com a mesma
   assinatura e um `versionCode` maior.

A verificação automática corre uma vez por dia após o arranque; o Perfil tem
também “Procurar atualizações”.

## Troubleshooting

- **`flutter test` falha com `Failed to load dynamic library 'libsqlite3.so'`**
  → o host só tem `libsqlite3.so.0`; criar o symlink (uma vez):
  `ln -sf /lib/x86_64-linux-gnu/libsqlite3.so.0 ~/.local/lib/libsqlite3.so`
  (o `scripts/flutter-env.sh` já exporta `LD_LIBRARY_PATH` para esse diretório).
- **ADB não deteta o telemóvel** → `adb kill-server && adb start-server`;
  confirmar depuração USB autorizada no telemóvel.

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
