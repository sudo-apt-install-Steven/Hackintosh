# 13 — VideoToolbox, Aceleração de Vídeo e Streaming

**Data:** 2026-12-07 | **Evidência:** [videotoolbox-real-sessions.txt](file:///Users/steven/Hackintosh/Ascension/Diagnostics/videotoolbox-real-sessions.txt)

---

## 1. Sessões Reais 1080p Validadas (`VTCompressionSession` + `VTDecompressionSession`)

| Codec | Encode HW | Decode HW | 30 Frames 1080p | FPS Round-Trip |
|---|---|---|---|---|
| **HEVC (`hvc1`)** | **`YES` (NVENC)** | **`YES` (NVDEC)** | `0,220 s` | **`136,3 FPS`** |
| **H.264 (`avc1`)** | `NO` (SW) | **`YES` (NVDEC)** | `1,886 s` | `15,9 FPS` |
| **AV1** | `NO` (limite silício TU116) | `NO` (limite silício TU116) | CPU Xeon AVX2 | Decodificação SW com folga 1080p60 |

## 2. Recomendações de Streaming e Reprodução

- **Safari / WebKit:** Prioriza H.264/HEVC com NVDEC real e mantém reprodução 1080p60 fluida durante multitarefa sem saturar o Xeon nem o BAR1.
- **Gravação / Exportação:** Aplicativos nativos modernos (compilados contra o SDK Tahoe) abrem sessões VideoToolbox HEVC diretamente em HW (`136,3 FPS` validados em `test-videotoolbox-real.m`). Em builds estáticos antigos de `ffmpeg` (`6.1.1-tessus` instalado em `~/.local/bin/ffmpeg`), o `hevc_videotoolbox` sem `-allow_sw 1` retorna `-12908` e cai para software (`5,1 FPS` com `-allow_sw 1`), confirmando que a compatibilidade depende de usar o SDK macOS atual.
- Nenhuma extensão desconhecida ou contorno de DRM foi instalado.
