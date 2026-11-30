# ADR-004: Protecção de dados locais, sessões e eliminação segura

- **Status:** Aprovada — 2026-11-30
- **Contexto:** Dados de saúde menstrual e mental de adolescentes estão no dispositivo (frequentemente emprestado/partilhado em contexto escolar). O risco local é tão real como o remoto.

## Decisão

### 1. Protecção de dados locais

| Camada | Medida |
|---|---|
| **Tokens/auth** | `flutter_secure_storage` (Keystore/Keychain do SO — cifrado em hardware quando disponível) |
| **SQLite** | Preferir **SQLCipher** (Drift suporta) para cifrar a BD local com chave derivada e guardada no secure storage. *Se SQLCipher pesar demais na A16, fasear: primeira entrega com BD por-definir + lock da app; follow-up com cifragem total.* |
| **Backup Android** | `allowBackup="false"` no manifest — impedir que a BD vá para backup nuvem do Google |
| **Capturas/drawers** | `FLAG_SECURE` em ecrãs sensíveis (diário, ciclo) — impedir screenshots/preview em recentes |
| **Screenshots do sistema** | Ocultar conteúdo em app-switcher (blurring dos ecrãs privados) |
| **Logs** | Nunca registar dados clínicos em logs de produção (release strips logs) |

### 2. Gestão de sessões

- Sessão Supabase (access + refresh token) no `flutter_secure_storage`.
- **Sessão offline válida:** dados locais acessíveis sem rede (requisito offline-first).
- Expiração: com rede, refresh automático; refresh falha → transição para "sessão expirada" **sem apagar dados locais** — pedir reautenticação (OTP).
- **Bloqueio da app (opcional configurável):** PIN/biometria local para abrir a app — recomendado em dispositivo partilhado; não bloqueia o sync em background.
- Logout = ver §4 (eliminação segura), com escolha explícita do utilizador.

### 3. Limpeza automática

- Tombstones e fila de sync limpos conforme ADR-003 §6–7.
- Cache de imagens/conteúdo com TTL e limite de tamanho.
- Nada de dados clínicos em `SharedPreferences` (apenas preferências não sensíveis).

### 4. Eliminação segura (dados do utilizador)

Dois níveis, ambos do utilizador, ambos explícitos:

**A) "Limpar dados locais" (só dispositivo)**
1. Apagar SQLite (ficheiro + WAL/SHM) por remoção física.
2. Limpar fila de sync **não confirmada** (avisar: "alterações por sincronizar serão perdidas").
3. Manter sessão e dados remotos.

**B) "Eliminar a minha conta" (dispositivo + servidor)**
1. Aviso claro: eliminação **irreversível** de ciclo, diário, sintomas, perfil.
2. Requer OTP recente (reautenticação) — combate eliminação por terceiros com o telemóvel desbloqueado.
3. Ordem: marcar para eliminação no servidor → o Supabase remove/apaga registos privados (política de retenção: remoção física ou anonimização irreversível — registado em ADR-006) → logout → apagar local (SQLite, fila, secure storage de tokens).
4. Dados de **conteúdo publicado** não são afetados (não são da utilizadora).
5. Registo de confirmação mínimo (sem dados clínicos) para prova de execução do pedido.

### 5. Directivas manifest (Flutter/Android)

- `allowBackup="false"`, `fullBackupContent="false"`.
- Sem permissões desnecessárias (só notificações, rede, conectividade).
- Cleartext traffic desactivado.

## Alternativas consideradas

- **BD sempre cifrada (SQLCipher) obrigatória já na v1:** ideal, mas risco de performance em dispositivo de gama baixa → decisão faseada (§1) com follow-up explícito.
- **PIN obrigatório:** rejeitado como obrigatório (barreira de adoção); configurável.

## Consequências

- Testar em Samsung A16: impacto de cifragem/no-cifragem no tempo de arranque e queries do diário.
- `FLAG_SECURE` interfere com depuração por screenshots — usar só em release.
- A dupla eliminação (A/B) deve ser testada na Fase 2 (sync) e Fase 4 (QA).
