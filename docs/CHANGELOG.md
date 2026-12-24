# Changelog — HACKINTOSH APEX

**Data:** 2026-12-07

---

## Fase A — Hackintosh APEX
- **Checkpoint de Segurança:** Criado `~/Hackintosh/APEX/Backups/APEX-GOLDEN-PRE-OPTIMIZATION` (`22` arquivos, `319 MB`, `SHA256SUMS.txt = ALL_OK`), preservando `GOLDEN-3.2` e `3.1`.
- **Wi-Fi Duplicado Eliminado:** Removido ícone redundante de Wi-Fi do `ControlCenter` (`WiFi -int 8`, `NSStatusItem Visible WiFi = false`), mantendo apenas o ícone funcional do `HeliPort` na barra de menus.
- **Teclado TGT Target Sherman Mini 60% Corrigido:** Corrigido bug de JSON hex que deixava `UserKeyMapping=(null)`; aplicado mapeamento exclusivo `0603:9800` (`1539:38912`) validado ao vivo em ambas as interfaces HID + script persistente com retry pós-boot + [GUIA-TECLADO-TGT-SHERMAN-60.md](file:///Users/steven/Hackintosh/APEX/Keyboard/GUIA-TECLADO-TGT-SHERMAN-60.md).
- **Mouse:** Criado script reversível [ajustar-mouse-estilo-windows.sh](file:///Users/steven/Hackintosh/APEX/Scripts/ajustar-mouse-estilo-windows.sh).
- **USB & PCI:** Auditados todos os controladores PCI/USB (`EHC1@1D`, `EHC2@1A`, `H002@0,2` TU116), comprovada ausência física de USB 3.0 no H55 e ausência de `HDEF` onboard; criado [PROCEDIMENTO-TESTE-PORTAS-USB.md](file:///Users/steven/Hackintosh/APEX/USB/PROCEDIMENTO-TESTE-PORTAS-USB.md).
- **OpenGL 4.1 Core Validado em GPU:** Compilado e executado `probe-opengl`, comprovando aceleração em hardware (`NVMTL over NVK TU116-B`, `4.1 Metal - 90.5`).
- **Gaming:** Instalados **Prism Launcher `12.0.0`** (Universal, notarizado Apple) em `~/Applications/Prism Launcher.app` e **Eclipse Temurin OpenJDK 21 LTS x86_64** em `~/Hackintosh/APEX/Gaming/jdk-21/`; verificado **Roblox oficial Universal `x86_64 + arm64`** (`Roblox-macOS.dmg`); criados os 4 perfis Minecraft + configuração `VulkanMod` NVK em [PERFIS-MINECRAFT-APEX.md](file:///Users/steven/Hackintosh/APEX/Gaming/PERFIS-MINECRAFT-APEX.md).
- **Perfis, Multitarefa & Monitoramento:** Criado [apex-profile.sh](file:///Users/steven/Hackintosh/APEX/Scripts/apex-profile.sh), executado teste simultâneo (C++ + OpenGL + Qwen2.5-Coder-1.5B Vulkan a `80,3 tok/s`, `0,00 MB` swap), reativado LaunchAgent `com.hackintosh.healthmonitor` e gerado [apex-dashboard.html](file:///Users/steven/Hackintosh/APEX/Monitoring/apex-dashboard.html).

## Fase B — Silicon Bridge & Muse AI
- **Meta Muse `15.1` Oficial:** Baixado do feed oficial Sparkle da Meta, validado como **Universal `x86_64 + arm64` Notarized Developer ID** e instalado em `~/Applications/Muse.app`.
- **`Maclator` (`linuxkid473/maclator`):** Clonado e compilado em `--release` (`2,0 MB`, `58,47 s`) em ambiente isolado `~/Hackintosh/APEX/SiliconBridge/maclator`.

## Fase C — Continuum (Migração Windows → macOS)
- Migrados em modo somente-leitura de `/Volumes/SSD` (`D:\`) para `~/Projetos/` (sem `node_modules`/`.venv`/`.env`/chaves): `neural-assistant-os` (`149 MB`), `singular-swarm-worktree` (`88 MB`), `singular-codex-worktree` (`21 MB`), `singular-home-os` (`6,8 MB`) e **Obsidian `Memorias` (`1,9 GB`, `1.979` notas `.md`)**.

## Adendo Autônomo Pós-Pendrive `1401`
- **Pendrive `1401` Espelhado & Verificado por SHA-256:** `GOLDEN-3.2-2026-12-07` (`/Volumes/1401/Backups/GOLDEN-3.2-2026-12-07`) e `APEX-GOLDEN-PRE-OPTIMIZATION` + relatórios APEX (`/Volumes/1401/Hackintosh-Backups/`) copiados e verificados por SHA-256, mantendo `/Volumes/1401/EFI` 100% intacta.
- **Nova Porta USB Mapeada:** `EHC1` Porta 5 (`0x1d150000`, `13FE:4300`, High-Speed 480 Mbps — Pendrive `1401`).
- **Teclado TGT Sherman Proteção Dupla contra Reconexão USB:** Gravada preferência nativa `ByHost` (`com.apple.keyboard.modifiermapping.1539-38912-0`) + LaunchAgent idempotente com `StartInterval=30` (auto-recupera se o teclado re-enumerar no hub USB).
- **Apps & Configs Prontos:** **Obsidian Desktop `1.15.1`** (Universal) instalado em `~/Applications/Obsidian.app` e pré-configurado para abrir `~/Projetos/Obsidian/Memorias`; **Prism Launcher** pré-configurado (`prismlauncher.cfg` com Java 21 x86_64, `4096 MB`, G1GC, `pt_BR`); `RobloxPlayerInstaller.app` copiado para `~/Applications/`; `ffmpeg 6.1.1` instalado em `~/.local/bin/ffmpeg`.
- **OpenCore Validado:** `ocvalidate` oficial Acidanthera confirmou `No issues found` em 2 ms no `config.plist` GOLDEN.
