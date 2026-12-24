# 03 — Driver Hunt (2ª Geração) e Matriz de Drivers Finais

**Data:** 2026-12-07 | **Política:** Melhor conjunto coerente e estável; zero kexts experimentais carregados no kernel sem autorização.

---

## 1. Auditoria de Versões Oficiais e Comunitárias (GitHub 2026-12-07)

| Componente | Versão Ativa | Última Release Encontrada | Decisão Técnica |
|---|---|---|---|
| **NullMoth NVIDIA** | **`v3.2`** (`2026-12-04`) | `v3.2` (`nullmoth/nvidia-macos-driver`) | **Mantido** — já estamos na última release oficial! |
| **Wi-Fi (`itlwm`)** | **`2.3.0`** + `HeliPort 1.5.0` | `ForbiddenItlwm v0.7.0-beta.3` (`2026-12-07`) | **Mantido `itlwm` na GOLDEN**; `ForbiddenItlwm` não suporta AWDL/AirDrop em Intel 7265 (série 7000) e é beta; ícone duplicado resolvido limpamente no `ControlCenter` |
| **Bluetooth** | **`IntelBluetoothFirmware 2.5.0`** + `BlueToolFixup 2.7.3` | `lshbluesky v2.5.4` (`2026-12-05`) | **Mantido `2.5.0`** (`State: On`, `0` crashes, `IntelBTPatcher` desativado); `2.5.4` fica como candidato controlado somente se teste físico BLE falhar |
| **Ethernet** | **`RealtekRTL8111 2.4.2`** | `2.4.2` | **Mantido** — `1000baseT`, `en0 IOBuiltin=Yes`, 100% estável |
| **USB** | **`USBToolBox 1.2.0`** + `UTBDefault` | `1.2.0` | **Mantido** (H55 tem apenas 2× EHCI, abaixo do limite de 15 portas); guia de mapeamento físico em `USB/PROCEDIMENTO-TESTE-PORTAS-USB.md` |
| **Sensores / SMC** | **`VirtualSMC` + `SMCProcessor` + `SMCSuperIO 1.3.9`** | `1.3.9` | **Mantido** — `Nuvoton NCT6779D` lendo `CPUFAN` real |
| **CPU / NVMe / Misc** | `Lilu`, `AMFIPass`, `CpuTscSync`, `NVMeFix`, `RestrictEvents`, `WhateverGreen` | Atualizados na `EFI-MAC` | **Mantido**; `IONDRVSupport` bloqueado conforme requisito NullMoth |
| **Áudio Onboard (`AppleALC`)** | Não instalado | N/A | **Intencionalmente omitido** — nenhum `HDEF` existe no barramento PCI; `AppleUSBAudio` + `NMXAudio 1.0.0` cobrem 100% do áudio real |
