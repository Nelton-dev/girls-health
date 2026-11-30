# Girls Health — App Mobile (Flutter)

**Produto principal** do projecto Girls Health.

- Plataforma: Flutter / Dart
- Distribuição: APK Android
- Arquitectura: **offline-first** (SQLite local + sincronização Supabase)
- Estado: **não iniciado** — SDK Flutter será instalado na Fase 1

## Responsabilidades

Todas as funcionalidades destinadas às raparigas:

- Registo e perfil
- Ciclo menstrual e calendário
- Diário de saúde, humor, sintomas
- Hidratação e alertas/lembretes (notificações locais)
- Biblioteca educativa (conteúdos em cache offline)
- Assistente virtual
- Notificações

## Decisões técnicas

- Gestão de estado: **Riverpod**
- Armazenamento local: **Drift + SQLite**
- Autenticação: **Email OTP** (telefone a avaliar posteriormente)
- Dispositivo de teste: **Samsung A16 4G** (físico — sem emulador)

## Referências de design

- `docs/design/stitch_girls_health_mobile_dashboard/`
  - `DESIGN.md`, `code.html`, `screen.png`
  - Paleta aprovada: ver `docs/design/stitch_girls_health_mobile_dashboard/DIVERGENCIA-PALETA.md`

Veja `docs/architecture/` para as ADRs.
