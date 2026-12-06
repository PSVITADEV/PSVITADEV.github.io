#!/usr/bin/env bash

set -e -o pipefail

if [ -n "${PSVITADEV}" ]; then
  echo "The PSVITADEV environment variable has already been set, exiting"
  exit 1
fi

if [ -z "${HOME}" ]; then
  echo "The HOME environment variable is not set, exiting"
  exit 2
fi

if [ -d "${HOME}/psvitadev" ]; then
  echo "The ~/psvitadev directory already exists, exiting"
  exit 3
fi

if ! command -v uname >/dev/null 2>&1; then
  echo "uname command is not available, please install it and try again"
  exit 4
fi

if ! command -v curl >/dev/null 2>&1; then
  echo "curl command is not available, please install it and try again"
  exit 5
fi

if ! command -v bsdtar >/dev/null 2>&1; then
  echo "libarchive-tools are not available, please install it and try again"
  exit 6
fi

echo "Downloading package manager..."
ARCH="$(curl -sf https://psvitadev.github.io/psv-pacman/get-arch | env bash)"
curl -sf "https://psvitadev.github.io/psv-pacman/${ARCH}/psvitadev.tar.gz" | tar -xz -f - -C "${HOME}/" || echo "Failed to download package manager, architecture ${ARCH} might not be supported"

if [ ! -d "${HOME}/psvitadev" ]; then
  exit 7
fi

echo "Installing sdk..."
export PSVITADEV="${HOME}/psvitadev"
export PATH="${PATH}:${PSVITADEV}/bin"
psv-pacman -Sy --noconfirm psv-toolchain

echo ""
echo "The PSVITADEV SDK has been installed in ~/psvitadev. Add the following lines to ~/.bashrc to start using it:"
echo " export PSVITADEV=\"\${HOME}/psvitadev\""
echo " export PATH=\"\${PATH}:\${PSVITADEV}/bin\""