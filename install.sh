#!/bin/sh
set -eu

REPO="${TRACE_GITHUB_REPO:-createdbydaviesjoseph-Workspace/tracehub-cli}"
BINARY_NAME="tracehub"
INSTALL_DIR="${TRACE_INSTALL_DIR:-/usr/local/bin}"

echo "Installing TraceHub CLI and MCP server..."

OS="$(uname -s)"
case "${OS}" in
  Linux*) PLATFORM="linux" ;;
  Darwin*) PLATFORM="macos" ;;
  *)
    echo "Unsupported operating system: ${OS}" >&2
    exit 1
    ;;
esac

ARCH="$(uname -m)"
case "${ARCH}" in
  x86_64|amd64) ARCH_TAG="x86_64" ;;
  arm64|aarch64) ARCH_TAG="arm64" ;;
  *)
    echo "Unsupported architecture: ${ARCH}" >&2
    exit 1
    ;;
esac

if [ "${PLATFORM}" = "linux" ] && [ "${ARCH_TAG}" = "arm64" ]; then
  echo "A prebuilt Linux ARM64 binary is not published yet." >&2
  exit 1
fi

ARTIFACT="${BINARY_NAME}-${PLATFORM}-${ARCH_TAG}"
BASE_URL="https://github.com/${REPO}/releases/latest/download"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

echo "Downloading ${ARTIFACT}"
curl -fsSL "${BASE_URL}/${ARTIFACT}" -o "${TMP_DIR}/${BINARY_NAME}"
curl -fsSL "${BASE_URL}/${ARTIFACT}.sha256" -o "${TMP_DIR}/${ARTIFACT}.sha256"

echo "Verifying SHA-256 checksum"
EXPECTED_HASH="$(awk '{print $1}' "${TMP_DIR}/${ARTIFACT}.sha256")"
if command -v sha256sum >/dev/null 2>&1; then
  ACTUAL_HASH="$(sha256sum "${TMP_DIR}/${BINARY_NAME}" | awk '{print $1}')"
else
  ACTUAL_HASH="$(shasum -a 256 "${TMP_DIR}/${BINARY_NAME}" | awk '{print $1}')"
fi
if [ "${EXPECTED_HASH}" != "${ACTUAL_HASH}" ]; then
  echo "SHA-256 checksum mismatch." >&2
  exit 1
fi

chmod +x "${TMP_DIR}/${BINARY_NAME}"
if [ -w "${INSTALL_DIR}" ]; then
  mv "${TMP_DIR}/${BINARY_NAME}" "${INSTALL_DIR}/${BINARY_NAME}"
else
  mkdir -p "${HOME}/.local/bin"
  mv "${TMP_DIR}/${BINARY_NAME}" "${HOME}/.local/bin/${BINARY_NAME}"
  INSTALL_DIR="${HOME}/.local/bin"
  case ":${PATH}:" in
    *":${INSTALL_DIR}:"*) ;;
    *) echo "Add ${INSTALL_DIR} to your PATH: export PATH=\"${INSTALL_DIR}:\$PATH\"" ;;
  esac
fi

echo "TraceHub installed at ${INSTALL_DIR}/${BINARY_NAME}"
"${INSTALL_DIR}/${BINARY_NAME}" --version
