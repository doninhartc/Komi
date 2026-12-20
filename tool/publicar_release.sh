#!/usr/bin/env bash
# Publica uma versão do Komi como release do GitHub, com o APK anexado, para a
# atualização dentro do app (Ajustes → Buscar atualização) encontrar.
#
# Uso:  tool/publicar_release.sh            (precisa de: flutter, gh logado)
#
# A versão vem do pubspec.yaml (version: 1.2.0+3 → etiqueta v1.2.0+3).
# IMPORTANTE: o APK precisa ser assinado SEMPRE com a mesma chave, senão o
# Android recusa atualizar por cima. Hoje é a chave de debug deste PC (a mesma
# cadastrada no login Google). Rode este script sempre no mesmo computador, ou
# configure android/key.properties com uma chave própria (ver o exemplo).
# Os releases são PÚBLICOS: qualquer pessoa com o link baixa o APK.
set -euo pipefail
cd "$(dirname "$0")/.."

versao=$(grep -E '^version:' pubspec.yaml | awk '{print $2}')
tag="v${versao}"
echo "Versão: ${versao}  (etiqueta ${tag})"

if gh release view "$tag" >/dev/null 2>&1; then
  echo "Já existe um release ${tag}. Suba o número em pubspec.yaml antes." >&2
  exit 1
fi

flutter build apk --release --target-platform android-arm64
apk="build/app/outputs/flutter-apk/app-app-release.apk"
[ -f "$apk" ] || apk="build/app/outputs/flutter-apk/app-release.apk"
destino="build/Komi-${versao/+/-}.apk"
cp "$apk" "$destino"
sha=$(sha256sum "$destino" | awk '{print $1}')

notas="${NOTAS:-Melhorias e correções.}

sha256: ${sha}"
gh release create "$tag" "$destino" --title "Komi ${versao}" --notes "$notas"
echo "Publicado: $(gh release view "$tag" --json url -q .url)"
