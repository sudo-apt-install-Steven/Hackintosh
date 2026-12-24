#!/bin/bash
# rollback-edid.sh — Reversao segura do EDID override 6318-1901.bin
# Restaura override preexistente (se houver) ou remove exclusivamente 6318-1901.bin
# Suporta execucao no macOS normal (padrao /) ou em Recovery via --target-root "<caminho>"
set -euo pipefail

EDID_FILENAME="6318-1901.bin"
TARGET_ROOT="/"

while [ $# -gt 0 ]; do
    case "$1" in
        --target-root)
            TARGET_ROOT="${2:-}"
            shift 2
            ;;
        *)
            echo "Uso: sudo bash $0 [--target-root \"/Volumes/Macintosh HD - Data\"]" >&2
            exit 2
            ;;
    esac
done

if [ "$(uname -s)" != "Darwin" ]; then
    echo "ERRO: Este script deve ser executado exclusivamente no macOS." >&2
    exit 1
fi

if [ "$(id -u)" -ne 0 ]; then
    echo "ERRO: Execute com privilegios administrativos (sudo):" >&2
    echo "  sudo bash \"$0\"" >&2
    exit 1
fi

# Normalizar barra final de TARGET_ROOT
TARGET_ROOT="${TARGET_ROOT%/}"
OVERRIDE_DIR="${TARGET_ROOT}/Library/NullMoth/edid-override"
BACKUP_DIR="${TARGET_ROOT}/Library/NullMoth/edid-override-backups"
TARGET_FILE="${OVERRIDE_DIR}/${EDID_FILENAME}"
LAST_BAK_PTR="${BACKUP_DIR}/.last_backup"

echo "=================================================================="
echo " NullMoth EDID Override — Rollback Seguro (${EDID_FILENAME})"
echo "=================================================================="
echo " Alvo: ${TARGET_FILE}"

# Verificar se ha backup preexistente registrado
RESTORED=0
if [ -f "${LAST_BAK_PTR}" ]; then
    BAK_PATH="$(cat "${LAST_BAK_PTR}")"
    # Ajustar prefixo se --target-root foi informado
    if [ -n "${TARGET_ROOT}" ] && [ ! -f "${BAK_PATH}" ] && [ -f "${TARGET_ROOT}${BAK_PATH}" ]; then
        BAK_PATH="${TARGET_ROOT}${BAK_PATH}"
    fi
    if [ -f "${BAK_PATH}" ]; then
        echo "[INFO] Backup preexistente encontrado: ${BAK_PATH}"
        mkdir -p "${OVERRIDE_DIR}"
        cp -p "${BAK_PATH}" "${TARGET_FILE}"
        chown root:wheel "${TARGET_FILE}"
        chmod 0644 "${TARGET_FILE}"
        rm -f "${LAST_BAK_PTR}"
        RESTORED=1
        echo "[OK] Override preexistente restaurado em: ${TARGET_FILE}"
        ls -la "${TARGET_FILE}"
        shasum -a 256 "${TARGET_FILE}"
    fi
fi

if [ "${RESTORED}" -eq 0 ]; then
    if [ -e "${TARGET_FILE}" ]; then
        rm -f "${TARGET_FILE}"
        echo "[OK] Arquivo ${TARGET_FILE} removido com sucesso."
        echo "[INFO] Nenhum outro arquivo do NullMoth foi alterado."
    else
        echo "[INFO] O arquivo ${TARGET_FILE} ja nao existe. Nenhuma alteracao necessaria."
    fi
fi

echo ""
echo "Estado atual de ${OVERRIDE_DIR}:"
ls -la "${OVERRIDE_DIR}" 2>/dev/null || echo "(diretorio inexistente)"
echo ""
echo "IMPORTANTE: Este script NAO reinicia automaticamente."
echo "=================================================================="