#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname -- "$0")"

CHARIOT_URL="https://github.com/chariot-build/chariot/releases/download/nightly/2026-12-28/chariot-linux-x86_64"
CHARIOT_HASH="8091f0a479d92c63dacf62443c7aff5203c3ba4838dbc60a2dcc606479ea02a4"
CHARIOT_DIR="$(realpath ../chariot/)"
CHARIOT="${CHARIOT_DIR}/chariot-linux-x86_64"

mkdir -p "$CHARIOT_DIR"
wget "${CHARIOT_URL}" -O "${CHARIOT}"

if [ "${CHARIOT_HASH}" != "$(sha256sum "${CHARIOT}" | cut -d' ' -f1)" ]; then
    echo "ERROR: chariot binary did not have the expected hash of ${CHARIOT_HASH}" && exit 1
fi

chmod +x "${CHARIOT}"

PACKAGES_DIR="$(realpath ./host-packages)"
PROJECT_DIR="$(realpath ../)"

cd "${PROJECT_DIR}"

${CHARIOT} support setup-lsp --support-dir .chariot-lsp-support

host_pkgs=(limine xorriso)

${CHARIOT} build --arch x86_64 --allow-new-profiles --tool "${host_pkgs[@]}"

for pkg in "${host_pkgs[@]}"; do
    ${CHARIOT} install --arch x86_64 --allow-new-profiles --tool --force "${pkg}" "${PACKAGES_DIR}/${pkg}"
done

./extras/build.sh
