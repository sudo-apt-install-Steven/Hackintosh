# Recuperação Emergencial Offline (Guia de 60 Segundos)

**Data:** 2026-12-07

---

1. **Tela preta ou falha de vídeo NVIDIA no boot:**
   - Conecte o **pendrive `1401`**, pressione `F11` (Boot Menu AMI 5.11), escolha a `EFI` do pendrive `1401` e selecione **`NullMothSafe.efi`** no OpenCanopy.
   - Com o macOS em modo seguro sem aceleração, verifique o EDID (`/Library/NullMoth/edid-override/6318-1901.bin`, SHA-256 `c9b57752ac204631d86673dd8a0efcf2470fcf49a8270e653971db75055aee69`) ou restaure o backup `APEX-GOLDEN-PRE-OPTIMIZATION` / `GOLDEN-3.2` / `3.1`.
2. **Falha de boot na `EFI-MAC` interna (`disk1s3`):**
   - Dê boot pela `EFI-GOLDEN` intacta do pendrive `1401` e restaure `efi-mac-ssd-golden-3.2.tar.gz` na partição `EFI-MAC` (`disk1s3`, UUID `84568D8D-6A9A-3726-BC4D-EB0BAB06F39A`) — **nunca montar nem alterar `disk0s1` (Windows)**.
3. **Espelhar `GOLDEN-3.2` no pendrive `1401` (quando conectar):**
   ```bash
   bash ~/Hackintosh/Overdrive/Scripts/espelhar-golden-3.2-no-pendrive-1401.sh
   ```
4. **Entrar no Windows 11 diretamente:**
   - Selecionar Windows no OpenCanopy ou `F11` → `Windows Boot Manager` (NVMe UMIS `disk0s1`, 100% intocada).
