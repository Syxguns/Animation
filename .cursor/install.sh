#!/usr/bin/env bash
#
# Repository bootstrap for the Animation Unity project.
#
# The heavy, stable pieces (the Unity editor and its system libraries) are
# baked into the Docker image, so this step is intentionally light and only
# confirms the toolchain is present. It is safe to run repeatedly.
set -euo pipefail

UNITY="${UNITY_PATH:-/opt/unity/Editor/Unity}"

echo "==> Verifying Unity editor installation"
if [[ ! -x "$UNITY" ]]; then
  echo "ERROR: Unity editor not found at $UNITY" >&2
  exit 1
fi
echo "Unity editor: $("$UNITY" -version 2>/dev/null | head -1) (at $UNITY)"

echo "==> Project package manifest"
echo "Manifest: $(pwd)/Packages/manifest.json"

echo
echo "The editor is installed and ready. To open the project, enter play mode,"
echo "or build a player, Unity must be activated with a licence. See"
echo ".cursor/start.sh and the PR description for how to supply one via secrets."
