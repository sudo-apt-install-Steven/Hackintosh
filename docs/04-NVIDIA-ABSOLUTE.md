# 04 — Operação GPU Absolute: NVIDIA GeForce GTX 1660 SUPER (TU116)

**Data:** 2026-12-07 | **GPU:** Leadtek GTX 1660 SUPER (`10DE:21C4`, 6 GB GDDR6, `336 GB/s`, PCIe 3.0 x16)

---

## 1. Pilha Gráfica Completa Validada

- **Driver Kernel & Userland:** NullMoth **`v3.2`** (`2026-12-04`, última release oficial confirmada no GitHub `nullmoth/nvidia-macos-driver`), firmware NVIDIA `620.70.06`.
- **Kexts carregadas:** `NVRM 3.2`, `NVRMFB 3.2`, `NVAccel 3.2`, `NVRMAGDC 3.2`, `NMXAudio 1.0.0`.
- **GPU Boost (`nvmtl-boost`):** Ativo (`gpuboost=1`), comprovando **+9,1% em Metal GEMM** (`30,0` vs `27,5 GFLOP/s`) com jitter próximo de zero (`[8,960; 8,962; 8,964] ms`).
- **EDID HDMI Preservado:** `/Library/NullMoth/edid-override/6318-1901.bin` (`256 B`, `root:wheel 0644`, SHA-256 `c9b57752ac204631d86673dd8a0efcf2470fcf49a8270e653971db75055aee69`) + `boot-arg nvfbhz=60` mantendo `1920×1080 @ 60 Hz` livre de tela preta.

## 2. Capacidades Reais Comprovadas na Fase APEX

| API / Pipeline | Estado Real | Evidência Medida |
|---|---|---|
| **Metal (NVMTL)** | Funcional (`NVMTL_ANGLE_METAL=1`) | Liquid Glass, CoreImage, GEMM `30,0 GFLOP/s`; bug `PtrAccessChain TypeInt 8` isolado em `mul_mv.metal:544-549` |
| **Vulkan 1.4 Direto (Mesa NVK)** | **Excepcional** (`/Library/GPUBundles/nvmtl/libvulkan.dylib`, `libvulkan_nouveau.dylib`) | 1M FMA `0,339 ms` (`34,60 GB/s`, erro `0.00`); `Qwen2.5-Coder-1.5B` **`818,42 tok/s` prompt / `102,15 tok/s` geração** (`7,93×` sobre Xeon 12c!) |
| **OpenGL 4.1 Core / 3.2 / 2.1** | **Acelerado em GPU** (validado via `probe-opengl`) | `GL_RENDERER = NVIDIA GeForce GTX 1660 SUPER (NVMTL over NVK TU116-B)`, `GL_VERSION = 4.1 Metal - 90.5`, `GL_MAX_TEXTURE_SIZE = 16384`, Async Copy Engine `0xb` |
| **VideoToolbox (NVENC/NVDEC)** | **HEVC Full HW + H.264 NVDEC** | HEVC 1080p `EncHW=YES` + `DecHW=YES` (`136,3 FPS`); H.264 1080p `DecHW=YES` |

> **Transparência sobre telemetria GPU:** NullMoth `3.2` não expõe sensor de temperatura da GPU ao IOKit/SMC (`Temp GPU: Indisponível`). A rotação `CPUFAN ~1890 RPM` (`Nuvoton NCT6779D`) corresponde exclusivamente à ventoinha da CPU.
