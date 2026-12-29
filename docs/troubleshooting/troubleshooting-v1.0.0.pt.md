# LinuDex v1.0.0 — Solução de problemas

[English](troubleshooting-v1.0.0.md)

A validação cotidiana começou em 30/11/2026 no Galaxy S10+. Os testes de reprodução foram aprovados em 4 e 5 de dezembro.

## Índice de problemas

- [Reprodução e navegação do YouTube (LDX-001)](#reprodução-e-navegação-do-youtube-ldx-001)
- [Qualidade de reprodução e abertura da Netflix (LDX-002)](#qualidade-de-reprodução-e-abertura-da-netflix-ldx-002)
- [Limitações das janelas Android e dos lançadores](#limitações-das-janelas-android-e-dos-lançadores)
- [Abrir o LinuDex pelo DeX (LDX-003)](#abrir-o-linudex-pelo-dex-ldx-003)
- [Tela preta no Cinderbox (LDX-004)](#tela-preta-no-cinderbox-ldx-004)
- [Carrosséis da Netflix (LDX-005)](#carrosséis-da-netflix-ldx-005)

---

## Reprodução e navegação do YouTube (LDX-001)

**Observado:** o WebApp do Chromium apresentava pausas ou travamentos intermitentes em HD e tela cheia, sem botão de voltar visível. A extensão enhanced-h264ify selecionou H.264, mas não trouxe melhora perceptível. O Chromium 156.0.8078.108 no Debian 13/PRoot 5.1.107.102 indicou FFmpegVideoDecoder, decodificação por hardware e composição gráfica desativadas; os buffers amostrados tinham dados suficientes. O VirGL continuou funcional no glxgears (Mali-G76 via ANGLE); glxinfo -B retornou BadMatch em X_GetImage. O processo GPU do Chromium encerrou repetidamente com código 256 usando ANGLE GL/GLES, DRI3 desativado, solicitação de renderização por software e perfil limpo. O teste in-process GPU não funcionou. A causa exata permanece indeterminada; não foi constatada falha geral do VirGL.

**Solução intermediária:** Samsung Internet no DeX reproduziu 1080p em tela cheia com fluidez: 6 quadros descartados em cinco minutos a 30 FPS (no início) e 41 a 60 FPS (quase imperceptíveis). A barra de navegação resolveu a ausência do botão de voltar. Intents VIEW com identificador de aplicação e create_new_tab=false podiam reutilizar uma aba, mas retornavam à página inicial e ainda permitiam duplicações quando outra aba estava ativa. MAIN/LAUNCHER recuperava a tarefa existente do navegador, mas não identificava especificamente a aba do YouTube.

**Resolução:** utilizar o aplicativo Android oficial do YouTube pelo `linudex-youtube` e pela entrada existente no XFCE. Os testes de aceitação nativos passaram; o botão de voltar está integrado à barra de título do DeX. A navegação adaptada do Android é menos semelhante à de desktop e extensões de navegador não estão disponíveis. O benchmark intermediário do Samsung Internet não representa uma medição do aplicativo nativo.

---

## Qualidade de reprodução e abertura da Netflix (LDX-002)

**Observado:** a reprodução do filme testado no Chromium registrou 960×540, 23,976 FPS, H.264 High, bitrate de vídeo de 496 kbps, 167 quadros descartados de 1.373 (~12,2%), vazão aproximada de 22,47 Mbps e 45,337 segundos de buffer de vídeo na captura. O player indicou Widevine SW_SECURE_DECODE; o lançador utilizava User-Agent ChromeOS ARM64. O mesmo filme reproduziu normalmente em Full HD em outros dispositivos. No Samsung Internet, o conteúdo ficou carregando indefinidamente. As observações sugerem uma limitação local de reprodução; a contribuição específica de DRM e processamento não foi isolada.

**Resolução:** utilizar o aplicativo Android oficial da Netflix. O Intent MAIN/LAUNCHER apenas com o pacote não foi resolvido; a chamada explícita a `com.netflix.mediaclient/.ui.launch.UIWebViewActivity` funcionou. Os testes de aceitação nativos passaram no DeX e a interface foi considerada satisfatória. Não foram fornecidos contadores numéricos da reprodução nativa. Se uma atualização modificar o componente, verifique a Activity de inicialização instalada antes de atualizar o auxiliar.

---

## Limitações das janelas Android e dos lançadores

Os dois aplicativos Android são exibidos sobre o Termux:X11 no DeX, não como janelas nativas do XFCE. O Docklike não apresenta o indicador de execução X11 habitual. A proposta Android Window Proxy foi explicitamente adiada para manter o foco da v1.0.0 nas correções essenciais. Se uma entrada XFCE for excluída acidentalmente, recrie-a com os modelos de lançadores e selecione um ícone local pelo editor XFCE; isso foi feito para a Netflix. Não exclua outros perfis Chromium nem altere lançadores alheios. Consulte [Scripts](../../scripts/README.pt.md) e [Configurações](../../configs/README.pt.md).

LDX-001 e LDX-002 foram resolvidos com os apps Android. A navegação pelo catálogo da Netflix é tratada em LDX-005.

## Abrir o LinuDex pelo DeX (LDX-003)

Ao reativar a tela, a usuária encontrava o Termux:X11 minimizado. O [atalho Abrir LinuDex](../../scripts/README.pt.md#abrir-linudex-ldx-003) traz a janela de volta quando o controlador mantém a sessão bloqueada via flock. Com a trava livre, executa o inicializador habitual.

Validação aprovada no Galaxy S10+ com a sessão minimizada, após desligar pelo Quick Menu, com cliques repetidos sem duplicação de sessão e após reiniciar o aparelho. A parada isolada após ociosidade continua em observação.

## Tela preta no Cinderbox (LDX-004)

**Mitigado no Galaxy S10+.** O lançador `linudex-cinderbox` com `0x10008000` permitiu reabrir o jogo após fechar a janela pelo X do DeX no primeiro teste. Ao sair pelo menu do Stardew Valley, o Cinderbox pode continuar aberto e exibir uma tela preta na próxima inicialização.

1. Salve a partida antes de sair. Para retomar uma partida minimizada, use os Recentes.
2. Se a tela ficar preta, remova apenas o Cinderbox dos Recentes do DeX e abra o Stardew Valley novamente.
3. Se necessário, use **Forçar parada** nas informações do Cinderbox no Android e reabra o jogo.

**Fechar tudo** também funcionou depois de selecionar **Manter aberto** para o Termux:X11 nos Recentes. O DeX permitiu proteger um único aplicativo. O Debian e suas janelas permaneceram ativos no teste, com o Termux convencional já fechado. Salve o trabalho nos demais aplicativos e confira a proteção antes de usar essa opção. A persistência após reiniciar o aparelho ainda não foi verificada.

A automação pelo Quick Menu ficou para depois da v1.0.0.

## Carrosséis da Netflix (LDX-005)

**Limitação conhecida.** Na Netflix para Android no DeX, use as setas esquerda e direita para percorrer os títulos. Se necessário, pressione Tab para selecionar uma capa primeiro. No S10+ com mouse de três botões, arrastar as capas, usar Shift com a roda ou apontar para a borda não permitiu avançar. A navegação horizontal apenas com o mouse ficou para uma versão futura.
