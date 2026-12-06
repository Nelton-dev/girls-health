#!/usr/bin/env bash
# Publica uma release da app móvel no repositório público de APKs.
#
# Uso: scripts/publish-release.sh "1.0.3+4" "Notas da versão"
#
# Requisitos:
# - `version:` no apps/mobile/pubspec.yaml igual ao argumento.
# - gh autenticado com acesso a Nelton-dev/girls-health-releases.
set -euo pipefail

VERSION="${1:-}"
NOTES="${2:-Atualização do Girls Health.}"
if [[ -z "$VERSION" ]]; then
  echo "Uso: $0 <versão, ex.: 1.0.3+4> [notas]" >&2
  exit 1
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=/dev/null
source "$ROOT/scripts/flutter-env.sh"

PUBSPEC_VERSION="$(grep -E '^version:' "$ROOT/apps/mobile/pubspec.yaml" | awk '{print $2}')"
if [[ "$PUBSPEC_VERSION" != "$VERSION" ]]; then
  echo "Versão do pubspec ($PUBSPEC_VERSION) != argumento ($VERSION)." >&2
  exit 1
fi

cd "$ROOT/apps/mobile"
flutter build apk --release --split-per-abi

cd build/app/outputs/flutter-apk
ASSETS=()
for abi in arm64-v8a armeabi-v7a x86_64; do
  cp "app-$abi-release.apk" "girls-health-$abi.apk"
  sha256sum "girls-health-$abi.apk" > "girls-health-$abi.apk.sha256"
  ASSETS+=("girls-health-$abi.apk" "girls-health-$abi.apk.sha256")
done

gh release create "v$VERSION" \
  --repo Nelton-dev/girls-health-releases \
  --title "Girls Health $VERSION" \
  --notes "$NOTES" \
  "${ASSETS[@]}"

echo "Release v$VERSION publicada."
