#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
CONTRACT="$ROOT_DIR/BalanceSnapshot.sol"
OUT_DIR="$ROOT_DIR/build"

if ! command -v solc >/dev/null 2>&1; then
  printf 'solc is required on PATH\n' >&2
  exit 1
fi

mkdir -p "$OUT_DIR"
solc --bin --abi --optimize "$CONTRACT" -o "$OUT_DIR" --overwrite
printf 'compiled BalanceSnapshot.sol\n'
printf 'abi -> build/BalanceSnapshot.abi\n'
printf 'bin -> build/BalanceSnapshot.bin\n'
