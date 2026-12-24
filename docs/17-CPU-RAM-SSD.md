# 17 — CPU Xeon E5-2650 v4, RAM 16 GB e SSD Kingston SA400

**Data:** 2026-12-07 | **Evidência:** [xeon-scaling-native.txt](file:///Users/steven/Hackintosh/APEX/Benchmarks/xeon-scaling-native.txt)

---

## 1. Benchmark Nativo C++ (Scaling de Threads no Xeon 12c/24t)

| Threads | Tempo (`1,2 × 10⁹` ops) | Throughput | Speedup Real | Uso Recomendado |
|---|---|---|---|---|
| `1T` | `3619,77 ms` | `0,332 Gops/s` | `1,00×` | Baseline single-thread |
| `6T` | `676,32 ms` | `1,774 Gops/s` | `5,35×` | **Inferência Vulkan LLM (`-t 6`)** — baixa latência de interface |
| `12T` | `351,64 ms` | `3,413 Gops/s` | `10,30×` | **Compilação diária (`-j12`, `cargo build --release -j 12`)** — 100% núcleos físicos sem engasgar UI |
| `16T` | `269,43 ms` | `4,454 Gops/s` | `13,44×` | Builds pesados |
| `24T` | **`214,79 ms`** | **`5,587 Gops/s`** | **`16,85×`** | Máximo throughput sustentado (Hyper-Threading validado) |

- XCPM + `SSDT-PLUG.aml` + `CpuTscSync.kext` ativos; nenhum overclock/undervolt aplicado.

## 2. RAM 16 GB DDR4 REG ECC e Gestão de Memória

- Swap observado em toda a bateria APEX (incluindo compilação + OpenGL + Vulkan LLM simultâneos): **`0,00 MB`**.
- Limites configurados por workload via [apex-profile.sh](file:///Users/steven/Hackintosh/APEX/Scripts/apex-profile.sh): Node `--max-old-space-size=4096`, Minecraft `-Xmx4G` (Vanilla/Perf) ou `-Xmx6G` (Modpacks), `llama-server` parado fora do perfil `ai`.

## 3. SSD Kingston SA400 SATA (`disk1s4`)

- **Link negociado:** `3 Gigabit` (SATA II — limite físico do chipset H55 reciclado `8086:3B22`; link do SSD é 6 Gbps).
- **Escrita sequencial real (256 MB):** **`255,8 MB/s`** (próximo ao teto físico de SATA II).
- **TRIM:** `TRIM Support: Yes` (`ThirdPartyDrives=True`).
- **Espaço livre APFS (`/`):** **`54 GiB` livres** (mesmo após migrar todos os projetos Singular + 1,9 GB do Obsidian + OpenJDK 21 + Prism Launcher + Muse 15.1!).
- `disk0` (UMIS NVMe Windows 11): `disk0s1` intocada; `disk0s3`/`disk1s2` montadas apenas `read-only`.
