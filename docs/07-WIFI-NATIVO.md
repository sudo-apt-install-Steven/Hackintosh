# 07 — Operação Wi-Fi Native e Eliminação da Duplicação de Ícones

**Data:** 2026-12-07 | **Hardware:** Intel Wireless-AC 7265 (`8086:095A`, `en2`) | **Ethernet Recuperação:** Realtek RTL8111H (`en0`, intacta)

---

## 1. Diagnóstico e Correção Aplicada dos Dois Ícones de Wi-Fi

- **Causa raiz identificada:** `HeliPort.app` (Login Item, PID `828`) gerenciava o ícone funcional do `itlwm 2.3.0`, enquanto o `ControlCenter` nativo do macOS mantinha `"NSStatusItem VisibleCC WiFi" = 1`, exibindo simultaneamente um segundo ícone nativo de Wi-Fi (desconectado/cinza) na barra de menus.
- **Correção executada ao vivo na fase APEX:**
  ```bash
  defaults -currentHost write com.apple.controlcenter WiFi -int 8
  defaults write com.apple.controlcenter "NSStatusItem Visible WiFi" -bool false
  defaults write com.apple.controlcenter "NSStatusItem VisibleCC WiFi" -bool false
  killall ControlCenter
  ```
- **Resultado validado:** Agora há **um único controle de Wi-Fi funcional (`HeliPort`)** na barra de menus, sem desativar `en0` (Ethernet) nem afetar a conexão `en2` (`192.168.100.22`, `0,0%` perda de pacotes em ping para `1.1.1.1`).

---

## 2. Avaliação Técnica do Candidato `ForbiddenItlwm` (`v0.7.0-beta.3`)

- Pesquisamos a release mais recente de `retropineaple/ForbiddenItlwm` (`v0.7.0-beta.3`, publicada em `2026-12-07`, com `ForbiddenItlwm-0.7.0-beta.3-Tahoe.zip`) e o candidato local `~/Hackintosh/Overdrive/EFI-Candidate-ForbiddenItlwm/EFI`.
- **Limitação física documentada pelo próprio projeto:** Placas Intel antigas das séries 7000/8000/9000 (**incluindo a Intel Wireless-AC 7265**) utilizam a ramificação legada do firmware e **não suportam AWDL / AirDrop / Continuidade** no `ForbiddenItlwm` (operam apenas em modo infraestrutura Wi-Fi, com risco maior de instabilidade beta no Tahoe `26.7.3`).
- **Decisão responsável:** Preservar `itlwm 2.3.0` + `HeliPort 1.5.0` na `EFI-MAC` GOLDEN (estabilidade comprovada + zero ícones duplicados) e manter o candidato `ForbiddenItlwm` isolado apenas para eventual teste futuro mediante autorização explícita com pendrive `1401` conectado.
