# Relatório Técnico — Preparação da Correção EDID HDMI (NullMoth v3.1 + GTX 1660 SUPER)

Data: `2026-12-06`  
Ambiente: Windows 11 IoT Enterprise LTSC (NVMe) + macOS Tahoe 26.7.3 (Kingston SATA)  
Hardware: SOYO SY-X99-D4V8 P4 · Xeon E5-2650 v4 · Leadtek GTX 1660 SUPER (`10DE:21C4`, TU116, 6 GB) · Monitor VXpro VX-215X (`6318-1901`, HDMI)

> **Status da aceleração gráfica:** **Pendente de validação real no macOS.** Todos os backups, auditorias de código-fonte, validações binárias de EDID e scripts de instalação/rollback/diagnóstico foram preparados e verificados no Windows. A aceleração gráfica (Metal) só deverá ser considerada corrigida após inicialização real do macOS com o EDID instalado e validação via `collect-diagnostics.sh`.

---

## 1. Pesquisa Técnica Independente (Código-Fonte Oficial NullMoth `v3.1` e PR `#468`)

Fontes consultadas diretamente no GitHub:
- `https://github.com/nullmoth/nvidia-macos-driver/tree/v3.1`
- `https://github.com/nullmoth/nvidia-macos-driver/blob/v3.1/kexts/NVRMFB/fb/nvrm-fb-safety.h` (linhas 84–130)
- `https://github.com/nullmoth/nvidia-macos-driver/blob/v3.1/kexts/NVRMFB/fb/nvrm-fb.cpp` (linhas 175–236)
- `https://github.com/nullmoth/nvidia-macos-driver/blob/v3.1/docs/TROUBLESHOOTING.md`
- `https://github.com/nullmoth/nvidia-macos-driver/pull/468`

### Confirmações diretas no código da `v3.1`

1. **Suporte nativo na `v3.1`:** **Confirmado.** O PR `#468` (fork externo) foi encerrado sem merge (`Merged: False`), porém a `v3.1` oficial implementa seu próprio carregador de EDID override em `NVRMFB` (`nvrmEdidOverrideRead` e `nvrmDynamicDisplayInfo`).
2. **Caminho e formato do nome (`nvrmEdidOverrideName`):**
   - Caminho exato: `/Library/NullMoth/edid-override/<VVVV>-<PPPP>.bin`
   - Regra exata no código (`nvrm-fb-safety.h:112`): `b[4] = { real[8], real[9], real[11], real[10] }` em 4 dígitos hex **MAIÚSCULOS** (`0123456789ABCDEF`).
   - Para o VXpro VX-215X (`real[8..11] = 63 18 01 19`): vendor `6318` + product `1901` → **`/Library/NullMoth/edid-override/6318-1901.bin`**.
3. **Permissões e confiança (`nvrmFileTrusted`):**
   - `uid == 0 && !(mode & 022)` → proprietário **`root:wheel`** (`uid=0`) e sem permissão de gravação para grupo/outros (**`0644`**).
4. **Validações exigidas no boot (`nvrmEdidValid` + `nvrmEdidSameDisplay`):**
   - Tamanho múltiplo de `128` bytes (`>= 128` e `<= NVKMS_KAPI_EDID_BUFFER_SIZE`), cabeçalho `00 FF FF FF FF FF FF 00`, `(n/128) == e[126] + 1`, soma `mod 256 == 0` por bloco, e `out[8..11] == real[8..11]`.
5. **Momento de carregamento:**
   - Lido uma vez por display handle na primeira chamada de `nvrmDynamicDisplayInfo()` (antes de o NVKMS validar a lista de modos) e reenviado com `dd->overrideEdid = NV_TRUE` em toda chamada subsequente a `getDynamicDisplayInfo`.
6. **Mensagens exatas de diagnóstico (`IOLog` em `nvrm-fb.cpp:189–234`):**
   - Sucesso: `NVRM-fb: edid override /Library/NullMoth/edid-override/6318-1901.bin: 256 bytes in use`
   - Erro permissão: `NVRM-fb: edid override ...: not root-owned or writable by others, ignored`
   - Erro formato/identidade: `NVRM-fb: edid override ...: not a valid EDID for this display, ignored`
   - Recusa NVKMS: `NVRM-fb: edid override for display 0x...: NVKMS refused it`

---

## 2. Validação dos Binários EDID e Evidência nos Logs

### Identificação e SHA-256

| Arquivo | Tamanho | Header | Blocos / Checksums | IDs (`bytes 8..11`) | SHA-256 | Resultado |
|---|---:|---|---|---|---|---|
| `6318-1901.bin` | `256 B` | `00 FF FF FF FF FF FF 00` | B0: `sum=7168 (mod 256=0)` · B1: `sum=5376 (mod 256=0)` | `63 18 01 19` (`XXX` / `0x1901`) | `c9b57752ac204631d86673dd8a0efcf2470fcf49a8270e653971db75055aee69` | **VALIDADO (match exato)** |
| `VX-215X-EDID-original.bin` | `256 B` | `00 FF FF FF FF FF FF 00` | B0: `sum=8192 (mod 256=0)` · B1: `sum=5376 (mod 256=0)` | `63 18 01 19` (`XXX` / `0x1901`) | `db08f96282d8bb97f3192bfb0233858693e769ece56b4821effa76ae4d19939b` | **VALIDADO (match exato)** |

### Diferenças exatas byte-a-byte (`original` → `corrigido` — apenas 9 bytes no Bloco 0)

- **Offsets `35–36` (Established Timings):** `0x3D 0xCF` → `0x21 0x08` (removidos modos > 60 Hz).
- **Offsets `44–45` (Standard Timing #4):** `0xD1 0xCF` (`1920×1080 @ 75 Hz`) → `0x01 0x01` (removido).
- **Offsets `46–47` (Standard Timing #5):** `0xD1 0x4F` (`1920×1440 @ 75 Hz`, ~297 MHz) → `0x01 0x01` (removido).
- **Offset `114` (Range Limits Vmax):** `100 Hz` (`0x64`) → **`60 Hz`** (`0x3C`).
- **Offset `117` (Range Limits Max Pixel Clock):** `250 MHz` (`0x19`) → **`150 MHz`** (`0x0F`, compatível com `1920×1080 @ 60 Hz = 148,5 MHz` e dentro do limite HDMI 1.x de `165 MHz`).
- **Offset `127` (Checksum Bloco 0):** `0x3B` → `0x0C` (`mod 256 = 0`).
- **Preservados intactos:** DTD primário `@54` (`1920×1080 @ 60 Hz`, `148,5 MHz`), nome `VX-215X` e todo o bloco CEA-861 (`128..255`, HDMI VSDB `03 0C 00`).

### Correlação direta encontrada em `E:\NVIDIA-DEBUG.txt`

- Linha `5117`: `(NVRM) NVKMS WARN: GPU:0: RLD advertized maximum pixel clock 250000 KHz violates maximum pixel clock constraint for HDMI` — correspondência exata com o byte `117` (`250 MHz`) corrigido para `150 MHz` no novo EDID.
- Em `E:\previous-boot-kernel-log.txt`, `NVRM`, `NVAccel` e `nvmtl/spvcache` já inicializavam em segundo plano, reforçando que o gargalo está na negociação de modo/EDID HDMI do framebuffer.

---

## 3. Auditoria da EFI Atual no Pendrive `1401` (Somente Leitura — Zero Alteração)

Pendrive validado fisicamente: **`E:`** · Disco `2` · `USB DISK 2.0` · Serial `2F7408055030` · GPT / FAT32 · Rótulo `1401` (`27,84 GiB` livres).

- **ACPI → Add / Patch:**
  - Ativos: `SSDT-EC.aml`, `SSDT-PLUG.aml`, `SSDT-USBX.aml`, **`SSDT-UNC.aml`** e patch **`SOYO X99-P4 V9.0 - RTC ports 0x72-0x73`**.
  - Desativado: `SSDT-SBUS.aml`.
- **UEFI → APFS / Drivers:**
  - `EnableJumpstart = true`, `MinDate = -1`, `MinVersion = -1`, `HfsPlus.efi = true`, `OpenCanopy.efi = true`, `OpenRuntime.efi = true`, `ResetNvramEntry.efi = true`, `apfs_aligned.efi = false`.
- **Misc → Tools (recuperação NullMoth):**
  - `[true] 1401: Remove NVIDIA driver (NullMothSafe.efi)`
  - `[true] 1401: Start once without NVIDIA driver (NullMothSafe.efi)`
- **Misc → Security:** `SecureBootModel = Disabled`, `Vault = Optional`, `ScanPolicy = 0`.
- **NVRAM → Add (`7C436110-AB2A-4BBB-A880-FE41995C9F82`):**
  - `csr-active-config`: `<430A0000>` (`0x0A43`)
  - `boot-args`: `-v debug=0x100 keepsyms=1 npci=0x3000 -ibtcompatbeta revpatch=sbvmm amfi_get_out_of_my_way=0x1 amfi=0x80 ipc_control_port_options=0 gfxrst=4 nvfbhz=60 nvfb=1 nvaccel=1 nvfbheads=4 -nvkmsnosmooth nvrmsettle=10000`
- **NVRAM → Delete:** inclui `boot-args`, `csr-active-config`, `nullmoth-remove`, `ForceDisplayRotationInEFI`, entre outros.
- **Kexts relevantes (`Kernel → Add`):** `Lilu.kext` (`true`), `AMFIPass.kext` (`true`), **`WhateverGreen.kext` (`true`)**, `CpuTscSync.kext`, `NVMeFix.kext`, `RealtekRTL8111.kext`, `RestrictEvents.kext`, `VirtualSMC.kext`, `SMCProcessor.kext`, `USBToolBox.kext`, `UTBDefault.kext`.

### Possíveis conflitos/achados adicionais documentados (NÃO alterados nesta rodada)

1. **`nvfbhz=60` inexistente na `v3.1`:** A busca completa em `v3.1/kexts/NVRMFB/fb/nvrm-fb.cpp` retornou **0 ocorrências** para `nvfbhz`. O argumento é inócuo na v3.1 (o que explica por que o teste prévio com `nvfbhz=60` não impediu os 75 Hz). Mantido intocado agora para isolar o teste do EDID; pode ser removido numa limpeza futura.
2. **`WhateverGreen.kext` ativo:** Está habilitado junto com **`gfxrst=4`**, que é exatamente a mitigação documentada em `v3.1/docs/TROUBLESHOOTING.md` para evitar panic na cópia do boot screen. Ainda assim, caso o EDID override seja carregado com sucesso e persista perda de sinal, testar desabilitar `WhateverGreen.kext` isoladamente (em rodada separada) é um próximo passo lógico.
3. **Versão das kexts no log `NVIDIA-DEBUG.txt`:** O arquivo `E:\NVIDIA-DEBUG.txt` (gerado às `11:37` de `06/12/2026`) registra kexts `v3.2`, anteriores ao downgrade para `v3.1`. O script `install-edid.sh` imprime automaticamente a versão real atualmente instalada em `/Library/Extensions/NVRMFB.kext` antes de instalar o EDID.

---

## 4. Backups Realizados e Arquivos Criados

### Backup integral datado (zero sobrescrita dos backups anteriores)

- **Localização:** `D:\Hackintosh\Backups\2026-12-06_214626_PRE-EDID-FIX\`
  - `EFI-ATUAL-PENDRIVE-1401\` (cópia integral de `E:\EFI\`, incluindo `config-V2-backup.plist`, `config-V3.backup.plist` e `config-V4 final.plist`)
  - `config-plist-separado\config.plist` e `config.backup.plist`
  - `Logs-Pendrive-OpenCore\` (todos os `opencore-*.txt`)
  - `Logs-Diagnostico-macOS\` (`NVIDIA-DEBUG.txt`, `previous-boot-kernel-log.txt`, `IOREG.txt`, `GPU.txt`, `EFI.zip`)
  - `EDID\` (`6318-1901.bin`, `VX-215X-EDID-original.bin`, `EDID-MONITOR.txt`)
  - `SHA256-MANIFEST.txt` (**174 arquivos** com hash SHA-256)
- **Backups prévios preservados intactos:** `EFI-FUNCIONAL-V2`, `Configuracoes-Anteriores`, `pagefile_backup_original.json`.

### Pasta criada no pendrive (`E:\NVIDIA-FIX-EDID\`) + cópia espelho (`D:\Hackintosh\NVIDIA-FIX-EDID\`)

Todos os scripts `.sh` foram gravados em **UTF-8 sem BOM com quebra de linha Unix LF (`\n`, `HasCRLF = False`)** e validados por `SHA-256` (cópia idêntica entre `E:\NVIDIA-FIX-EDID\` e `D:\Hackintosh\NVIDIA-FIX-EDID\`):

| Arquivo | Tamanho | LF Unix | SHA-256 |
|---|---:|---|---|
| `6318-1901.bin` | `256 B` | binário | `c9b57752ac204631d86673dd8a0efcf2470fcf49a8270e653971db75055aee69` |
| `VX-215X-EDID-original.bin` | `256 B` | binário | `db08f96282d8bb97f3192bfb0233858693e769ece56b4821effa76ae4d19939b` |
| `install-edid.sh` | `6.112 B` | Sim (`0x0D` ausente) | `f4519d889cc70842335f9b7f015a15667c2d9ee808e5b8fcacce00342d117159` |
| `rollback-edid.sh` | `2.831 B` | Sim (`0x0D` ausente) | `84a585aa30cf9fc80bfa7af449dcebcf872eb142c26b984d02158464949d38a1` |
| `collect-diagnostics.sh` | `5.656 B` | Sim (`0x0D` ausente) | `3fb60c16b6ea4c593f9db51303c97fd32170f4a4809b2120040e38c1fdb222c0` |
| `README.txt` | `2.474 B` | Sim | `fbd149dacac4ad79ba06bdf4e237b865d4fc6eb62cefebbc1ef32e7ea1d3a365` |

### Integridade da `E:\EFI\` após preparação (prova de zero modificação)

- `E:\EFI\BOOT\BOOTx64.efi`: `c4c8e264ad0f59ea9acd17f48457b1f30dd0b08439e5ac960dcc2043288236e2` (intacto)
- `E:\EFI\OC\OpenCore.efi`: `cd8e3c20c2748e8261a3ac78ab93f70b0508a4a02081ad951593fbc34c641e6e` (intacto)
- `E:\EFI\OC\config.plist`: `8c4e6c68fd9e1366b34f230f4e01b6aad38d99876c2d6c4a63c054407e74555e` (intacto)
- `E:\EFI\OC\ACPI\SSDT-UNC.aml`: `fc19ad99bd586f7984e1df3d899a7b59c0de986f1faed0520dc20e9de44d8180` (intacto)
- `E:\EFI\OC\Tools\NullMothSafe.efi`: `54f03812a91bed6ec7ad755554c520316443c8e08f755d25420f289cb2e9d734` (intacto)

---

## 5. Instruções Exatas para Instalar e Testar o EDID no macOS

1. Reinicie o computador pelo pendrive OpenCore **`1401`**.
2. No menu do OpenCore, escolha **`1401: Start once without NVIDIA driver`** (para entrar no macOS com vídeo básico funcional).
3. No macOS, abra o **Terminal** e execute:
   ```bash
   sudo bash /Volumes/1401/NVIDIA-FIX-EDID/install-edid.sh
   ```
4. Confirme que o script exibe:
   - Versão do `NVRMFB.kext` encontrada;
   - `SHA-256: c9b57752ac204631d86673dd8a0efcf2470fcf49a8270e653971db75055aee69`;
   - `Dono/Modo: root:wheel (uid=0, gid=0) / 0644`;
   - `INSTALACAO CONCLUIDA E VALIDADA COM SUCESSO!`.
5. **Reinicie manualmente** pelo menu Apple (o script não reinicia sozinho) e selecione a **entrada normal do macOS** no OpenCore (com o NullMoth ativo).
6. Se o vídeo estabilizar em **1920 × 1080 @ 60 Hz**, abra o Terminal e rode o coletor para confirmar Metal e o carregamento do EDID:
   ```bash
   sudo bash /Volumes/1401/NVIDIA-FIX-EDID/collect-diagnostics.sh
   ```
   Verifique no `SUMMARY.txt` gerado no pendrive:
   - `NVRM-fb: edid override /Library/NullMoth/edid-override/6318-1901.bin: 256 bytes in use`
   - `VRAM (Total): 6144 MB` e suporte **Metal** listado em `SPDisplaysDataType`.

---

## 6. Procedimento de Recuperação se o Monitor Perder o Sinal

1. Reinicie o computador e dê boot pelo pendrive OpenCore **`1401`**.
2. Selecione **`1401: Start once without NVIDIA driver`** no boot picker do OpenCore.
3. No desktop do macOS, abra o **Terminal** e **primeiro colete os logs do boot que falhou** (para sabermos exatamente o motivo):
   ```bash
   sudo bash /Volumes/1401/NVIDIA-FIX-EDID/collect-diagnostics.sh
   ```
4. Em seguida, reverta o EDID override:
   ```bash
   sudo bash /Volumes/1401/NVIDIA-FIX-EDID/rollback-edid.sh
   ```
5. **Alternativa via macOS Recovery** (se não quiser usar o modo seguro): entre no Recovery → **Utilitários → Terminal** e rode:
   ```bash
   bash /Volumes/1401/NVIDIA-FIX-EDID/rollback-edid.sh --target-root "/Volumes/Macintosh HD - Data"
   ```
   *(Nenhuma opção acima mexe na EFI, no Windows, no NVMe ou nos seus arquivos.)*
