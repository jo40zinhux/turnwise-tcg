#!/usr/bin/env bash
# Gera APK release assinado (requer android/key.properties + upload-keystore.jks).
# Saída: build/app/outputs/flutter-apk/app-release.apk
#
# Uso (a partir da raiz do repo):
#   ./scripts/build-release-apk.sh
#   bash scripts/build-release-apk.sh
#
# macOS: usa Gradle directamente (--no-daemon --max-workers=1) para evitar
# falhas intermitentes do `flutter build apk` (corrida de tarefas R8/CMake).
# Windows: usa scripts/build-release-apk.ps1 (flutter build apk).

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

KEY_PROPS="${ROOT}/android/key.properties"
KEYSTORE="${ROOT}/android/upload-keystore.jks"
APK_FLUTTER="${ROOT}/build/app/outputs/flutter-apk/app-release.apk"
APK_GRADLE="${ROOT}/build/app/outputs/apk/release/app-release.apk"

if [[ -f "${ROOT}/pubspec.yaml" ]] && grep -qE '^version:' "${ROOT}/pubspec.yaml"; then
  version="$(grep -E '^version:' "${ROOT}/pubspec.yaml" | head -1 | awk '{print $2}')"
  echo "TurnWise ${version}"
fi

if [[ ! -f "$KEY_PROPS" ]]; then
  echo "Falta android/key.properties. Cria o keystore e key.properties primeiro." >&2
  exit 1
fi

if [[ ! -f "$KEYSTORE" ]]; then
  echo "Falta android/upload-keystore.jks." >&2
  exit 1
fi

echo "Building signed release APK..."
flutter pub get
# Escreve versionName/versionCode do pubspec em android/local.properties,
# que o Gradle lê; sem isto o APK sai com a versão do último `flutter build`.
flutter build apk --release --config-only

# Remove APKs de builds anteriores para nunca reportar um artefacto antigo.
rm -f "$APK_FLUTTER" "$APK_GRADLE"

# Gradle directo: mais estável no macOS que `flutter build apk --release`.
(cd "${ROOT}/android" && ./gradlew assembleRelease --no-daemon --max-workers=1)

APK=""
if [[ -f "$APK_GRADLE" ]]; then
  APK="$APK_GRADLE"
elif [[ -f "$APK_FLUTTER" ]]; then
  APK="$APK_FLUTTER"
fi

if [[ -n "$APK" ]]; then
  size_mb="$(du -m "$APK" | awk '{print $1}')"
  echo ""
  echo "APK assinado:"
  echo "  $APK"
  echo "  ${size_mb} MB"
  echo ""
  echo "Próximo passo: envia o APK para o Drive (ou outro host) e coloca o link em web-page/js/config.js"
  echo "Depois: ./scripts/deploy-landing.sh"
else
  echo "Build terminou mas o APK não foi encontrado." >&2
  exit 1
fi
