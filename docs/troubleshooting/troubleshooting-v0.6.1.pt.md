# Solução de problemas — v0.6.1

[English](troubleshooting-v0.6.1.md)

Este documento registra problemas de execução de jogos Android e integração com o XFCE encontrados na versão v0.6.1 do LinuDex, no Galaxy S10+ SM-G975F (Exynos 9820/Mali-G76), Android 12 e Samsung DeX. Os resultados são específicos do dispositivo e das versões testadas. Consulte [Software](../software.pt.md) e [Benchmarks](../benchmarks.pt.md) para configurações completas e medições.

## Índice de problemas

- [Lançadores Android não resolviam Intent apenas com o pacote](#lançadores-android-não-resolviam-intent-apenas-com-o-pacote)
- [Lovers não podia ser iniciado diretamente pela Activity do jogo](#lovers-não-podia-ser-iniciado-diretamente-pela-activity-do-jogo)
- [Lovers apresentava baixo desempenho com Gladio](#lovers-apresentava-baixo-desempenho-com-gladio)
- [Lovers apresentava corrupção gráfica severa com DXVK](#lovers-apresentava-corrupção-gráfica-severa-com-dxvk)
- [Breath of the Wild apresentou FPS insuficiente](#breath-of-the-wild-apresentou-fps-insuficiente)
- [Link's Awakening LASRecomp Beta 6.1 falhou no Android 12](#links-awakening-lasrecomp-beta-61-falhou-no-android-12)
- [Game Booster não pôde ser acessado para testes](#game-booster-não-pôde-ser-acessado-para-testes)

---

## Lançadores Android não resolviam Intent apenas com o pacote

### Sintomas

Ao tentar abrir aplicativos de jogos do Android a partir do Debian/XFCE usando somente o nome do pacote, ocorreu o erro `unable to resolve Intent`. O ícone no menu XFCE, isoladamente, não garantia o início da Activity correta.

### Diagnóstico

Era necessário identificar a Activity de inicialização exposta pelo APK, normalmente associada a `android.intent.action.MAIN` e `android.intent.category.LAUNCHER`. A ponte utilizada a partir do Debian é o TermuxAm em `/data/data/com.termux/files/usr/bin/am`, e não um processo executado dentro do X11.

### Solução validada

Utilizar o componente Android explícito `pacote/Activity` nos auxiliares de cada jogo. Os lançadores locais validados incluem:

```bash
/data/data/com.termux/files/usr/bin/am start --user 0 -n com.dalmac.untitledgooseport/.UnityPlayerActivity
/data/data/com.termux/files/usr/bin/am start --user 0 -n com.botwrecomp.android/com.botwrecompandroid.BOTWRecompAndroidActivity
```

Esses exemplos referem-se às versões testadas; após atualizações do APK, o componente deve ser confirmado novamente. O `--user 0` identifica o usuário Android principal, não concede root.

### Validação

As entradas do Whisker Menu iniciaram os aplicativos correspondentes no Android/DeX. O lançador anterior do Stardew Valley via Cinderbox foi preservado, sem duplicação. A execução não ocorre dentro da sessão X11 do Debian.

### Estado

**Resolvido nos aplicativos testados.** Mudanças nas Activities de versões futuras podem exigir atualização dos lançadores.

---

## Lovers não podia ser iniciado diretamente pela Activity do jogo

### Sintomas

O ícone do jogo no XFCE não conseguia abrir diretamente o executável Windows de **Lovers in a Dangerous Spacetime** no Winlator. A tentativa de tratar a tela de execução do jogo como Activity externa não resultou em um inicializador funcional.

### Diagnóstico

No Winlator 11.2 testado, a Activity de exibição do jogo não era exportada para outros aplicativos Android. A interface principal do Winlator podia ser aberta externamente, mas isso não equivalia a executar diretamente o jogo Windows.

### Solução de contorno validada

O auxiliar `linudex-lovers` utiliza `com.winlator/.MainActivity` por meio do TermuxAm. No Winlator, selecionar **Lovers** na seção **Atalhos (Shortcuts)**; esse atalho inicia o jogo sem exigir a navegação pelo desktop Windows do contêiner.

### Validação

O fluxo XFCE → Winlator → Atalhos → Lovers funcionou repetidamente na configuração testada.

### Estado

**Contorno validado.** O lançamento totalmente direto de Lovers a partir do XFCE não foi implementado.

---

## Lovers apresentava baixo desempenho com Gladio

### Sintomas

A alternativa **WineD3D + Gladio** no Winlator apresentou cerca de **9 FPS** e texto renderizado incorretamente no dispositivo testado.

### Diagnóstico

A combinação não forneceu desempenho ou renderização adequados para o jogo. O teste não isolou uma causa única do baixo FPS ou da corrupção visual.

### Solução de contorno validada

Descartar Gladio para esse jogo e manter o perfil funcional com **Vortek** como driver gráfico, **WineD3D** para Direct3D, **VirGL** para OpenGL, **Box64 Performance**, resolução **1280×720**, VSync desligado e limite de **30 FPS**.

### Validação

Na configuração selecionada, Lovers permaneceu jogável em cerca de **26–30 FPS** durante as cenas observadas, com controle e cooperativo funcionais e sem travamentos perceptíveis.

### Estado

**Alternativa Gladio rejeitada; perfil WineD3D/Vortek preservado.** Não há correção validada para Gladio.

---

## Lovers apresentava corrupção gráfica severa com DXVK

### Sintomas

Ao alterar o caminho Direct3D de WineD3D para **DXVK**, mantendo o perfil experimental do Winlator, o jogo iniciou, mas cores, texturas e objetos passaram a piscar e se misturar intensamente. A cena ficou injogável, apesar da leitura aproximada de **30–35 FPS**.

### Diagnóstico

A incompatibilidade foi observada no caminho gráfico **DXVK + VirGL** do aparelho testado. A causa exata e o componente responsável não foram isolados. Uma taxa de quadros maior não constitui melhoria se a imagem apresenta corrupção severa.

### Solução de contorno validada

Reverter a seleção de **Direct3D para WineD3D**, preservando Vortek, VirGL para OpenGL, Box64 Performance, 1280×720, VSync desligado e limite de 30 FPS. Não recomendar DXVK para esse jogo no perfil testado.

### Validação

O teste com DXVK foi interrompido após aproximadamente um minuto devido aos defeitos visuais. Com WineD3D, Lovers voltou a apresentar renderização funcional e jogabilidade estável nos testes relatados.

### Estado

**Corrupção do DXVK não resolvida; reversão para WineD3D validada.**

---

## Breath of the Wild apresentou FPS insuficiente

### Sintomas

A versão Android de **The Legend of Zelda: Breath of the Wild**, executada com BOTWRecompAndroid, iniciou, porém apresentou lentidão considerável: na versão v0.5.3-beta testada, o mundo aberto ficou em torno de **8–13 FPS** (aproximadamente 11 FPS típicos), e santuários alcançaram cerca de **16 FPS**. Uma build anterior registrou aproximadamente 5–10 FPS no mundo aberto.

### Diagnóstico

Os logs mostraram suporte Vulkan Mali 1.1.177, descompressão de texturas pela CPU, processamento de shaders durante a execução e cópias de dados no caminho da memória gráfica. Esses registros não identificaram uma causa única. Os dados de memória e temperatura não comprovaram superaquecimento ou falta de RAM como gargalo principal.

### Abordagem adotada

Testar resolução interna reduzida e opções de alternância de threads e memória compartilhada por arquivo. Essas opções não trouxeram melhoria suficiente: a mudança de threads resultou em aproximadamente 10 contra 11 FPS, e desativar a memória compartilhada por arquivo não produziu ganho relevante. Manter a entrada do jogo no XFCE identificada como **experimental**, sem declarar jogabilidade confortável.

### Validação

O jogo abriu e executou cenas de mundo aberto e santuários, mas os FPS permaneceram abaixo do objetivo de jogabilidade.

### Estado

**Não resolvido; jogo experimental.** Não houve otimização global do Android que corrigisse o desempenho.

---

## Link's Awakening LASRecomp Beta 6.1 falhou no Android 12

### Sintomas

A versão oficial **LASRecomp Beta 6.1** de *The Legend of Zelda: Link's Awakening* encerrou durante a inicialização do aplicativo no Android 12.

```text
java.lang.NoSuchMethodError: InputStream.readAllBytes()
LASRecompActivity.unpackBuilder
```

### Diagnóstico

O método Java `InputStream.readAllBytes()` não estava disponível para a chamada executada naquele ambiente Android 12. A falha ocorreu na inicialização e não demonstrou um problema causado pelo driver gráfico. Uma Beta 4 anterior havia rodado usando soulexit PanVK, mas não valida a Beta 6.1.

### Abordagem adotada

Não incluir a Beta 6.1 como jogo funcional da v0.6.1 e não atribuir a exceção Java ao driver Vulkan. Nenhuma versão substituta compatível foi validada para a seleção final dos quatro jogos.

### Validação

O erro foi identificado durante a inicialização; a Beta 6.1 não chegou à validação de jogabilidade no dispositivo testado.

### Estado

**Incompatibilidade não resolvida na Beta 6.1 testada; jogo excluído da seleção final.**

---

## Game Booster não pôde ser acessado para testes

### Sintomas

A opção Game Booster foi habilitada no contexto do Game Hub/Game Plugins, mas sua interface não pôde ser acessada para executar os testes de otimização planejados.

### Diagnóstico

Não houve coleta de medições comparativas com o Game Booster funcionando. Portanto, não foi possível atribuir melhorias de FPS a esse recurso.

### Abordagem adotada

Não alterar políticas globais de energia, frequência, limites térmicos ou gerenciamento de memória sem evidência de benefício. Preservar os perfis funcionais específicos dos jogos.

### Validação

Os jogos aprovados foram testados sem comprovar ganhos por Game Booster; os resultados observados estão em [Benchmarks](../benchmarks.pt.md).

### Estado

**Recurso não validado.** Nenhum ganho de desempenho foi atribuído a ele.
