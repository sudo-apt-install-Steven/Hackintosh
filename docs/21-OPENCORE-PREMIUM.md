# 21 — OpenCore Premium, Dual-Boot e Fuso Horário

**Data:** 2026-12-07 | **Auditoria EFI:** `~/Hackintosh/APEX/EFI/audit-golden/EFI/OC/config.plist`

---

## 1. Estado Validado da `EFI-MAC` Interna (Boot Autônomo em SSD)

- **Boot independente:** SSD Kingston `disk1s3` (`EFI-MAC`, OpenCore `1.0.9`) inicializa o macOS sem o pendrive `1401`.
- **Interface OpenCanopy:** `PickerMode=External`, `PickerVariant=Auto`, `Timeout=5`, `ShowPicker=True`, `Resolution=Max`, com `OC/Resources/{Font,Image,Label}` completos.
- **Limpeza & Estabilidade:** `Debug → Target = 0` (zero gravação de logs lentos em disco no boot diário), `IntelBTPatcher.kext` desativado (`Enabled=False`), `SSDT-UNC.aml`, `SSDT-PLUG.aml`, `SSDT-EC.aml`, `SSDT-USBX.aml`, `npci=0x3000`, `nvfbhz=60`, `IONDRVSupport` bloqueado e `NullMothSafe.efi` preservado em `OC/Tools/`.
- **Validação oficial `ocvalidate` (Acidanthera OpenCorePkg):** `Completed validating config.plist in 2 ms. No issues found.` ([ocvalidate-golden-result.txt](file:///Users/steven/Hackintosh/APEX/EFI/ocvalidate-golden-result.txt)).
- **Dual-boot Windows 11:** `disk0s1` (EFI do Windows 11 no NVMe UMIS) permaneceu **100% intocada**.
- **Evolução opcional futura:** Troca para binários `OpenCore 1.0.9 RELEASE` na `EFI-MAC` interna (mantendo `DEBUG` no pendrive `1401`) fica preparada como opção controlada somente mediante autorização e com `1401` conectado.

## 2. Idioma, Região e Conflito de Relógio no Dual-Boot (macOS vs Windows)

- **macOS:** `AppleLocale = pt_BR`, `AppleLanguages = (pt-BR, en-US)`, fuso `America/Porto_Velho` (`-04:00`), NTP `time.apple.com` (`+0,285 s`).
- **Relógio Dual-Boot:** O macOS grava o RTC em **UTC**, enquanto o Windows por padrão usa **hora local** (causando diferença de 4h ao alternar). Como não alteramos o registro do Windows sem autorização, a solução limpa para o usuário rodar uma única vez no PowerShell Administrador do Windows 11 é:
  ```powershell
  reg add "HKEY_LOCAL_MACHINE\System\CurrentControlSet\Control\TimeZoneInformation" /v RealTimeIsUniversal /t REG_DWORD /d 1 /f
  ```
