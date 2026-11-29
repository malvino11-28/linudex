# Solução de problemas — v0.8.0

[English](troubleshooting-v0.8.0.md)

Problemas observados no Galaxy S10+ com Android 12, DeX, Termux, Debian PRoot e XFCE.

## Índice de problemas

- [Termux Boot não inicia](#termux-boot-não-inicia)
- [PulseAudio falha no cold boot](#pulseaudio-falha-no-cold-boot)
- [Inicializações duplicadas e processos residuais](#inicializações-duplicadas-e-processos-residuais)
- [Esc interceptado pelo DeX](#esc-interceptado-pelo-dex)
- [Termux X11 perde maximização](#termux-x11-perde-maximização)
- [Atalhos personalizados no DeX](#atalhos-personalizados-no-dex)
- [Menu de energia físico no DeX](#menu-de-energia-físico-no-dex)
- [Bash interpreta Python](#bash-interpreta-python)
- [Erro cairo Context](#erro-cairo-context)
- [Splash desaparece cedo ou sem fade](#splash-desaparece-cedo-ou-sem-fade)
- [Autenticação PAM no bloqueio XFCE](#autenticação-pam-no-bloqueio-xfce)

---

## Termux Boot não inicia

**Observado:** O Termux:Boot estava com restrição de bateria e o log não recebia entradas recentes.

**Resolução:** Configure bateria irrestrita, abra o aplicativo e verifique a execução do script em ~/.termux/boot/. Uma espera de 5 segundos após sys.boot_completed foi aprovada; 3 segundos não foram suficientes.

---

## PulseAudio falha no cold boot

**Observado:** Houve uma falha intermitente nas três tentativas; inicialização manual e testes posteriores funcionaram.

**Resolução:** Preserve as tentativas do script, consulte o log e, se necessário, habilite temporariamente --log-level=debug e --log-target=file:CAMINHO. A causa exata não foi determinada.

---

## Inicializações duplicadas e processos residuais

**Observado:** O servidor VirGL e o socket X11 permaneciam após um encerramento anterior.

**Resolução:** Use o controlador flock, o cleanup centralizado e o PID gerenciado do VirGL. Verifique processos e sockets após parar; não remova sockets de servidores ativos. O encerramento externo por SIGTERM requer salvar trabalhos antes.

---

## Esc interceptado pelo DeX

**Observado:** Esc físico minimiza Termux:X11 e não chega ao xev; Alt+Tab funciona após habilitar Intercept system shortcuts.

**Resolução:** Preserve as preferências validadas. Alterar scancodes e backButtonAction não resolveu Esc. Não há solução validada sem root.

---

## Termux X11 perde maximização

**Observado:** O retorno antigo ao DeX enviava ACTION_STOP à atividade X11.

**Resolução:** Use linudex-go-dex com a intenção HOME da Samsung. Não confunda sair para o DeX com encerrar a sessão.

---

## Atalhos personalizados no DeX

**Observado:** Shortcut Maker não conseguiu adicionar o atalho à área de trabalho DeX; o Android convencional aceitou um atalho semelhante a widget.

**Resolução:** Use o atalho original do Termux:X11 se desejar. APK próprio adiado.

---

## Menu de energia físico no DeX

**Observado:** Menu assistente Samsung bloqueado; Shutdown (no Root) falhou; Power Menu Shortcut funcionou no telefone, mas não no monitor DeX.

**Resolução:** O menu LinuDex reinicia ou encerra apenas a sessão Linux. Não há desligamento físico integrado.

---

## Bash interpreta Python

**Observado:** O comando from não foi encontrado e gi.require_version gerou erro de sintaxe.

**Resolução:** Garanta #!/usr/bin/env python3 na primeira linha sem espaço ou linha anterior, chmod +x e teste com python3.

---

## Erro cairo Context

**Observado:** O GTK não encontrou conversor para cairo.Context.

**Resolução:** Instale python3-gi-cairo e use gi.require_foreign("cairo") antes de importar os módulos GTK. Mantenha compositor ativo para escurecimento e fade.

---

## Splash desaparece cedo ou sem fade

**Observado:** A janela POPUP desaparecia quando o XFWM carregava; set_opacity não produzia fade visível.

**Resolução:** Use a versão TOPLEVEL com keep_above e fundo RGBA desenhado via Cairo, opacidade do container e mínimo de 11 segundos. Consulte o log e teste --preview.

---

## Autenticação PAM no bloqueio XFCE

**Observado:** xfce4-screensaver bloqueou mas rejeitou senha correta; pamtester sem sudo retornou system error, com sudo autenticou.

**Resolução:** Não modifique PAM ou permissões de shadow. A tela de bloqueio foi adiada. Remova os pacotes de teste se não forem necessários; não habilite bloqueio automático não validado.
