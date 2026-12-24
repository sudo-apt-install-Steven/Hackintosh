# 06 — Validação Separada: Metal, Vulkan 1.4 e OpenGL 4.1

**Data:** 2026-12-07 | **Evidências:** [opengl-probe-result.txt](file:///Users/steven/Hackintosh/APEX/Diagnostics/opengl-probe-result.txt) | [vulkan-nvk-standalone-validate.txt](file:///Users/steven/Hackintosh/Ascension/Diagnostics/vulkan-nvk-standalone-validate.txt)

---

## 1. OpenGL (Validado ao Vivo na Fase APEX)

Compilamos e executamos [probe-opengl.m](file:///Users/steven/Hackintosh/APEX/Diagnostics/probe-opengl.m) testando separadamente os 3 perfis OpenGL do macOS:

```text
[OpenGL 4.1 Core]
  GL_VENDOR   = NVIDIA
  GL_RENDERER = NVIDIA GeForce GTX 1660 SUPER (NVMTL over NVIDIA GeForce GTX 1660 SUPER (NVK TU116-B))
  GL_VERSION  = 4.1 Metal - 90.5
  GL_MAX_TEXTURE_SIZE = 16384
[OpenGL 3.2 Core] -> 4.1 Metal - 90.5 (HW acelerado)
[OpenGL Legacy]   -> 2.1 Metal - 90.5 (HW acelerado)
```
**Impacto:** Minecraft Java (Vanilla, Fabric/Sodium, Forge/NeoForge) e aplicativos OpenGL legados rodam **acelerados em hardware** na GTX 1660 SUPER sem cair para Apple Software Renderer.

## 2. Vulkan 1.4 Direto (Mesa NVK — Sem MoltenVK)

- Bibliotecas nativas em `/Library/GPUBundles/nvmtl/libvulkan.1.4.362.dylib` + `libvulkan_nouveau.dylib` + `/usr/local/share/vulkan/icd.d/nullmoth_nvk_icd.json`.
- Validador standalone (`1M floats FMA`): **`0,339 ms` (`34,60 GB/s`), erro máximo `0.00e+00 (EXACT_PASS)`**.
- `llama.cpp` Vulkan NVK (`Qwen2.5-Coder-1.5B`): **`818,42 tok/s` prompt / `102,15 tok/s` geração**.
- Suporte por aplicativo para **Minecraft `VulkanMod`** via `-Dorg.lwjgl.vulkan.libname=/Library/GPUBundles/nvmtl/libvulkan.dylib` (isolado por perfil, sem substituir bibliotecas globais do macOS).

## 3. Metal (NVMTL)

- Aceleração ativa para `WindowServer`, Liquid Glass, CoreImage, ANGLE (`NVMTL_ANGLE_METAL=1`), Roblox e GEMM (`30,0 GFLOP/s` com `gpuboost=1`).
- Limitação conhecida: bug `PtrAccessChain TypeInt 8` em `mul_mv.metal:544-549` do `llama.cpp` Metal — totalmente contornado pelo Vulkan NVK direto.
