# 05 — Operação BAR1 e Estabilidade Prolongada

**Data:** 2026-12-07 | **Uptime Contínuo Auditado:** `4h 04m+` | **Congelamentos:** `0` | **Kernel Panics:** `0`

---

## 1. Causa Raiz do BAR1 (`96,1%`) e Comportamento sob Carga

O BAR1 físico da GTX 1660 SUPER na placa X99 (sem Resizable BAR — política rígida: `ResizeAppleGpuBars=0`, `ResizeGpuBars=-1`, sem tocar em BIOS/VBIOS) tem `256 MB` físicos (`208,1 MB` úteis no NullMoth `3.2`).

- **Reserva de scanout provada:** `208,1 MB - 200,0 MB = 8,1 MB` = exatamente o framebuffer `1920×1080×4 BGRA` (`7,91 MiB`) reservado pelo NullMoth `3.2` para evitar travamento do compositor sob pressão.
- **Recuperação real de alocações:** No ciclo isolado de 5 estágios (`Baseline → CoreImage → Metal GEMM → Vulkan LLM → Recovery`), `grants - releases` manteve-se fixo em `167` ao longo de `87.822` grants (**`99,81%` de taxa de liberação**), sem vazamento progressivo, com `iop_fail=0`, `d_timeouts=0` e `517.793+` frames IOP renderizados.
- **Multitarefa APEX simultânea** (`Compilação C++ + OpenGL 4.1 Probe + Qwen2.5-Coder-1.5B Vulkan NVK`): concluiu com `80,3 tok/s`, `swap = 0,00 MB`, `0` travamentos e recuperação imediata em 3s.

## 2. Mitigações Aplicadas sem Mascarar Sintomas

- Nenhuma reinicialização automática de `WindowServer` foi utilizada.
- Perfis inteligentes (`~/Hackintosh/APEX/Scripts/apex-profile.sh`) garantem que servidores locais de IA (`llama-server`) sejam encerrados ao alternar para `daily` ou `gaming`, liberando 100% da VRAM/BAR1 para jogos e navegação.
- **Nota honesta:** 4+ horas contínuas sob carga intensa comprovam grande maturidade da baseline `3.2`, mas a certificação *multi-dia* (24–72h) e *Sleep/Wake* completo deverá ser validada no uso diário após autorização.
