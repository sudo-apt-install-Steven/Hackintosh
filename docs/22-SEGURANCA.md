# 22 — Segurança, Credenciais, Persistência e Riscos Residuais

**Data:** 2026-12-07

---

## 1. Proteções Ativas Auditadas

| Controle | Estado Real Medido |
|---|---|
| **Firewall de Aplicativos** | **`Enabled (State = 1)`** |
| **Stealth Mode** | **`ON`** |
| **Gatekeeper (`spctl`)** | **`assessments enabled`** |
| **Login Automático** | **`DISABLED`** |
| **Serviços locais expostos** | **`0` portas externas** (`llama-server` restrito a `127.0.0.1:8080` e parado em repouso; Dashboard APEX é HTML estático) |
| **LaunchAgents do Usuário** | Apenas 2 auditados e legítimos: `com.hackintosh.healthmonitor` e `com.hackintosh.tgt-sherman-keyboard` |
| **LaunchDaemons do Sistema** | Apenas 5 oficiais do NullMoth (`backlight`, `bootguard`, `lastgood`, `nvmtl-boost`, `recover`) |

## 2. Riscos Residuais Documentados (Transparência Total)

Para suportar a GTX 1660 SUPER via **NullMoth `3.2`** no macOS Tahoe `26.7.3`, a configuração atual exige:
- **SIP customizado (`csr-active-config = 430a0000`):** `Kext Signing`, `Filesystem Protections` e `NVRAM Protections` desabilitados (Debugging/DTrace/BaseSystem Verification permanecem habilitados).
- **AMFI flexibilizado (`AMFIPass.kext` + `amfi_get_out_of_my_way=0x1 amfi=0x80`):** Necessário para carregamento de bundles/kexts do NullMoth.
- **Consequência honesta:** Embora protegido por Firewall + Stealth Mode + Gatekeeper + sem autologin, um Hackintosh com SIP/AMFI flexibilizados **não equivale em isolamento de kernel a um Mac original com SIP completo + Apple Silicon Secure Boot**.

## 3. Higiene de Credenciais

- **Zero segredos armazenados:** Nenhuma senha administrativa, token, chave privada, MAC, serial de SSD ou identificador SMBIOS foi gravado em scripts, variáveis de ambiente, logs ou relatórios da fase APEX (confirmado por auditoria automatizada `TOTAL_LEAKS=0`).
- **Ação final recomendada ao usuário:** Ao concluir os testes, realizar a troca da senha administrativa do macOS conforme planejado e manter FileVault desativado até validação explícita de compatibilidade com OpenCore/NullMoth.
