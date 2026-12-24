#!/bin/bash
# install-edid.sh — Instalacao segura do EDID override 6318-1901.bin (VXpro VX-215X)
# Compativel com macOS Tahoe 26.x e NullMoth NVIDIA Driver v3.1+
set -euo pipefail

EXPECTED_SHA256="c9b57752ac204631d86673dd8a0efcf2470fcf49a8270e653971db75055aee69"
EXPECTED_SIZE="256"
EDID_FILENAME="6318-1901.bin"
NULLMOTH_DIR="/Library/NullMoth"
OVERRIDE_DIR="${NULLMOTH_DIR}/edid-override"
BACKUP_DIR="${NULLMOTH_DIR}/edid-override-backups"
TARGET_FILE="${OVERRIDE_DIR}/${EDID_FILENAME}"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE_FILE="${SCRIPT_DIR}/${EDID_FILENAME}"

echo "=================================================================="
echo " NullMoth EDID Override — Instalador Seguro (${EDID_FILENAME})"
echo "=================================================================="

# 1. Confirmar execucao no macOS (nao Recovery)
if [ "$(uname -s)" != "Darwin" ]; then
    echo "ERRO: Este script deve ser executado exclusivamente no macOS." >&2
    exit 1
fi

if [ ! -d "/System/Library/CoreServices" ] || [ -d "/System/Installation" ]; then
    echo "ERRO: Ambiente Recovery detectado ou sistema raiz invalido." >&2
    echo "Execute este script dentro do macOS instalado (ex: via '1401: Start once without NVIDIA driver')." >&2
    exit 1
fi

echo "[OK] Sistema macOS detectado: $(sw_vers -productName) $(sw_vers -productVersion) (Build $(sw_vers -buildVersion))"

# 2. Exigir privilegios de root
if [ "$(id -u)" -ne 0 ]; then
    echo "ERRO: Execute com privilegios administrativos (sudo):" >&2
    echo "  sudo bash \"$0\"" >&2
    exit 1
fi

# 3. Verificar existencia do NullMoth instalado
echo ""
echo "--- Verificando instalacao do NullMoth ---"
MISSING_NM=0
for kext in NVRM.kext NVRMFB.kext NVAccel.kext NVRMAGDC.kext; do
    KPATH="/Library/Extensions/${kext}"
    if [ -d "${KPATH}" ]; then
        KVER="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "${KPATH}/Contents/Info.plist" 2>/dev/null || echo 'desconhecida')"
        echo "[OK] Encontrado: ${KPATH} (versao ${KVER})"
    else
        echo "[AVISO] Nao encontrado: ${KPATH}"
        MISSING_NM=1
    fi
done

if [ ! -d "/Library/Extensions/NVRMFB.kext" ]; then
    echo "ERRO: NVRMFB.kext nao encontrado em /Library/Extensions." >&2
    echo "O driver NullMoth precisa estar instalado antes de aplicar o EDID override." >&2
    exit 1
fi

if [ "${MISSING_NM}" -ne 0 ]; then
    echo "[AVISO] Alguma kext secundaria do NullMoth nao foi encontrada, mas NVRMFB.kext existe."
fi

# 4. Validar arquivo fonte e SHA-256 do EDID corrigido
echo ""
echo "--- Validando arquivo EDID de origem ---"
if [ ! -f "${SOURCE_FILE}" ]; then
    echo "ERRO: Arquivo de origem nao encontrado: ${SOURCE_FILE}" >&2
    exit 1
fi

ACTUAL_SIZE="$(stat -f '%z' "${SOURCE_FILE}")"
if [ "${ACTUAL_SIZE}" != "${EXPECTED_SIZE}" ]; then
    echo "ERRO: Tamanho invalido! Esperado=${EXPECTED_SIZE} bytes, Obtido=${ACTUAL_SIZE} bytes." >&2
    exit 1
fi

ACTUAL_SHA256="$(shasum -a 256 "${SOURCE_FILE}" | awk '{print tolower($1)}')"
if [ "${ACTUAL_SHA256}" != "${EXPECTED_SHA256}" ]; then
    echo "ERRO: SHA-256 NAO confere!" >&2
    echo "  Esperado: ${EXPECTED_SHA256}" >&2
    echo "  Obtido  : ${ACTUAL_SHA256}" >&2
    exit 1
fi
echo "[OK] Origem validada: ${SOURCE_FILE}"
echo "     Tamanho : ${ACTUAL_SIZE} bytes"
echo "     SHA-256 : ${ACTUAL_SHA256}"

# 5. Criar diretorios com permissoes seguras (root:wheel 0755)
echo ""
echo "--- Preparando diretorios em ${NULLMOTH_DIR} ---"
mkdir -p "${OVERRIDE_DIR}"
chown root:wheel "${NULLMOTH_DIR}" "${OVERRIDE_DIR}"
chmod 0755 "${NULLMOTH_DIR}" "${OVERRIDE_DIR}"
echo "[OK] Diretorio pronto: ${OVERRIDE_DIR} (root:wheel, 0755)"

# 6. Backup de eventual override preexistente
if [ -e "${TARGET_FILE}" ]; then
    mkdir -p "${BACKUP_DIR}"
    chown root:wheel "${BACKUP_DIR}"
    chmod 0755 "${BACKUP_DIR}"
    STAMP="$(date '+%Y%m%d-%H%M%S')"
    BAK_FILE="${BACKUP_DIR}/${EDID_FILENAME}.${STAMP}.bak"
    cp -p "${TARGET_FILE}" "${BAK_FILE}"
    echo "${BAK_FILE}" > "${BACKUP_DIR}/.last_backup"
    chmod 0644 "${BAK_FILE}" "${BACKUP_DIR}/.last_backup"
    chown root:wheel "${BAK_FILE}" "${BACKUP_DIR}/.last_backup"
    echo "[BACKUP] Override preexistente salvo em: ${BAK_FILE}"
else
    echo "[INFO] Nenhum override preexistente encontrado em ${TARGET_FILE}."
fi

# 7. Instalar exclusivamente 6318-1901.bin com root:wheel e 0644
echo ""
echo "--- Instalando ${TARGET_FILE} ---"
cp "${SOURCE_FILE}" "${TARGET_FILE}"
xattr -c "${TARGET_FILE}" 2>/dev/null || true
chown root:wheel "${TARGET_FILE}"
chmod 0644 "${TARGET_FILE}"

# 8. Validacao final rigorosa (espelhando nvrmFileTrusted + nvrmEdidValid do NVRMFB)
echo ""
echo "--- Validacao final da instalacao ---"
INST_SIZE="$(stat -f '%z' "${TARGET_FILE}")"
INST_UID="$(stat -f '%u' "${TARGET_FILE}")"
INST_GID="$(stat -f '%g' "${TARGET_FILE}")"
INST_PERM="$(stat -f '%Lp' "${TARGET_FILE}")"
INST_SHA256="$(shasum -a 256 "${TARGET_FILE}" | awk '{print tolower($1)}')"

if [ "${INST_SIZE}" != "${EXPECTED_SIZE}" ]; then
    echo "ERRO: Tamanho instalado incorreto (${INST_SIZE})." >&2
    exit 1
fi
if [ "${INST_SHA256}" != "${EXPECTED_SHA256}" ]; then
    echo "ERRO: SHA-256 do arquivo instalado nao confere!" >&2
    exit 1
fi
if [ "${INST_UID}" != "0" ] || [ "${INST_PERM}" != "644" ]; then
    echo "ERRO: Proprietario/permissoes incorretos (uid=${INST_UID}, gid=${INST_GID}, mode=${INST_PERM})." >&2
    exit 1
fi

ls -la "${OVERRIDE_DIR}"
echo ""
echo "=================================================================="
echo " INSTALACAO CONCLUIDA E VALIDADA COM SUCESSO!"
echo "=================================================================="
echo " Arquivo   : ${TARGET_FILE}"
echo " Tamanho   : ${INST_SIZE} bytes"
echo " Dono/Modo : root:wheel (uid=${INST_UID}, gid=${INST_GID}) / 0${INST_PERM}"
echo " SHA-256   : ${INST_SHA256}"
echo ""
echo " IMPORTANTE: Este script NAO reinicia automaticamente."
echo " Quando estiver pronto, reinicie normalmente pelo pendrive OpenCore"
echo " (entrada padrao do macOS, com o driver NullMoth ativo)."
echo "=================================================================="