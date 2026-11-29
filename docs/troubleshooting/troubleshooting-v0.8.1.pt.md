# LinuDex v0.8.1 — Problemas e soluções

[English](troubleshooting-v0.8.1.md)

## Índice de problemas

- [Autenticação PAM nativa](#autenticação-pam-nativa)
- [Esc interceptado pelo DeX](#esc-interceptado-pelo-dex)
- [Consumo elevado de RAM com wallpapers grandes](#consumo-elevado-de-ram-com-wallpapers-grandes)
- [Top não retornou amostras do processo](#top-não-retornou-amostras-do-processo)
- [Wallpaper padrão na seleção aleatória](#wallpaper-padrão-na-seleção-aleatória)
- [Recuperação do bloqueio inicial e limitações](#recuperação-do-bloqueio-inicial-e-limitações)

---

## Autenticação PAM nativa

O XFCE Screensaver não autenticou normalmente dentro do PRoot anteriormente. Use a credencial Scrypt independente; sem alterações no PAM ou sudoers.

---

## Esc interceptado pelo DeX

A tecla Esc física não retornou ao relógio. Tab substituiu Esc e foi validado.

---

## Consumo elevado de RAM com wallpapers grandes

Uma imagem JPEG 3840×2160 gerou RSS de ~379,15 MiB. Limitar o carregamento a 1920 reduziu o teste da mesma imagem a 83,49 MiB. Preserve os originais e MAX_WALLPAPER_DIMENSION=1920.

---

## Top não retornou amostras do processo

Ambas as execuções do top exibiram zero tarefas. A causa não foi estabelecida. Use /proc/PID/stat e /proc/PID/status; CPU final em repouso de 1,20% de um núcleo lógico.

---

## Wallpaper padrão na seleção aleatória

Mantenha lx-wpp.png fora de lockscreen; cópias com o mesmo nome e links simbólicos para ele são excluídos. Remova manualmente duplicatas renomeadas. Coleção vazia usa o padrão. Validado.

---

## Recuperação do bloqueio inicial e limitações

Se a inicialização falhar, encerre o LinuDex pelo Termux nativo, entre no Debian sem DISPLAY e crie ~/.config/linudex/disable-startup-lock. Redefina a credencial com lock_auth.py --reset se necessário; remova o marcador para reativar. Consulte Software para comandos completos. Falhas de captura retornam código não zero; duplicata retorna 75. Logout é tentativa de recuperação. O bloqueio não protege contra acesso pelo Termux nativo, atalhos Android ou encerramento de processos.

[Voltar ao índice de versões](README.pt.md)
