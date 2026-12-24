# 09 — Mapeamento USB Real (Chipset Intel H55 + TU116)

**Data:** 2026-12-07 | **Guia Físico:** [PROCEDIMENTO-TESTE-PORTAS-USB.md](file:///Users/steven/Hackintosh/APEX/USB/PROCEDIMENTO-TESTE-PORTAS-USB.md) | **Dump IOReg:** [ioreg-iousb-full.txt](file:///Users/steven/Hackintosh/APEX/USB/ioreg-iousb-full.txt)

---

## 1. Descoberta Real de Hardware USB

- **Placa-mãe SOYO X99-P4 V9.0 (Intel H55):** Possui **2 controladores EHCI USB 2.0** (`EHC1@1D` `8086:3B34` e `EHC2@1A` `8086:3B3C`), cada um com Hub Intel RMH `8087:0020`. **Não possui controlador xHCI USB 3.0 físico.**
- **GPU GTX 1660 SUPER (`H002@0,2` `10DE:1AEC`):** Possui xHCI interno no silício Turing sem conector USB-C físico na placa Leadtek.
- **Limite de 15 portas:** Como cada RMH EHCI tem 6–8 portas (abaixo do limite de 15 portas do macOS), `USBToolBox 1.2.0` + `UTBDefault` + `SSDT-USBX.aml` operam sem perda de portas ativas.

## 2. Portas Mapeadas e Validadas no IORegistry

| LocationID | Controlador | Dispositivo | VID:PID | Velocidade | Conector |
|---|---|---|---|---|---|
| `0x1d110000` | `EHC1` Porta 1 | TGT Sherman Mini 60% (`JP USB Keyboard`) | `0603:9800` | Full-Speed | USB-A Externo |
| `0x1d120000` | `EHC1` Porta 2 | Intel Bluetooth USB | `8087:0a2a` | Full-Speed | **Interno (`255`)** |
| `0x1d150000` | `EHC1` Porta 5 | **Pendrive de Recuperação `1401` (`USB DISK 2.0`)** | `13FE:4300` | **High-Speed (480 Mbps)** | USB-A Externo |
| `0x1d160000` | `EHC1` Porta 6 | YICHIP Wireless Mouse | `3151:3020` | Full-Speed | USB-A Externo |
| `0x1a140000` | `EHC2` Porta 4 | CSCTEK USB Audio and HID | `0573:1573` | Full-Speed | USB-A Externo |

Portas livres frontais/traseiras podem ser catalogadas fisicamente em 2 minutos usando [PROCEDIMENTO-TESTE-PORTAS-USB.md](file:///Users/steven/Hackintosh/APEX/USB/PROCEDIMENTO-TESTE-PORTAS-USB.md).
