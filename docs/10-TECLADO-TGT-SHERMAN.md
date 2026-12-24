# 10 — Teclado TGT Target Sherman Mini 60% ABNT2 (Correção Real e Guia)

**Data:** 2026-12-07 | **USB ID:** `0603:9800` (`1539:38912`) | **Guia do Usuário:** [GUIA-TECLADO-TGT-SHERMAN-60.md](file:///Users/steven/Hackintosh/APEX/Keyboard/GUIA-TECLADO-TGT-SHERMAN-60.md)

---

## 1. Bug Encontrado e Corrigido ao Vivo na Fase APEX

- Durante a auditoria inicial, `hidutil property --matching '{"VendorID":1539,"ProductID":38912}' --get "UserKeyMapping"` retornou **`(null)`** — o script anterior falhou silenciosamente por usar literais hexadecimais dentro do JSON do `hidutil` / corrida de boot HID.
- **Correção aplicada e validada ao vivo (proteção dupla contra reconexão USB):**
  1. Preferência nativa do macOS (`defaults -currentHost write -g "com.apple.keyboard.modifiermapping.1539-38912-0"`) gravada e validada — sobrevive automaticamente a desconexão/reconexão USB, sleep/wake e reboots.
  2. Script idempotente [aplicar-teclado-tgt-sherman-apex.sh](file:///Users/steven/Hackintosh/APEX/Keyboard/aplicar-teclado-tgt-sherman-apex.sh) + LaunchAgent `com.hackintosh.tgt-sherman-keyboard.plist` com `StartInterval = 30`, auto-recuperando `hidutil` caso o teclado re-enumere no barramento USB.
- **Validação pós-correção:**
  - Ambas as interfaces HID do TGT Sherman (`RegistryID 100009fd5` e `100009fd1`) exibem `UserKeyMapping` **ativo**, e a preferência `ByHost` está gravada.
  - Mapeamento global (`hidutil property --get "UserKeyMapping"`) permanece **`(null)`**, garantindo perfil **exclusivo** para o TGT Sherman sem afetar outros teclados.

## 2. Experiência de Uso e Terminal

- `Ctrl+C`, `Ctrl+V`, `Ctrl+X`, `Ctrl+Z`, `Ctrl+A`, `Ctrl+S`, `Ctrl+F`, `Ctrl+T`, `Ctrl+W` funcionam no estilo Windows em todo o macOS, IDEs e navegadores.
- No Terminal, `SIGINT` (interromper comando) e atalhos shell (`Ctrl+A/E/R/D` originais) ficam acessíveis via **`Win+C`**, **`Win+A`**, **`Win+E`**, **`Win+R`**, **`Win+D`**.
- Layout **ABNT2 (`pt_BR`)** ativo; camada `Fn` (F1–F12, setas, iluminação) operada nativamente pelo firmware do teclado.
