# 08 — Bluetooth Completo (Intel `8087:0a2a`)

**Data:** 2026-12-07 | **Hardware:** Intel Bluetooth USB (`8087:0a2a`, `EHC1` `@1d120000`, interno)

---

## 1. Estado Atual Validado

- **Kexts ativos:** `IntelBluetoothFirmware.kext 2.5.0` + `BlueToolFixup.kext 2.7.3` (`IntelBTPatcher.kext` mantido `Enabled=False` na `config.plist` devido ao histórico de kernel panics).
- **Controlador:** `State: On`, firmware carregado (`v4352 c4352`), `0` crashes em `BlueTool`/`bluetoothd` ao longo de 4+ horas contínuas.
- **Candidato auditado:** `lshbluesky/IntelBluetoothFirmware v2.5.4` (`2026-12-05`) confirmado no GitHub; mantido apenas como opção controlada caso o pareamento físico BLE apresente falha na `2.5.0`.

## 2. Status de Validação Física

- **Software/Kernel:** `FUNCIONAL E VALIDADO`.
- **Pareamento físico (fone A2DP / controle / mouse BLE):** `PENDENTE DE INTERAÇÃO FÍSICA` — requer que o usuário aproxime um periférico real em **Ajustes do Sistema → Bluetooth** para validar áudio estéreo, microfone, alcance e reconexão após reboot.
