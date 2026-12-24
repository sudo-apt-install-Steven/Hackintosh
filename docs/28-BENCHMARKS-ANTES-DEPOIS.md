# 28 — Benchmarks Consolidados (Antes vs. Depois / Comparativos Reais)

**Data:** 2026-12-07

---

| Subsistema / Teste | Baseline / Referência | Resultado APEX Validado | Ganho / Conclusão |
|---|---|---|---|
| **GPU Metal GEMM (`gpuboost=0` vs `1`)** | `27,5 GFLOP/s` | **`30,0 GFLOP/s`** (jitter `0,002 ms`) | **`+9,1%`** com mesma `CPUFAN ~1890 RPM` |
| **IA Local `Qwen2.5-Coder-1.5B` (CPU 12c vs Vulkan NVK)** | `164,94` pp / `12,88` tg tok/s | **`818,42` pp / `102,15` tg tok/s** | **`4,96×` prompt / `7,93×` geração** na GTX 1660S |
| **Vulkan 1.4 Standalone FMA (1M floats)** | — | **`0,339 ms` (`34,60 GB/s`)**, erro `0.00` | `EXACT_PASS` direto em Mesa NVK |
| **OpenGL 4.1 Core (probe real)** | Não validado anteriormente | **`4.1 Metal - 90.5` em GPU TU116-B** | Acelerado em HW (`16384` max tex, Async Copy `0xb`) |
| **VideoToolbox 1080p (H.264 vs HEVC)** | API reportava H.264 SW | **HEVC `136,3 FPS` (Enc+Dec HW)**; **H.264 `DecHW=YES`** | NVENC+NVDEC reais validados |
| **CPU Xeon Scaling (1T vs 12T vs 24T C++)** | `3619,77 ms` (`1T`) | `351,64 ms` (`12T`) / **`214,79 ms` (`24T`)** | **`16,85×`** scaling real com HT |
| **SSD Kingston SA400 APFS (256 MB)** | SATA II 3 Gbps físico (H55) | **`255,8 MB/s`** escrita + `TRIM: Yes` | ~95% do teto físico SATA II |
| **Multitarefa Simultânea (C++ + OpenGL + LLM)** | — | **`80,3 tok/s`** LLM, **`0,00 MB` swap**, `0` freezes | Estável sob concorrência total |
| **Ícones Wi-Fi na Barra de Menus** | 2 ícones (ControlCenter + HeliPort) | **1 ícone funcional (`HeliPort`)** | Duplicação eliminada ao vivo |
| **Teclado TGT Sherman (`0603:9800`)** | `UserKeyMapping = (null)` (falha JSON hex) | **Ativo exclusivo `0603:9800`**, global `(null)` | Corrigido e persistido com retry |
