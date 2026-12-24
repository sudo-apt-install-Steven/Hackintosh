# Hackintosh X99 + GTX 1660 SUPER — macOS 26.7.3 Tahoe (OpenCore 1.0.9 + NullMoth 3.2)

Repositório completo, documentado e validado do **Hackintosh APEX** rodando **macOS Tahoe `26.7.3` (Build `25G342`, Darwin `25.6.0`, `x86_64`)** com aceleração gráfica real (**Metal, Vulkan 1.4, OpenGL 4.1 e VideoToolbox NVDEC/HEVC**) em placa **NVIDIA GeForce GTX 1660 SUPER (TU116)** sobre plataforma **SOYO SY-X99-D4V8 P4 + Intel Xeon E5-2650 v4**.

> **Nota sobre arquivos pesados:** Imagens de Recovery do macOS (`com.apple.recovery.boot`) e instaladores binários do driver NullMoth (`1401-Mac-3.2.dmg` / `nullmoth-nvidia-3.2.tar.gz`) **não** são versionados neste repositório por tamanho e licença; todas as versões exatas, links oficiais e fixes estão documentados abaixo para reprodução completa.
>
> **Histórico legado:** A configuração anterior (**macOS Sonoma + RX 580 2048SP Duex com BIOS mod RX 470 ASUS**) foi preservada em [`legacy/EFI-Sonoma-RX580.rar`](legacy/EFI-Sonoma-RX580.rar).

---

## 0. Versões Exatas Utilizadas (Stack Validada)

| Camada | Componente | Versão / Build Exata | Origem / Observação |
|---|---|---|---|
| **Sistema Operacional** | **macOS Tahoe** | **`26.7.3`** (Build `25G342`, Darwin `25.6.0`) | `RELEASE_X86_64` |
| **Bootloader** | **OpenCore** | **`1.0.9`** (`OpenCanopy` + `HfsPlus` + `OpenRuntime` + `ResetNvramEntry`) | Incluído em [`EFI/`](EFI/) (`SMBIOS MacPro7,1` sanitizado) |
| **Driver NVIDIA** | **NullMoth NVIDIA** | **`v3.2`** (`2026-12-04`, fw `620.70.06`, `gpuboost=1`) | Baixar em [`nullmoth/nvidia-macos-driver`](https://github.com/nullmoth/nvidia-macos-driver) (`1401-Mac-3.2.dmg` ou `nullmoth-nvidia-3.2.tar.gz`) |
| **Vulkan Userland** | **Mesa NVK** | **`26.3.0-rc3`** (Vulkan `1.4.363`) | Instalado com NullMoth `v3.2` + [`configs/nullmoth_nvk_icd.json`](configs/nullmoth_nvk_icd.json) |
| **Áudio HDMI** | **NMXAudio** | **`1.0.0`** | Incluído no pacote NullMoth `v3.2` |
| **Wi-Fi Client** | **HeliPort** | **`1.5.0`** | Baixar em [`OpenIntelWireless/HeliPort`](https://github.com/OpenIntelWireless/HeliPort) (usado com `itlwm 2.3.0`) |
| **EDID Override** | **VX-215X 150 MHz / 60 Hz** | `6318-1901.bin` (`256 B`) | Incluído em [`NVIDIA-FIX-EDID/`](NVIDIA-FIX-EDID/) |
| **Segurança / SIP** | `csr-active-config` | `430a0000` (`0x0A43`) | `SecureBootModel=Disabled`, `Vault=Optional` (exigido pelo NullMoth/AMFIPass) |

### Kexts Ativas na `EFI/OC/Kexts/` (Versões Exatas)

- `Lilu.kext` (`1.7.3`)
- `VirtualSMC.kext` (`1.3.9`) + `SMCProcessor.kext` (`1.3.9`) + `SMCSuperIO.kext` (`1.3.9` — Nuvoton NCT6779D)
- `AMFIPass.kext` (`1.4.1`)
- `WhateverGreen.kext` (`1.7.2` — usado com `gfxrst=4`)
- `CpuTscSync.kext` (`1.1.3`)
- `NVMeFix.kext` (`1.1.4`)
- `RestrictEvents.kext` (`1.1.7`)
- `RealtekRTL8111.kext` (`2.4.2`)
- `itlwm.kext` (`2.3.0`)
- `IntelBluetoothFirmware.kext` (`2.5.0`) + `BlueToolFixup.kext` (`2.7.3`) *(observação: `IntelBTPatcher` mantido desativado)*
- `USBToolBox.kext` (`1.2.0`) + `UTBDefault.kext` (`1.0`)

### Fixes Críticos Aplicados (`ACPI`, `Kernel` e `NVRAM`)

1. **ACPI (`EFI/OC/ACPI/`):** `SSDT-EC.aml`, `SSDT-PLUG.aml`, `SSDT-USBX.aml` e **`SSDT-UNC.aml`** (fix de uncore para X99/Broadwell-EP).
2. **ACPI Patch:** `SOYO X99-P4 V9.0 - RTC ports 0x72-0x73` (correção de RTC na DSDT OEM da X99-P4).
3. **Kernel → Block:** `com.apple.iokit.IONDRVSupport` bloqueado para impedir que o `IONDRVFramebuffer` roube o índice 0 do `NVRMFB` (requisito do NullMoth).
4. **Ferramenta de Recuperação (`EFI/OC/Tools/`):** `NullMothSafe.efi` configurada com duas entradas no OpenCanopy (`1401: Start once without NVIDIA driver` e `1401: Remove NVIDIA driver`).
5. **EDID HDMI Fix (`NVIDIA-FIX-EDID/6318-1901.bin`):** limita o pixel clock de `250 MHz` → `150 MHz` e Vmax `100 Hz` → `60 Hz`, eliminando tela preta HDMI no NVKMS.
6. **Boot-args completos em `NVRAM → Add → 7C436110-AB2A-4BBB-A880-FE41995C9F82`:**
   ```text
   -v debug=0x100 keepsyms=1 npci=0x3000 -ibtcompatbeta revpatch=sbvmm amfi_get_out_of_my_way=0x1 amfi=0x80 ipc_control_port_options=0 gfxrst=4 nvfbhz=60 nvfb=1 nvaccel=1 nvfbheads=4 -nvkmsnosmooth nvrmsettle=10000
   ```

---

## 1. Especificações de Hardware Validadas

| Componente | Modelo / Detalhe | Status no macOS 26 Tahoe |
|---|---|---|
| **Placa-mãe** | SOYO SY-X99-D4V8 P4 (`X99-P4 V9.0`, chipset Intel H55 reciclado, BIOS AMI `5.11`) | Funcional (patch RTC `0x72-0x73` + `SSDT-UNC.aml`) |
| **Processador** | Intel Xeon E5-2650 v4 (Broadwell-EP, 12c/24t, `2.20–2.90 GHz`, AVX2) | Funcional (`CpuTscSync` + `SSDT-PLUG`) |
| **Memória RAM** | 16 GB DDR4 REG ECC (`1x16 GB`) | Funcional (`SMBIOS MacPro7,1`) |
| **Placa de Vídeo** | Leadtek NVIDIA GeForce GTX 1660 SUPER 6 GB GDDR6 (`10DE:21C4`, TU116) | **Metal + Vulkan 1.4 + OpenGL 4.1 + HEVC/H.264 HW** via NullMoth `v3.2` |
| **Monitor (HDMI)** | VXpro VX-215X (`1920x1080 @ 60 Hz`) | **Funcional** com EDID override [`NVIDIA-FIX-EDID/6318-1901.bin`](NVIDIA-FIX-EDID/6318-1901.bin) |
| **Ethernet** | Realtek RTL8111H Gigabit (`10EC:8168`, `en0`, `IOBuiltin=Yes`) | Funcional (`RealtekRTL8111 2.4.2`) |
| **Wi-Fi** | Intel Wireless-AC 7265 (`8086:095A`, `en2`) | Funcional (`itlwm 2.3.0` + `HeliPort 1.5.0`) |
| **Bluetooth** | Intel Bluetooth USB (`8087:0a2a`) | `State: On`, 0 crashes (`IntelBluetoothFirmware 2.5.0` + `BlueToolFixup 2.7.3`) |
| **Áudio** | HDMI/DP via GPU (`NMXAudio 1.0.0`) + Headset/DAC USB (`AppleUSBAudio`) | Funcional (placa H55 não possui `HDEF` PCI onboard) |
| **Armazenamento** | Kingston SA400 240 GB SATA (macOS APFS + `EFI-MAC`, `TRIM: Yes`) + NVMe UMIS 128 GB (Windows 11 preservado) | Dual-boot isolado e validado |
| **Sensores** | Nuvoton NCT6779D (`VirtualSMC` + `SMCProcessor` + `SMCSuperIO 1.3.9`) | `CPUFAN` + CPU temps reais |

---

## 2. Estrutura do Repositório

```text
.
├── EFI/                      # OpenCore 1.0.9 (Golden 3.2) — SMBIOS sanitizado!
│   ├── BOOT/
│   └── OC/
│       ├── ACPI/             # SSDT-EC, SSDT-PLUG, SSDT-UNC, SSDT-USBX
│       ├── Drivers/          # OpenRuntime, OpenCanopy, HfsPlus, ResetNvramEntry
│       ├── Kexts/            # Lilu, VirtualSMC, AMFIPass, WhateverGreen, itlwm, etc.
│       ├── Tools/            # NullMothSafe.efi (recuperação de vídeo em 1 clique)
│       └── config.plist      # Sanitizado (requer GenSMBIOS antes de usar)
├── NVIDIA-FIX-EDID/          # Correção EDID HDMI 150 MHz / 60 Hz para GTX 1660S + NullMoth
│   ├── 6318-1901.bin         # EDID corrigido (256 B, SHA-256 verificado)
│   ├── VX-215X-EDID-original.bin
│   ├── install-edid.sh       # Instala em /Library/NullMoth/edid-override/ com root:wheel 0644
│   ├── rollback-edid.sh      # Reverte com segurança (inclusive pelo Recovery)
│   └── collect-diagnostics.sh
├── configs/                  # nvrm610.conf e nullmoth_nvk_icd.json (Vulkan NVK)
├── scripts/                  # Scripts auxiliares (teclado ABNT2/Ctrl-Cmd e espelhamento USB)
├── docs/                     # Relatórios técnicos completos do Hackintosh APEX
└── legacy/                   # EFI anterior (macOS Sonoma + RX 580 2048SP)
```

---

## 3. Benchmarks e Capacidades Reais Comprovadas

| Teste / Pipeline | Resultado Medido |
|---|---|
| **Metal (NVMTL + `gpuboost=1`)** | `30,0 GFLOP/s` GEMM (+9,1% com boost), jitter `0,002 ms`, Liquid Glass ativo |
| **Vulkan 1.4 (Mesa NVK `26.3.0-rc3`)** | 1M FMA em `0,339 ms` (`34,60 GB/s`); LLM `Qwen2.5-Coder-1.5B` a **`102,15 tok/s`** (`7,93x` mais rápido que o Xeon 12c) |
| **OpenGL 4.1 Core** | Acelerado em GPU (`NVIDIA GeForce GTX 1660 SUPER — NVMTL over NVK TU116-B`, `GL_MAX_TEXTURE_SIZE = 16384`) |
| **VideoToolbox (NVENC/NVDEC)** | HEVC 1080p `EncHW=YES` + `DecHW=YES` (`136,3 FPS`); H.264 1080p `DecHW=YES` |
| **Estabilidade** | 4h+ uptime contínuo, 517.793+ frames IOP, 0 freezes, 0 kernel panics, 99,81% liberação BAR1 |

---

## 4. Configurações Recomendadas de BIOS (SOYO X99-P4 / AMI 5.11)

- **Disable (Desativar):**
  - Fast Boot
  - Secure Boot
  - CSM (ou manter UEFI Only para vídeo/armazenamento)
  - Serial / Parallel Port (se disponível)
  - Intel SGX / CFG Lock (se aparecer; caso não exista, `AppleXcpmCfgLock` está habilitado no `config.plist`)
- **Enable (Ativar):**
  - Above 4G Decoding
  - SATA Mode: **AHCI**
  - EHCI Hand-off / XHCI Hand-off
  - VT-x (opcional, para virtualização)

---

## 5. Passo a Passo de Uso e Instalação

### Passo 1 — Gerar seu próprio SMBIOS (Obrigatório)

Por segurança, os identificadores pessoais em [`EFI/OC/config.plist`](EFI/OC/config.plist) foram sanitizados (`REPLACE_WITH_GENSMBIOS_*`). Antes de dar boot:

1. Baixe o **[GenSMBIOS](https://github.com/corpnewt/GenSMBIOS)** e o **[ProperTree](https://github.com/corpnewt/ProperTree)**.
2. Gere novos dados para **`MacPro7,1`**.
3. Preencha em `PlatformInfo → Generic` no `EFI/OC/config.plist`:
   - `MLB`
   - `ROM` (endereço MAC da placa de rede ou 6 bytes aleatórios válidos)
   - `SystemSerialNumber`
   - `SystemUUID`

### Passo 2 — Instalação do macOS 26 Tahoe

1. Copie a pasta `EFI/` para a partição FAT32 do seu pendrive de boot (ou partição `EFI-MAC` dedicada).
2. Inicialize pelo pendrive (`F11` na BIOS AMI) e instale o **macOS 26 Tahoe** em uma partição **APFS** dedicada (em dual-boot, nunca altere a partição EFI do Windows).
3. **Tela preta no Setup Assistant (antes do driver GPU):** Se o primeiro boot sem aceleração exibir apenas cursor preto, entre novamente no Recovery → Utilitários → Terminal e execute o `finish-setup.sh` do projeto NullMoth para criar o usuário inicial.

### Passo 3 — Driver NVIDIA NullMoth `v3.2` (GTX 1660 SUPER)

1. Baixe a release oficial `v3.2` em [`nullmoth/nvidia-macos-driver`](https://github.com/nullmoth/nvidia-macos-driver).
2. Instale pelo app **1401** (`1401-Mac-3.2.dmg`) ou via `sudo ./install.sh` do pacote `nullmoth-nvidia-3.2.tar.gz`.
3. Permita as extensões do sistema em **Ajustes do Sistema → Privacidade e Segurança** e reinicie.
   > *Nota:* O primeiro boot com o driver pode pausar por ~1 minuto em `PCI configuration end` durante a inicialização do GSP.

### Passo 4 — Correção EDID HDMI (Se o monitor perder sinal / tela preta em 75 Hz / >165 MHz)

Monitores HDMI 1.4 como o **VXpro VX-215X** anunciam pixel clock máximo de `250 MHz` / `75–100 Hz` no EDID original, o que faz o NVKMS recusar o modo HDMI. O pacote em [`NVIDIA-FIX-EDID/`](NVIDIA-FIX-EDID/) limita o EDID para `150 MHz` / `60 Hz` (`1920x1080 @ 60 Hz = 148,5 MHz`), com checksums validados:

```bash
# 1. Entre pelo OpenCore em "Start once without NVIDIA driver" (NullMothSafe.efi)
# 2. Instale o EDID override com permissões root:wheel 0644:
sudo bash ./NVIDIA-FIX-EDID/install-edid.sh

# 3. Reinicie normalmente com o driver NVIDIA ativo e valide:
sudo bash ./NVIDIA-FIX-EDID/collect-diagnostics.sh
```

Para detalhes completos da análise byte-a-byte, consulte [`docs/CORRECAO-EDID-HDMI-GTX1660S.md`](docs/CORRECAO-EDID-HDMI-GTX1660S.md).

### Passo 5 — Wi-Fi (`itlwm` + `HeliPort`) e Teclado ABNT2

- **Wi-Fi:** Instale o **[HeliPort](https://github.com/OpenIntelWireless/HeliPort)** (`1.5.0+`) para conectar redes via `itlwm.kext`.
- **Teclado (Ctrl+C / Ctrl+V estilo Windows):** Veja [`scripts/aplicar-teclado-tgt-sherman.sh`](scripts/aplicar-teclado-tgt-sherman.sh) e [`docs/10-TECLADO-TGT-SHERMAN.md`](docs/10-TECLADO-TGT-SHERMAN.md).

---

## 6. Recuperação Emergencial e Rollback

- **Tela preta após atualizar driver ou EDID:**
  1. Dê boot pelo pendrive OpenCore (`F11`).
  2. Selecione **`1401: Start once without NVIDIA driver`** (`NullMothSafe.efi`).
  3. Reverta o EDID com `sudo bash ./NVIDIA-FIX-EDID/rollback-edid.sh` (ou use `1401: Remove NVIDIA driver` se necessário).
- Guias completos em [`docs/RECUPERACAO-EMERGENCIAL.md`](docs/RECUPERACAO-EMERGENCIAL.md) e [`docs/ROLLBACK.md`](docs/ROLLBACK.md).

---

## 7. Documentação Técnica Detalhada (`docs/`)

- [`00-RESUMO-EXECUTIVO.md`](docs/00-RESUMO-EXECUTIVO.md) — Matriz completa de 30 critérios validados
- [`02-INVENTARIO-HARDWARE.md`](docs/02-INVENTARIO-HARDWARE.md) — Mapa PCI/ACPI e periféricos reais
- [`03-DRIVERS-FINAIS.md`](docs/03-DRIVERS-FINAIS.md) — Matriz de kexts e versões
- [`04-NVIDIA-ABSOLUTE.md`](docs/04-NVIDIA-ABSOLUTE.md) — Pilha gráfica GTX 1660 SUPER + NullMoth 3.2
- [`06-METAL-VULKAN-OPENGL.md`](docs/06-METAL-VULKAN-OPENGL.md) — Testes Metal, Vulkan 1.4 e OpenGL 4.1
- [`07-WIFI-NATIVO.md`](docs/07-WIFI-NATIVO.md) — Configuração Intel AC 7265 (`itlwm` + `HeliPort`)
- [`13-VIDEOTOOLBOX.md`](docs/13-VIDEOTOOLBOX.md) — Aceleração de vídeo HEVC/H.264
- [`22-SEGURANCA.md`](docs/22-SEGURANCA.md) — Revisão de segurança, SIP/AMFI e firewall
- [`CORRECAO-EDID-HDMI-GTX1660S.md`](docs/CORRECAO-EDID-HDMI-GTX1660S.md) — Engenharia reversa e validação do EDID HDMI
- [`CHANGELOG.md`](docs/CHANGELOG.md) — Histórico de evolução do projeto
