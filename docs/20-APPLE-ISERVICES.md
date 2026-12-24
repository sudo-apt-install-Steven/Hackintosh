# 20 — Apple Account (Criada pelo Usuário) e Matriz de iServices

**Data:** 2026-12-07 | **Preflight:** [apple-services-preflight.txt](file:///Users/steven/Hackintosh/APEX/AppleServices/apple-services-preflight.txt)

---

## 1. Auditoria dos Pré-Requisitos Locais (Pronto para Login do Usuário)

Como o usuário **já criou sua Conta Apple**, validamos todos os requisitos técnicos locais sem alterar SMBIOS (`MacPro7,1`):
- `en0_IOBuiltin = True` (Realtek RTL8111H Gigabit Ethernet em `en0`).
- NTP sincronizado com `time.apple.com` (`+0,285 s`).
- Conectividade TLS verificada:
  - `appleid.apple.com:443` → **`TLS_OK` (`TLSv1.2`)**
  - `setup.icloud.com:443` → **`TLS_OK` (`TLSv1.2`)**
  - `apps.apple.com:443` → **`TLS_OK` (`TLSv1.2`)**
- Identificadores SMBIOS (`SystemSerialNumber`, `MLB`, `ROM`, `SystemUUID`) preservados intactos e nunca expostos.

## 2. Matriz Honesta de Classificação de Serviços Apple

| Serviço | Classificação | Observação |
|---|---|---|
| **Apple Account / App Store / iCloud Drive / Apple Music / Apple TV** | `PENDENTE DE INTERAÇÃO FÍSICA` (login do usuário) | Pré-requisitos locais 100% validados; usuário faz login e 2FA pessoalmente |
| **iMessage / FaceTime** | `PENDENTE DE INTERAÇÃO FÍSICA` | Requer login + validação pós-autenticação com `en0` built-in |
| **AirDrop / Handoff / Universal Clipboard / Watch Unlock** | `INCOMPATIBILIDADE COMPROVADA` (hardware) | Intel Wireless-AC 7265 (`itlwm`) não suporta AWDL nativo (requer Broadcom nativo) |

> **Aviso de segurança:** Antes de sincronizar senhas críticas ou documentos sensíveis no iCloud, revisar o relatório `22-SEGURANCA.md` (SIP customizado `430a0000` e AMFI flexibilizado exigidos pelo NullMoth).
