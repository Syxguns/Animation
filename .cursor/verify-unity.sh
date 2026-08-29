#!/usr/bin/env bash
#
# License-free smoke test for the Unity toolchain.
#
# Confirms the editor reports the expected version and that the project's C#
# scripts compile against the installed Unity engine assemblies using Unity's
# own bundled Roslyn compiler. This does NOT require an activated licence.
set -euo pipefail

D="${UNITY_DATA:-/opt/unity/Editor/Data}"
UNITY="${UNITY_PATH:-/opt/unity/Editor/Unity}"
CSC="$D/Tools/Roslyn/csc"
UEDIR="$D/Managed/UnityEngine"
UNITY_CORLIB="$D/MonoBleedingEdge/lib/mono/unity"
OUT="${1:-/tmp/WizardsCode.Animation.dll}"

export CLR_OPENSSL_VERSION_OVERRIDE="${CLR_OPENSSL_VERSION_OVERRIDE:-1.1}"

echo "==> Unity editor version"
"$UNITY" -version

# Timeline + uGUI assemblies ship inside a bundled project template cache.
LIB="$(dirname "$(find "$D/Resources/PackageManager/ProjectTemplates/libcache" \
  -name 'Unity.Timeline.dll' 2>/dev/null | head -1)")"

REFS=(-r:"$UNITY_CORLIB/mscorlib.dll" -r:"$UNITY_CORLIB/System.dll"
      -r:"$UNITY_CORLIB/System.Core.dll" -r:"$UNITY_CORLIB/System.Xml.dll")
for dll in "$UEDIR"/*.dll; do REFS+=(-r:"$dll"); done
REFS+=(-r:"$LIB/UnityEngine.UI.dll" -r:"$LIB/Unity.Timeline.dll")

mapfile -t SRCS < <(find Assets/WizardsCode/Animation/Scripts -name '*.cs')

echo "==> Compiling ${#SRCS[@]} project scripts with Unity's Roslyn compiler"
"$CSC" -nostdlib+ -noconfig -langversion:latest -target:library \
  -nowarn:0168,0219,0414,0649 -out:"$OUT" "${REFS[@]}" "${SRCS[@]}"

echo "==> SUCCESS: $OUT"
ls -la "$OUT"
