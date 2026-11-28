# Solução de problemas — v0.6.0

[English](troubleshooting-v0.6.0.md)

Este documento registra falhas e limitações encontradas durante a otimização do LinuDex v0.6.0 no Galaxy S10+ (Exynos 9820/Mali-G76), com Android 12, Termux, Termux:X11, PRoot-Distro, Debian 13 ARM64 e XFCE. Os estados descrevem a instalação testada, não garantem funcionamento idêntico em outros aparelhos. Medições gerais de desempenho estão em [Benchmarks](../benchmarks.pt.md).

## Índice de problemas

- [Tentativas de abertura do Termux:X11 eram interrompidas indevidamente](#tentativas-de-abertura-do-termuxx11-eram-interrompidas-indevidamente)
- [Inicialização dependia de esperas fixas para o X11](#inicialização-dependia-de-esperas-fixas-para-o-x11)
- [glxinfo apresentava BadMatch com VirGL ativo](#glxinfo-apresentava-badmatch-com-virgl-ativo)
- [Operações com arquivos pareciam mais lentas dentro do PRoot](#operações-com-arquivos-pareciam-mais-lentas-dentro-do-proot)

---

## Tentativas de abertura do Termux:X11 eram interrompidas indevidamente

### Sintomas

O script de inicialização podia encerrar a sequência de tentativas de abertura da Activity Android do Termux:X11 mesmo após uma falha de `am start`. A existência de três tentativas no código, isoladamente, não garantia que todas fossem utilizadas.

### Diagnóstico

O tratamento anterior combinava `am start` e uma função de aviso com `||` dentro da condição do `if`. Quando a abertura falhava, o comando de log podia retornar sucesso, fazendo o bloco executar `break` e interromper o loop indevidamente.

### Solução validada

A condição passou a testar **diretamente o retorno de `am start`**, marcando sucesso e interrompendo o loop apenas quando a Activity realmente fosse aberta. As tentativas continuam limitadas a três, com aviso caso todas falhem. O comando preserva o usuário Android principal:

```bash
am start --user 0 -W -n com.termux.x11/com.termux.x11.MainActivity
```

### Validação

O script corrigido foi verificado sintaticamente com `bash -n` e a sessão Termux:X11/Debian/XFCE iniciou normalmente na instalação de desenvolvimento. Não foi registrada uma simulação controlada de três falhas sucessivas de `am start`.

### Estado

**Corrigido e validado na inicialização normal.** O comportamento de esgotamento das três tentativas não foi testado isoladamente.

---

## Inicialização dependia de esperas fixas para o X11

### Sintomas

O início do Termux:X11 utilizava uma espera fixa de dois segundos antes de abrir a Activity Android, além de outra espera de três segundos antes do monitor de estado. O tempo de inicialização do servidor podia variar, tornando essas esperas desnecessárias ou insuficientes.

### Diagnóstico

A passagem de tempo não comprova que o socket X11 já foi criado. A sessão usa `DISPLAY=:1`, com socket no host `$TMPDIR/.X11-unix/X1`.

### Solução validada

O `scripts/termux/start-linudex.sh` passou a aguardar o socket de `DISPLAY` usando `-S`, com até **40 verificações a cada 0,25 s** (limite aproximado de 10 segundos). O loop também verifica se o processo do servidor ainda existe e encerra com erro caso o socket não apareça. A espera redundante de três segundos antes do monitor Android foi removida. O gerenciamento do PulseAudio e o restante da sessão foram preservados.

### Validação

O socket foi detectado e a sessão gráfica iniciou normalmente. A alteração evita depender exclusivamente do tempo fixo; não representa prova de que todo erro de Activity ou de renderização X11 foi eliminado.

### Estado

**Corrigido na instalação testada**, com inicialização normal confirmada.

---

## glxinfo apresentava BadMatch com VirGL ativo

### Sintomas

Com o servidor `virgl_test_server_android --angle-gl` ativo no Termux e `GALLIUM_DRIVER=virpipe` no Debian, o comando de diagnóstico `glxinfo` apresentou erro X11 `BadMatch (X_GetImage)`. Isso ocorreu mesmo quando as engrenagens do `glxgears` renderizavam normalmente.

### Diagnóstico

O teste `glxgears -info` identificou o renderizador `virgl (ANGLE (ARM, Mali-G76, ...))` e houve execução estável das engrenagens. Assim, o erro do `glxinfo` **não foi suficiente para concluir que a aceleração VirGL inteira falhou**. A causa exata da incompatibilidade da consulta não foi isolada.

### Abordagem adotada

Manter a ativação **manual** do VirGL/ANGLE e usar `glxgears -info` como verificação prática do caminho gráfico no ambiente testado. Não aplicar overrides globais de Mesa/EGL nem modificar o renderizador padrão do XFCE para contornar um erro de um utilitário.

### Validação

A renderização VirGL funcionou em testes com `glxgears`, sem artefatos ou travamentos observados durante a sessão. O problema específico do `glxinfo` não foi demonstrado como resolvido.

### Estado

**Aceleração funcional no teste; erro específico do `glxinfo` não resolvido.** Compatibilidade geral de aplicações não comprovada.

---

## Operações com arquivos pareciam mais lentas dentro do PRoot

### Sintomas

Microbenchmarks mostraram diferença significativa no tempo para criar e consultar muitos arquivos pequenos: aproximadamente **54,7 ms no Termux** contra **340,3 ms no Debian/PRoot**, em médias de três rodadas. Em contraste, iniciar 100 processos `true` levou aproximadamente 1.337 ms no Termux e 614 ms no Debian.

### Diagnóstico

Os ambientes utilizam executáveis, bibliotecas e camadas de execução diferentes; esses números não isolam o custo do PRoot. Uma comparação adicional **dentro do Debian** encontrou aproximadamente **378,3 ms** para operações combinadas em `/tmp` e **380,3 ms** em `$HOME`. Não houve evidência consistente de que o bind de `/tmp` fosse o gargalo adicional.

### Abordagem adotada

Preservar `--shared-tmp`, necessário à integração X11/VirGL, e manter os parâmetros e bindings já funcionais do PRoot. Não alterar `--sysvipc`, `--link2symlink` ou `PROOT_NO_SECCOMP` apenas com base nesses microbenchmarks.

### Validação

Cinco inicializações curtas do PRoot concluíram sem erro em **382, 362, 367, 359 e 372 ms** (média de **368,4 ms**). Os testes não reproduziram instabilidade ou falha de acesso ao armazenamento.

### Estado

**Investigação encerrada sem modificação.** Há diferença de desempenho em microbenchmarks específicos, mas não foi identificada uma correção segura ou um ganho universal.
