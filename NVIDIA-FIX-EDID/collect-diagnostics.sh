#!/bin/bash
# collect-diagnostics.sh — Coleta completa de diagnosticos GPU / EDID / NVRMFB / NVKMS / WindowServer
# Compativel com macOS Tahoe 26.x e NullMoth v3.1+
set -u

if [ "$(uname -s)" != "Darwin" ]; then
    echo "ERRO: Este script deve ser executado no macOS." >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
STAMP="$(date '+%Y%m%d-%H%M%S')"
OUT_DIR="${SCRIPT_DIR}/diagnostics-${STAMP}"

if ! mkdir -p "${OUT_DIR}" 2>/dev/null; then
    OUT_DIR="/tmp/nvidia-fix-edid-diagnostics-${STAMP}"
    mkdir -p "${OUT_DIR}"
    echo "[AVISO] Pendrive sem permissao de escrita; salvando em ${OUT_DIR}"
fi

echo "=================================================================="
echo " Coletando diagnosticos NullMoth / EDID / HDMI"
echo " Destino: ${OUT_DIR}"
echo "=================================================================="

# 1. Sistema, boot-args, SIP, estado do EDID override e kexts
{
    echo "=== TIMESTAMP ==="
    date
    echo ""
    echo "=== MACOS VERSION ==="
    sw_vers
    uname -a
    echo ""
    echo "=== BOOT-ARGS (NVRAM & KERNEL) ==="
    nvram boot-args 2>&1 || true
    sysctl kern.bootargs 2>&1 || true
    echo ""
    echo "=== CSRUTIL / SIP ==="
    csrutil status 2>&1 || true
    echo ""
    echo "=== EDID OVERRIDE FILES ==="
    ls -la /Library/NullMoth /Library/NullMoth/edid-override 2>&1 || true
    if [ -f /Library/NullMoth/edid-override/6318-1901.bin ]; then
        stat -f 'size=%z uid=%u gid=%g mode=%Lp name=%N' /Library/NullMoth/edid-override/6318-1901.bin 2>&1 || true
        shasum -a 256 /Library/NullMoth/edid-override/6318-1901.bin 2>&1 || true
    fi
    echo ""
    echo "=== NULLMOTH KEXT VERSIONS ==="
    for k in /Library/Extensions/NV*.kext /Library/Extensions/NM*.kext; do
        if [ -d "$k" ]; then
            ver="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$k/Contents/Info.plist" 2>/dev/null || echo '?')"
            echo "$k -> v${ver}"
        fi
    done
} > "${OUT_DIR}/01-system-and-bootargs.txt"
echo "[1/5] 01-system-and-bootargs.txt"

# 2. GPU, Displays, Metal, kexts carregadas e sysctls NVRM
{
    echo "=== SYSTEM PROFILER: SPDisplaysDataType ==="
    system_profiler SPDisplaysDataType 2>&1 || true
    echo ""
    echo "=== LOADED KEXTS (NULLMOTH / LILU / WEG) ==="
    kextstat 2>&1 | grep -iE 'NVRM|NVAccel|NMX|Lilu|WhateverGreen|AMFIPass|RestrictEvents' || true
    echo ""
    echo "=== SYSCTL NVRM / NVFB / NVACCEL ==="
    sysctl -a 2>/dev/null | grep -iE 'nvrm|nvfb|nvaccel' || true
} > "${OUT_DIR}/02-gpu-and-displays.txt"
echo "[2/5] 02-gpu-and-displays.txt"

# 3. Logs do kernel (boot anterior e boot atual)
{
    echo "=== KERNEL LOG: LAST BOOT (NVRM / NVRMFB / NVKMS / NVAccel / EDID / HDMI / scanout) ==="
    log show --last boot --style compact --predicate 'process == "kernel"' 2>&1 | \
        grep -iE 'NVRM|NVRMFB|NVKMS|NVAccel|edid|override|scanout|pixel|clock|HDMI|1920|1440|75|60|vtFb|vblank|flip|display' | \
        tail -n 1200 || true
} > "${OUT_DIR}/03-kernel-previous-boot-nvrm.txt"
echo "[3/5] 03-kernel-previous-boot-nvrm.txt"

{
    echo "=== KERNEL LOG: CURRENT BOOT (ULTIMOS 20 MIN) ==="
    log show --last 20m --style compact --predicate 'process == "kernel"' 2>&1 | \
        grep -iE 'NVRM|NVRMFB|NVKMS|NVAccel|edid|override|scanout|pixel|clock|HDMI|1920|1440|75|60|vtFb|vblank|flip|display' | \
        tail -n 1200 || true
} > "${OUT_DIR}/03b-kernel-current-boot-nvrm.txt"
echo "[3b/5] 03b-kernel-current-boot-nvrm.txt"

# 4. Logs do WindowServer (boot anterior e atual)
{
    echo "=== WINDOWSERVER: LAST BOOT ==="
    log show --last boot --style compact --predicate 'process == "WindowServer"' 2>&1 | \
        grep -iE 'display|mode|edid|metal|gpu|surface|scanout|1920|1440|1080|fail|error|timeout|nv' | \
        tail -n 600 || true
    echo ""
    echo "=== WINDOWSERVER: CURRENT BOOT (ULTIMOS 20 MIN) ==="
    log show --last 20m --style compact --predicate 'process == "WindowServer"' 2>&1 | \
        grep -iE 'display|mode|edid|metal|gpu|surface|scanout|1920|1440|1080|fail|error|timeout|nv' | \
        tail -n 600 || true
} > "${OUT_DIR}/04-windowserver-logs.txt"
echo "[4/5] 04-windowserver-logs.txt"

# 5. IORegistry (GPU, Framebuffer e Displays)
{
    echo "=== IOREG: NVRMNVDAFramebuffer / NVRMBootFB / AppleDisplay / IODisplayConnect ==="
    ioreg -lw0 -r -c NVRMNVDAFramebuffer 2>&1 || true
    echo ""
    ioreg -lw0 -r -c NVRMBootFB 2>&1 || true
    echo ""
    ioreg -lw0 -r -c AppleDisplay 2>&1 || true
    echo ""
    ioreg -lw0 -r -c IODisplayConnect 2>&1 || true
} > "${OUT_DIR}/05-ioreg-display-gpu.txt"
echo "[5/5] 05-ioreg-display-gpu.txt"

# 6. Resumo automatico dos indicadores criticos
{
    echo "=== RESUMO RAPIDO DE VALIDACAO EDID / NULLMOTH ==="
    echo "--- Evidencia de EDID override no boot anterior ---"
    grep -iE 'edid override|NVKMS refused|RLD advertized|1920x1440|scanout|pixel clock' "${OUT_DIR}/03-kernel-previous-boot-nvrm.txt" | head -n 40 || true
    echo ""
    echo "--- Evidencia de EDID override no boot atual ---"
    grep -iE 'edid override|NVKMS refused|RLD advertized|1920x1440|scanout|pixel clock' "${OUT_DIR}/03b-kernel-current-boot-nvrm.txt" | head -n 40 || true
    echo ""
    echo "--- Metal / VRAM / Resolucao atual ---"
    grep -iE 'Chipset Model|VRAM|Metal|Resolution|UI Looks like|Main Display|Online' "${OUT_DIR}/02-gpu-and-displays.txt" || true
} > "${OUT_DIR}/SUMMARY.txt"

echo ""
echo "=================================================================="
echo " COLETA CONCLUIDA!"
echo " Pasta gerada: ${OUT_DIR}"
echo "=================================================================="
cat "${OUT_DIR}/SUMMARY.txt"