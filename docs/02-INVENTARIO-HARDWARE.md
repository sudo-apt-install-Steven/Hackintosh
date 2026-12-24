# 02 — Inventário Completo de Hardware (PCI, USB, Armazenamento e Periféricos)

**Data:** 2026-12-07 | **Plataforma:** SOYO SY-X99-D4V8 P4 (`X99-P4 V9.0`, BIOS AMI `5.11`, SMBIOS `MacPro7,1`)

---

## 1. Plataforma e Processamento

- **CPU:** Intel Xeon E5-2650 v4 (Broadwell-EP, `12c/24t`, `2.20 GHz` base / `2.90 GHz` turbo, AVX2, VMX, x86-64).
- **Memória:** `16 GiB` DDR4 REG ECC (`17179869184` bytes).
- **Chipset Físico:** Intel 5 Series / H55 reciclado (`LPC0@1F` `8086:3B06`, `SAT1@1F,2` `8086:3B22` SATA II 3 Gbps, `SMBS@1F,3` `8086:3B30`).

---

## 2. Mapa Real do Barramento PCI (`ioreg -r -c IOPCIDevice`)

| Nó ACPI | PCI ID | Classe | Descrição Real |
|---|---|---|---|
| `GFX0@0` | `10DE:21C4` | `030000` | Leadtek NVIDIA GeForce GTX 1660 SUPER (TU116, 6 GB GDDR6, `336 GB/s`, 256 MB BAR1) |
| `H001@0,1` | `10DE:1AEB` | `040300` | NVIDIA TU116 High Definition Audio (HDMI/DP via `NMXAudio 1.0.0`) |
| `H002@0,2` | `10DE:1AEC` | `0C0330` | NVIDIA TU116 USB 3.1 xHCI (sem conector físico externo na Leadtek) |
| `H003@0,3` | `10DE:1AED` | `0C8000` | NVIDIA TU116 USB Type-C UCSI |
| `H000@0` | `1CC4:5201` | `010802` | SSD NVMe UMIS 128 GB (`disk0` — Windows 11 IoT Enterprise LTSC, `disk0s1` intacta) |
| `EHC2@1A` | `8086:3B3C` | `0C0320` | Intel H55 EHCI #2 (USB 2.0) → Hub RMH `8087:0020` |
| `EHC1@1D` | `8086:3B34` | `0C0320` | Intel H55 EHCI #1 (USB 2.0) → Hub RMH `8087:0020` |
| `pci8086,95a@0` | `8086:095A` | `028000` | Intel Wireless-AC 7265 (`en2` via `itlwm 2.3.0`) |
| `RTLG@0` | `10EC:8168` | `020000` | Realtek RTL8111H Gigabit Ethernet (`en0`, `IOBuiltin=Yes`) |
| `SAT1@1F,2` | `8086:3B22` | `010601` | Controlador SATA II (3 Gbps) → Kingston SA400 240 GB (`disk1`, `TRIM: Yes`) |

> **Nota de hardware:** Não existe dispositivo `HDEF` onboard nem controlador xHCI USB 3.0 na placa-mãe H55 reciclada.

---

## 3. Periféricos USB e Vídeo

- **Monitor:** VXpro VX-215X (`1920×1080 @ 60 Hz` via HDMI + EDID `6318-1901.bin`).
- **Teclado:** TGT Target Sherman Mini 60% ABNT2 (`0603:9800`, `EHC1` `@1d110000`).
- **Mouse:** YICHIP Wireless Mouse (`3151:3020`, `EHC1` `@1d160000`).
- **Bluetooth:** Intel Bluetooth USB (`8087:0a2a`, `EHC1` `@1d120000`, interno).
- **Áudio USB:** CSCTEK USB Audio and HID (`0573:1573`, `EHC2` `@1a140000`, 2ch Out + 1ch Mic).
