# Divergência de paleta — Girls Health

- **Status:** Documento de decisão — 2026-11-30
- **Decisão:** Manter a **paleta originalmente aprovada**. **Não substituir** pelos tokens Material 3 do `DESIGN.md`.

## 1. Paleta aprovada (fonte de verdade)

| Papel | Hex | Uso |
|---|---|---|
| Rosa (primária) | `#F5A6C8` | Ciclo, CTAs, destaques |
| Lavanda (secundária) | `#A78BFA` | Educação, humor, sintomas |
| Menta (terciária) | `#80D8C3` | Hidratação, higiene, confirmações |
| Âmbar (acento) | `#FFD38A` | Alertas, dicas, marcos |
| Canvas | `#FFF9FC` | Fundo da aplicação |
| Tinta | `#30263A` | Texto/iconografia |

Variantes fortes documentadas na prosa do `DESIGN.md` (mesma família, para hover/foco):
`#E27396` (rosa), `#8B5CF6` (lavanda), `#5EEAD4` (menta), `#FBBF24` (âmbar), texto secundário `#6B5E78`.

## 2. A divergência (três vias)

O `DESIGN.md` **contradiz-se internamente**: a secção "Colors" (prosa) descreve uma paleta suave; o frontmatter YAML declara tokens Material 3 diferentes. **A implementação (`code.html`/`screen.png`) seguiu os tokens M3** — logo o mockup não reflecte a paleta aprovada.

| Papel | `DESIGN.md` prosa | `DESIGN.md` frontmatter (M3) | `code.html`/`screen.png` | **APROVADO** |
|---|---|---|---|---|
| Primária | `#E27396` (apoio `#F5A6C8`) | `#9d3c5e` / `#e27396` | `#9d3c5e`, `#e27396` | **`#F5A6C8`** |
| Secundária | `#8B5CF6` (apoio `#A78BFA`) | `#6b38d4` / `#8455ef` | `#6b38d4`, `#8455ef` | **`#A78BFA`** |
| Terciária | `#5EEAD4` (apoio `#80D8C3`) | `#006b5e` / `#00a996` | `#006b5e`, `#00a996` | **`#80D8C3`** |
| Acento | `#FBBF24` (apoio `#FFD38A`) | — (ausente) | `#FEF3C7`/`#B45309` | **`#FFD38A`** |
| Canvas | `#FFF9FC` | `#fff7ff` | `#fff7ff` | **`#FFF9FC`** |
| Texto | `#30263A` (sec. `#6B5E78`) | `#21172b` / `#544246` | `#21172b` | **`#30263A`** |

**Leituras-chave:**
1. Inconsistência interna do `DESIGN.md` (prosa ≠ frontmatter).
2. `code.html`/`screen.png` construídos com os tokens M3 — **cores do mockup divergem da decisão aprovada**.
3. O acento âmbar existe **apenas na prosa** — prova de que a prosa é a intenção original de design.

## 3. Consequências de implementação

- `screen.png` vale como referência de **estrutura/layout/composição** — as cores serão mais suaves/claras.
- `code.html` vale como referência de **código/interacções** — cores rebasedadas.
- Manter **nomes de papéis semânticos** (`primary`, `secondary`, `tertiary`, `surface`, `on-surface`) com **valores aprovados** — o port mantém as mesmas classes/temas, mudam só os hexes.
- Tokens Tailwind 4 (`@theme`) e tema Flutter usam exclusivamente os valores da §1.

## 4. Regra de acessibilidade (contrastes)

| Combinação | Contraste (aprox.) | Veredicto |
|---|---|---|
| Branco sobre `#F5A6C8` | ~1.9:1 | ❌ **Falha** |
| Tinta `#30263A` sobre `#F5A6C8` | ~7.5:1 | ✅ AA/AAA |
| Tinta sobre canvas `#FFF9FC` | ~13.8:1 | ✅ |
| `#6B5E78` sobre canvas | ~5.7:1 | ✅ AA |

**Regra:** superfícies pastel → **texto tinta `#30263A`**; texto branco só sobre variantes fortes com ≥ 4.5:1 verificado. Sem botões rosa com texto branco.

*Valores a confirmar com ferramenta de contraste na Fase 1 (tema Flutter).*
