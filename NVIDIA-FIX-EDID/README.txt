========================================================================
 NVIDIA-FIX-EDID — Correcao de Perda de Sinal HDMI (NullMoth v3.1)
 GPU: GTX 1660 SUPER (10DE:21C4) | Monitor: VXpro VX-215X (6318-1901)
========================================================================

CONTEUDO DESTA PASTA:
  - 6318-1901.bin               : EDID corrigido (256 B, 1920x1080@60Hz,
                                  sem 1920x1440@75Hz / 1920x1080@75Hz,
                                  Range Limits 48-60Hz, MaxPclk 150 MHz)
  - VX-215X-EDID-original.bin   : Backup do EDID original do Windows (256 B)
  - install-edid.sh             : Instala e valida /Library/NullMoth/edid-override/6318-1901.bin
  - rollback-edid.sh            : Remove/restaura o EDID override com seguranca
  - collect-diagnostics.sh      : Coleta logs NVRMFB/NVKMS/WindowServer/IOReg/GPU no pendrive

CHECKLIST DE EXECUCAO NO MACOS:

1. Inicie o macOS sem aceleracao pelo OpenCore:
   No menu do pendrive 1401, selecione:
     "1401: Start once without NVIDIA driver"

2. No desktop do macOS, abra o Terminal e instale o EDID:
     sudo bash /Volumes/1401/NVIDIA-FIX-EDID/install-edid.sh

   Verifique que a saida mostra:
     [OK] Origem validada ... SHA-256: c9b57752...
     INSTALACAO CONCLUIDA E VALIDADA COM SUCESSO!
     Dono/Modo: root:wheel (uid=0, gid=0) / 0644

3. Reinicie manualmente o macOS (o script NAO reinicia sozinho) e escolha
   a entrada NORMAL do macOS no OpenCore (com o NullMoth v3.1 ativo).

4. Se o video subir normalmente em 1920x1080 @ 60Hz:
   Abra o Terminal e rode:
     sudo bash /Volumes/1401/NVIDIA-FIX-EDID/collect-diagnostics.sh
   Confirme no SUMMARY.txt:
     - "NVRM-fb: edid override /Library/NullMoth/edid-override/6318-1901.bin: 256 bytes in use"
     - VRAM 6144 MB e suporte Metal ativo em SPDisplaysDataType.

5. RECUPERACAO SE O MONITOR PERDER O SINAL:
   a) Reinicie pelo pendrive OpenCore 1401.
   b) Escolha "1401: Start once without NVIDIA driver".
   c) No macOS, abra o Terminal e colete os logs do boot que falhou ANTES de reverter:
        sudo bash /Volumes/1401/NVIDIA-FIX-EDID/collect-diagnostics.sh
   d) Para reverter o EDID override:
        sudo bash /Volumes/1401/NVIDIA-FIX-EDID/rollback-edid.sh
   e) Alternativa via macOS Recovery (Utilitarios -> Terminal):
        bash /Volumes/1401/NVIDIA-FIX-EDID/rollback-edid.sh --target-root "/Volumes/Macintosh HD - Data"
========================================================================