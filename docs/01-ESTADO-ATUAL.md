# 01 — Estado Atual Auditado do Sistema (Baseline APEX)

**Data da Auditoria:** 2026-12-07 14:56–15:04 AMT  
**Sistema Operacional:** macOS Tahoe `26.7.3` (Build `25G342`, Darwin `25.6.0` `RELEASE_X86_64`)  
**Uptime Contínuo:** `4h 04m+` sem congelamentos nem kernel panics  
**Espaço Livre APFS (`/`):** `56 GiB` livres antes da cópia do Obsidian (`100 GiB` container APFS `disk2`, `TRIM Support: Yes`)

---

## 1. Componentes Ativos Confirmados no Kernel e Userland

| Camada | Componente / Versão | Estado Validado |
|---|---|---|
| **Bootloader** | OpenCore `1.0.9` em `EFI-MAC` (`disk1s3`, UUID `84568D8D-6A9A-3726-BC4D-EB0BAB06F39A`) | Boot autônomo pelo SSD sem pendrive `1401`; `OpenCanopy` ativo |
| **GPU / Driver** | NullMoth `3.2` (`NVRM`, `NVRMFB`, `NVAccel`, `NVRMAGDC 3.2`, `NMXAudio 1.0.0`, fw `620.70.06`, `gpuboost=1`) | Metal 4, **OpenGL 4.1 Core em GPU**, **Vulkan 1.4.363 Mesa NVK**, HEVC HW + H.264 NVDEC |
| **EDID HDMI** | `/Library/NullMoth/edid-override/6318-1901.bin` (`256 B`, `root:wheel 0644`) | SHA-256 `c9b57752ac204631d86673dd8a0efcf2470fcf49a8270e653971db75055aee69` — **intacto** |
| **Wi-Fi** | `itlwm 2.3.0` + `HeliPort 1.5.0` (`en2`) | Ativo; **ícone duplicado do ControlCenter removido na fase APEX** |
| **Ethernet** | `RealtekRTL8111 2.4.2` (`en0`, `1000baseT full-duplex`, `IOBuiltin=Yes`) | Ativo e preservado para recuperação e Apple Services |
| **Bluetooth** | `IntelBluetoothFirmware 2.5.0` + `BlueToolFixup 2.7.3` (`IntelBTPatcher` desativado) | `State: On` (`v4352 c4352`), `0` crashes `BlueTool` |
| **USB** | `USBToolBox 1.2.0` + `UTBDefault` + `SSDT-USBX.aml` | `EHC1@1D` + `EHC2@1A` (Intel H55) mapeados no IORegistry |
| **Áudio** | `AppleUSBAudio` (`CSCTEK 0573:1573`, Out 2ch + Mic 1ch 48kHz) + `NMXAudio 1.0.0` (HDMI) | Funcional; sem `HDEF` PCI onboard |
| **Sensores** | `VirtualSMC 1.3.9` + `SMCProcessor 1.3.9` + `SMCSuperIO 1.3.9` (`Nuvoton NCT6779D`) + `Stats.app` | `CPUFAN ~1888–1898 RPM` real |
| **Teclado** | TGT Sherman Mini 60% (`0603:9800`) via `hidutil --matching` exclusivo + LaunchAgent | **Corrigido e validado ao vivo na fase APEX** |
| **Liquid Glass** | `reduceTransparency=0`, `reduceMotion=0` | Preservado integralmente |
| **Idioma / Hora** | `pt_BR`, NTP `time.apple.com` (`+0.285 s`), `America/Porto_Velho` | Validado |
