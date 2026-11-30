#!/usr/bin/env bash
# Exporta o HollowVeil para releases/ (Linux, Windows, navegador, macOS e Android).
# Precisa dos modelos de exportação do Godot 4.7.2 instalados.
# Android precisa ainda do JDK 17 e do Android SDK configurados no editor
# (Editor > Configurações do Editor > Exportar > Android). Com as variáveis
# GODOT_ANDROID_KEYSTORE_RELEASE_PATH/_USER/_PASSWORD sai o APK de lançamento;
# sem elas, um APK de depuração. Se o Android falhar, as outras versões ficam.
# Uso: tools/itch/build.sh   (a partir da raiz do projeto)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
GODOT="${GODOT:-godot}"
if ! command -v "$GODOT" >/dev/null 2>&1; then GODOT="flatpak run --filesystem=$ROOT org.godotengine.Godot"; fi
mkdir -p "$ROOT/releases/linux" "$ROOT/releases/windows" "$ROOT/releases/web" "$ROOT/releases/macos" "$ROOT/releases/android"
cd "$ROOT/game"
$GODOT --headless --path . --import >/dev/null 2>&1 || true
$GODOT --headless --path . --export-release "Linux" "../releases/linux/HollowVeil.x86_64"
$GODOT --headless --path . --export-release "Windows" "../releases/windows/HollowVeil.exe"
$GODOT --headless --path . --export-release "Web" "../releases/web/index.html"
$GODOT --headless --path . --export-release "macOS" "../releases/macos/HollowVeil.zip"
if [ -n "${GODOT_ANDROID_KEYSTORE_RELEASE_PATH:-}" ]; then ANDROID_MODE=--export-release; else ANDROID_MODE=--export-debug; fi
$GODOT --headless --path . $ANDROID_MODE "Android" "../releases/android/HollowVeil.apk" \
  || echo "Aviso: Android não exportou (JDK/Android SDK configurados no editor?)." >&2
cp "$ROOT/docs/WALKTHROUGH.md" "$ROOT/releases/linux/" 
cp "$ROOT/docs/WALKTHROUGH.md" "$ROOT/releases/windows/"
echo "Pronto: releases/linux, releases/windows, releases/web, releases/macos, releases/android"
