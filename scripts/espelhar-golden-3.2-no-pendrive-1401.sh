#!/bin/bash
# Espelha o checkpoint GOLDEN 3.2 para o pendrive 1401 sem tocar em /Volumes/1401/EFI
set -euo pipefail
SRC="$HOME/Hackintosh/Overdrive/Backups/GOLDEN-3.2-2026-12-07"
DST="/Volumes/1401/Backups/GOLDEN-3.2-2026-12-07"
[ -d /Volumes/1401 ] || { echo "ERRO: Conecte o pendrive 1401 primeiro (/Volumes/1401 nao encontrado)."; exit 1; }
mkdir -p "$DST"
cp -f "$SRC/nullmoth-3.2-golden-root-unix-perms.tar.gz" "$SRC/efi-mac-ssd-golden-3.2.tar.gz" "$SRC/6318-1901.bin" "$SRC/nvrm610.conf" "$SRC/nullmoth_nvk_icd.json" "$SRC/SHA256SUMS.txt" "$DST/"
(cd "$DST" && grep -E "nullmoth-3.2-golden|efi-mac-ssd-golden|6318-1901|nvrm610|nullmoth_nvk" SHA256SUMS.txt | shasum -a 256 -c -)
echo "SUCESSO: GOLDEN 3.2 espelhado e verificado por SHA-256 em $DST (EFI original do pendrive 1401 intocada)."
