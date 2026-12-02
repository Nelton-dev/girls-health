# ADR-010: Actualizações do app e conteúdos

- **Status:** Proposta — 2026-12-02
- **Contexto:** A app é distribuída por APK directo (sideload) para escolas/utilizadoras, sem Play Store nesta fase. É preciso avisar quando há uma versão nova e permitir actualizar sem obrigar a procurar o ficheiro. Mais tarde pode migrar-se para a Google Play. A app é offline-first: a verificação de actualizações nunca pode bloquear o uso nem quebrar sem rede.

## Decisão

### 1. Interface abstracta, implementação sideload

- `UpdateService` (Dart puro na interface):
  - `Future<UpdateInfo?> checkForUpdate()`
  - `Future<void> openUpdate(UpdateInfo info)`
- Implementação actual: `ManifestUpdateService`
  - faz `GET` a um manifesto JSON público por HTTPS (timeout curto, 3 s);
  - compara `build` (versionCode) com a versão instalada (`package_info_plus`);
  - devolve `UpdateInfo` ou `null`;
  - qualquer erro de rede/formato → `null` silencioso (offline-first).
- Implementação futura: `PlayUpdateService` com a API oficial `in_app_update`. A UI não muda; só a implementação é trocada por configuração.

### 2. Manifesto

`GET https://<host>/mobile/latest.json`

```json
{
  "platform": "android",
  "version": "1.1.0",
  "build": 2,
  "minSupportedBuild": 1,
  "apkUrl": "https://<host>/mobile/girls-health-1.1.0.apk",
  "notes": "Diário íntimo, sinais de alerta e melhorias de privacidade.",
  "publishedAt": "2026-12-05T10:00:00Z"
}
```

- `build` é a comparação canónica (não a string `version`).
- `minSupportedBuild` só serve para marcar a actualização como **recomendada com destaque**; nunca instala sozinha.
- `notes` é mostrado em pt-MZ, sem promessas clínicas.
- Manifesto e APK são estáticos e públicos; nenhum dado da utilizadora é enviado (só o `GET` anónimo).

### 3. UX

- Verificação no arranque (não bloqueante) e botão **"Procurar actualizações"** em Perfil → Sobre.
- Diálogo/banner: versão nova, notas e dois botões: **Agora não** / **Descarregar**.
- "Descarregar" abre o `apkUrl` no browser do sistema. A instalação é sempre confirmada pelo Android — a app **não instala silenciosamente** e não pede `REQUEST_INSTALL_PACKAGES` nesta fase.
- Falha de rede: silêncio total; a app continua a funcionar. Sem popups repetidos no mesmo dia.
- O Android verifica a assinatura do APK no momento da instalação; um APK com assinatura diferente é rejeitado. A app deve ser sempre assinada com a mesma keystore de release.

### 4. Conteúdos (artigos) sem reinstalar

- Os artigos continuam embutidos (`assets/articles/articles.json`) como fallback offline.
- O manifest de conteúdos (`content.json`) pode trazer versão + artigos revistos; a app guarda uma cópia local e usa a mais recente válida.
- Regra ADR-008: um artigo só conta como **revisto** se trouxer `reviewed_by`, `reviewed_at` e `version`; caso contrário, mantém-se o fallback embutido. Nunca mostrar "validado" sem revisão registada.
- Sem conteúdo remoto válido → usa-se o embutido; nunca se apaga a biblioteca local.

### 5. Distribuição free, com caminho para a Play

| Fase | Distribuição | Actualização |
|---|---|---|
| Agora (free) | APK directo (site/Drive/GitHub Releases público) + manifesto estático | `ManifestUpdateService` |
| Futuro | Google Play | `PlayUpdateService` (In-App Updates) |

- **Regra Play:** builds distribuídos pela Play **não podem** usar auto-update por APK (política da Play). Ao publicar na Play, desactivar o updater sideload e usar apenas In-App Updates.
- Enquanto o repositório principal for privado, o APK não pode ser servido por GitHub Releases privado sem autenticação. Opções free: repositório público só de releases, Vercel Blob/estático, ou Supabase Storage (quando existir).

## Alternativas consideradas

- **Actualização silenciosa / instalação automática:** rejeitado — exige permissões sensíveis, é opaco para a utilizadora e viola confiança em saúde.
- **Só Play Store desde já:** rejeitado — custo/processo e a distribuição actual é directa.
- **Forçar actualização sempre que há versão nova:** rejeitado — escolas com rede fraca ficariam bloqueadas; a app é offline-first.
- **Verificação em cada abertura com popup:** rejeitado — ruído; limitar a uma vez por dia e permitir "Agora não".

## Consequências

- Adicionar dependências `package_info_plus` e `url_launcher` (ou `open_filex` mais tarde).
- Testes: parsing do manifesto, comparação de builds, manifesto inválido/offline → sem erro visível, `minSupportedBuild`.
- O manifesto/APK passam a ser artefactos de release: documentar o processo de publicação em `docs/release/`.
- O dashboard não serve dados pessoais; pode hospedar apenas o JSON estático de actualizações.
