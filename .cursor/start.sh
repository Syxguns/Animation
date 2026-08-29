#!/usr/bin/env bash
#
# Per-boot startup for the Animation Unity project.
#
# Unity needs an activated licence before it can open a project, enter play
# mode, or build. Activation state is per-machine runtime state, so it lives
# here rather than in the image. This script activates Unity only when licence
# secrets are provided, and always exits 0 so a missing licence never blocks
# environment start.
set -uo pipefail

UNITY="${UNITY_PATH:-/opt/unity/Editor/Unity}"
LIC_DIR="$HOME/.local/share/unity3d/Unity"
LIC_FILE="$LIC_DIR/Unity_lic.ulf"

if [[ -f "$LIC_FILE" ]]; then
  echo "==> Unity licence already present at $LIC_FILE"
  exit 0
fi

# Option A: a manual activation file (.ulf) supplied as base64 via a secret.
if [[ -n "${UNITY_ULF_BASE64:-}" ]]; then
  echo "==> Installing Unity licence from UNITY_ULF_BASE64"
  mkdir -p "$LIC_DIR"
  echo "$UNITY_ULF_BASE64" | base64 -d > "$LIC_FILE" \
    && echo "Licence written to $LIC_FILE" \
    || echo "WARNING: failed to decode UNITY_ULF_BASE64" >&2
  exit 0
fi

# Option B: account credentials supplied as secrets (Personal or Pro).
if [[ -n "${UNITY_EMAIL:-}" && -n "${UNITY_PASSWORD:-}" ]]; then
  echo "==> Activating Unity with account credentials"
  SERIAL_ARG=()
  [[ -n "${UNITY_SERIAL:-}" ]] && SERIAL_ARG=(-serial "$UNITY_SERIAL")
  xvfb-run -a "$UNITY" -batchmode -nographics -quit -logFile /dev/stdout \
    -username "$UNITY_EMAIL" -password "$UNITY_PASSWORD" "${SERIAL_ARG[@]}" \
    || echo "WARNING: Unity activation failed; check credentials/secrets." >&2
  exit 0
fi

echo "==> No Unity licence secrets found (UNITY_ULF_BASE64 or UNITY_EMAIL/UNITY_PASSWORD)."
echo "    The editor is installed but not activated. Add licence secrets to run the project."
exit 0
