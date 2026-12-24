# Rollback — Reversão Segura e Modular (APEX)

**Data:** 2026-12-07

Todas as ações da fase **APEX** são 100% reversíveis e modulares, sem alteração na `EFI-MAC`, no EDID GOLDEN (`6318-1901.bin`), no Windows (`disk0s1`) ou em arquivos originais NTFS:

1. **Restaurar ícone nativo de Wi-Fi no ControlCenter:**
   ```bash
   defaults -currentHost delete com.apple.controlcenter WiFi
   defaults delete com.apple.controlcenter "NSStatusItem Visible WiFi"
   killall ControlCenter
   ```
2. **Reverter remapeamento do teclado TGT Sherman (`0603:9800`):**
   ```bash
   launchctl unload ~/Library/LaunchAgents/com.hackintosh.tgt-sherman-keyboard.plist
   hidutil property --matching '{"VendorID":1539,"ProductID":38912}' --set '{"UserKeyMapping":[]}'
   ```
3. **Reverter Mouse para padrão macOS:**
   ```bash
   bash ~/Hackintosh/APEX/Scripts/ajustar-mouse-estilo-windows.sh macos
   ```
4. **Remover aplicativos instalados em `~/Applications/` (Prism Launcher / Muse):**
   ```bash
   rm -rf "$HOME/Applications/Prism Launcher.app" "$HOME/Applications/Muse.app"
   ```
5. **Reverter NullMoth `3.2` → `3.1` ou `EFI-MAC` → `EFI-GOLDEN`:**
   - Usar checkpoint verificado em `~/Hackintosh/APEX/Backups/APEX-GOLDEN-PRE-OPTIMIZATION` (ou `~/Hackintosh/Overdrive/Backups/GOLDEN-3.2-2026-12-07`) + procedimentos offline em [RECUPERACAO-EMERGENCIAL.md](./RECUPERACAO-EMERGENCIAL.md).
