# 12 — Áudio Completo e Auditoria de Controladores

**Data:** 2026-12-07 | **Evidência:** `system_profiler SPAudioDataType` + `ioreg -r -c IOPCIDevice`

---

## 1. Dispositivos Reais Ativos

| Dispositivo | Driver | Canais / Taxa | Papel |
|---|---|---|---|
| **CSCTEK USB Audio and HID (`0573:1573`)** | `AppleUSBAudio (860.2)` | **Saída 2ch + Microfone 1ch @ 48 kHz** | **Dispositivo Padrão de Saída e Entrada** (preservado e funcional) |
| **NVIDIA (0x0099) HDMI/DP 8ch (`10DE:1AEB`)** | `NullMoth NMXAudio (1.0.0)` | 3 endpoints HDMI/DP @ 48 kHz | Áudio digital via HDMI |

## 2. Áudio Onboard (`HDEF`)

- A varredura completa do barramento PCI confirmou que **não há dispositivo `HDEF` / Intel HDA onboard (`8086:3B56`)** enumerado pela placa SOYO X99-P4 V9.0 (apenas `10DE:1AEB` da GPU).
- Conforme diretriz técnica, **`AppleALC` não foi instalado**, evitando kexts ociosos ou conflitos com `NMXAudio`.
