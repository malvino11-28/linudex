# LinuDex v0.8.1 — Problemas e soluções

[English](troubleshooting-v0.8.1.md)

## Índice de problemas

- [Autenticação PAM nativa](#issue-1)
- [Esc interceptado pelo DeX](#issue-2)
- [Indentação Python e callback indefinido](#issue-3)
- [Mensagens incorretas de inicialização](#issue-4)
- [Consumo elevado de RAM com wallpapers grandes](#issue-5)
- [Top não retornou amostras do processo](#issue-6)
- [Wallpaper padrão na seleção aleatória](#issue-7)
- [Recuperação do bloqueio inicial e limitações](#issue-8)

<a id="issue-1"></a>

## 1. Autenticação PAM nativa

O XFCE Screensaver não autenticou normalmente dentro do PRoot anteriormente. Use a credencial Scrypt independente; sem alterações no PAM ou sudoers.

<a id="issue-2"></a>

## 2. Esc interceptado pelo DeX

A tecla Esc física não retornou ao relógio. Tab substituiu Esc e foi validado.

<a id="issue-3"></a>

## 3. Indentação Python e callback indefinido

Indentação incorreta em start_transition causou erro de sintaxe; submit_password foi referenciado antes da declaração. Restaure a função completa com GLib.timeout_add e declare callbacks antes da inicialização GTK. Valide com python3 -m py_compile ~/.local/bin/linudex-lockscreen. Ambas as correções foram testadas.

<a id="issue-4"></a>

## 4. Mensagens incorretas de inicialização

O modo definitivo inicialmente exibia instruções antigas de prévia. Remova mensagens incondicionais antigas e mantenha logs específicos do modo. Corrigido e validado.

<a id="issue-5"></a>

## 5. Consumo elevado de RAM com wallpapers grandes

Uma imagem JPEG 3840×2160 gerou RSS de ~379,15 MiB. Limitar o carregamento a 1920 reduziu o teste da mesma imagem a 83,49 MiB. Preserve os originais e MAX_WALLPAPER_DIMENSION=1920.

<a id="issue-6"></a>

## 6. Top não retornou amostras do processo

Ambas as execuções do top exibiram zero tarefas. A causa não foi estabelecida. Use /proc/PID/stat e /proc/PID/status; CPU final em repouso de 1,20% de um núcleo lógico.

<a id="issue-7"></a>

## 7. Wallpaper padrão na seleção aleatória

Mantenha lx-wpp.png fora de lockscreen; cópias com o mesmo nome e links simbólicos para ele são excluídos. Remova manualmente duplicatas renomeadas. Coleção vazia usa o padrão. Validado.

<a id="issue-8"></a>

## 8. Recuperação do bloqueio inicial e limitações

Se a inicialização falhar, encerre o LinuDex pelo Termux nativo, entre no Debian sem DISPLAY e crie ~/.config/linudex/disable-startup-lock. Redefina a credencial com lock_auth.py --reset se necessário; remova o marcador para reativar. Consulte Software para comandos completos. Falhas de captura retornam código não zero; duplicata retorna 75. Logout é tentativa de recuperação. O bloqueio não protege contra acesso pelo Termux nativo, atalhos Android ou encerramento de processos.


[Voltar ao índice de versões](README.pt.md)
