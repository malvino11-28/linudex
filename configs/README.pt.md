# Arquivos de configuração

[English](README.md)

Este diretório contém arquivos de configuração opcionais para o ambiente Linudex.

A pilha mínima Debian/XFCE pode funcionar sem estes arquivos personalizados, mas determinadas configurações são necessárias para reproduzir a experiência integrada do LinuDex.

O sistema base necessita apenas de:

```text
Android
└── Termux
    ├── Termux:X11
    └── PRoot-Distro
        └── Debian
            └── XFCE
```

Os arquivos armazenados aqui existem para facilitar a reprodução, personalização ou restauração do ambiente após uma nova instalação.

## Estrutura

```text
configs/
├── debian/
│   ├── .bashrc
│   ├── autostart/
│   └── thumbnailers/
├── termux/
│   ├── .bashrc
│   ├── termux.properties
│   ├── termux-x11-preferences.txt
│   ├── sdcard.path.example
│   ├── README.md
│   └── README.pt.md
└── xfce/
    ├── assets/
    ├── gtk-3.0/
    ├── launchers/
    ├── panel/
    ├── webapps/
    └── xfconf/
```

## Configuração do Debian

Os arquivos dentro de `debian/` são destinados ao ambiente Debian executado através do PRoot-Distro.

Por exemplo:

```text
configs/debian/.bashrc
```

pode ser copiado para:

```text
/home/linudex/.bashrc
```

Ele pode conter aliases do shell, variáveis de ambiente, personalização do prompt e outras preferências do Bash.

## Configuração do Termux

Os arquivos dentro de `termux/` são destinados ao ambiente Termux executado no Android.

Eles podem conter:

- Aliases do Bash
- Preferências do shell
- Configurações da interface do Termux
- Teclas adicionais do teclado
- Configurações de comportamento do terminal
- Preferências do Termux:X11

Consulte [`termux/README.pt.md`](termux/README.pt.md) para mais detalhes.

## Configuração do XFCE

Os arquivos dentro de `xfce/` armazenam as configurações do ambiente gráfico personalizado, incluindo painel, lançadores, temas e atalhos.

Eles incluem configurações do desktop, painel, atalhos de teclado, gerenciador de janelas, DPI e Whisker Menu.

## Personalização do XFCE

A v0.5.0 acrescenta a configuração opcional da interface inspirada no Windows 10: arquivos Xfconf (painéis, atalhos, teclado, janela e tema), ajustes GTK CSS, configurações locais de Docklike e Genmon, SVGs e logo LX. Os arquivos locais são instalados normalmente em `~/.config/xfce4/xfconf/xfce-perchannel-xml/`, `~/.config/xfce4/panel/`, `~/.config/gtk-3.0/`, `~/.local/share/linudex/`, `~/.local/share/applications/` e `~/share/icons/linudex/`. Referências absolutas a `/home/linudex` pressupõem esse nome de usuário; devem ser ajustadas se necessário.

Antes de substituir qualquer arquivo, faça backup das configurações atuais e encerre o painel/ a sessão ao aplicar XMLs. Não copie arquivos de sessão, perfis de navegadores ou credenciais. O backup do desenvolvimento antecede ajustes finais do YouTube, Netflix e Chromium; compare o estado final do aparelho antes de publicar tais lançadores. A opção **Prefer scancodes when possible** pertence às preferências Android do Termux:X11 e deve ser ativada manualmente, além de configurar XKB como `br` (variante vazia). O CSS consolidado está sujeito à validação visual; wallpaper e ícones WebApps não fazem parte do backup exportado (os ícones são criados pelo Chromium).

## Configurações visuais — v0.5.1

O estado final utiliza **somente o painel XFCE inferior**; o painel superior foi removido. Ao exportar `xfce4-panel.xml`, preserve os IDs atuais de plugin e não restaure o painel superior antigo da v0.5.0. A pesquisa original foi substituída pelo **LinuDex Search v3**; seu CSS é independente (`~/.config/linudex-search/style.css`) e utiliza SVG próprio da lupa.

O novo menu de utilitários é exibido por Genmon com ícone de seta em `~/.local/share/linudex/chevron-up.svg`. O estilo escuro reside em `~/.config/linudex-quickmenu/style.css`. O Genmon do Wi-Fi chama `linudex-wifi-click`; seu ícone clicável é estilizado pelo seletor `#genmon-14 .genmon_imagebutton image` com `-gtk-icon-transform: scale(0.75)` no GTK CSS do painel. Esse ID foi validado no ambiente atual e deve ser conferido ao exportar para outro painel.

O ícone do **Thunar** foi alterado pelo editor de lançadores para uma pasta comum; versionar apenas o lançador local pertinente, sem substituir ícones do sistema inteiro. Os ícones da galeria e das configurações continuam vindos do tema instalado. Ao preparar a release, exportar as configurações finais **do aparelho**, não os backups anteriores aos testes da v0.5.1.

## Lançador do Samsung Internet e limpeza do CSS antigo — v0.5.2

O arquivo opcional `xfce/launchers/samsung-browser.desktop` chama o auxiliar Debian `~/.local/bin/linudex-samsung-browser`, que abre o Samsung Internet **no Android** por meio do TermuxAm. A interface é exibida pelo Samsung DeX sobre o Debian/XFCE; não se trata de uma janela nativa do XFCE. O lançador pode ser fixado no Docklike.

A pesquisa antiga da v0.5.0 utilizava seletores abrangentes `#launcher-arrow` no `gtk.css`. Eles também afetaram o lançador do Samsung Internet, dando-lhe indevidamente a aparência da antiga barra de pesquisa. A correção validada removeu apenas esses blocos obsoletos, preservando os demais estilos. O plugin LinuDex Search v3 utiliza CSS próprio e não depende das regras removidas. Exportar o CSS atual do dispositivo, não o snapshot desatualizado do repositório, antes do commit.

## Jogos Android no menu XFCE — v0.6.1

As quatro entradas de jogos aparecem localmente em **Whisker → Jogos** e podem ser fixadas no Docklike. O lançador Cinderbox/Stardew Valley existente foi preservado. Três arquivos `.desktop` adicionais foram criados localmente em `~/.local/share/applications/`: `untitled-goose-game.desktop`, `zelda-botw.desktop` e `lovers.desktop`. Os scripts Debian correspondentes são `~/.local/bin/linudex-goose`, `linudex-botw` e `linudex-lovers`. Consulte [Scripts](../scripts/README.pt.md).

As entradas desktop usam `Type=Application`, `Terminal=false`, `StartupNotify=false`, `Categories=Game;` e campo `Exec` apontando para o auxiliar, com o caminho de usuário `/home/linudex` testado. Os ícones foram configurados **manualmente** no editor de lançadores do XFCE por meio de imagens locais. Os ícones e os arquivos desktop finais **ainda não foram exportados** para o repositório. Não substituir por arte baixada aleatoriamente nem afirmar que esses ícones estão incluídos. O lançador do Lovers abre a seção Atalhos do Winlator e **não** inicia automaticamente o jogo Windows; o BOTW está classificado como experimental nos benchmarks.

### Exemplo reutilizável de arquivo `.desktop`

Após testar o script Debian correspondente em [Scripts](../scripts/README.pt.md), crie `~/.local/share/applications/meu-jogo.desktop` com este **modelo** (não é um lançador já exportado do Linudex):

```ini
[Desktop Entry]
Version=1.0
Type=Application
Name=Meu Jogo
Comment=Abrir um jogo Android pelo Linudex
Exec=/home/linudex/.local/bin/linudex-meu-jogo
Icon=applications-games
Terminal=false
StartupNotify=false
Categories=Game;
```

Substitua `Name` e `Exec` pelo nome do jogo e pelo **caminho absoluto** do script executável instalado; adapte `/home/linudex` se o nome de usuário Debian for diferente. `Icon=applications-games` é um ícone provisório do tema: selecione uma imagem local pelo editor de lançadores do XFCE para personalizá-lo. Salve o arquivo em `~/.local/share/applications/`, teste-o em **Whisker → Jogos** e, opcionalmente, fixe-o no Docklike. O exemplo não instala o jogo nem contorna restrições de Activities não exportadas no Android.

Não sobrescrever dados globais do menu XFCE, itens antigos do Docklike ou o lançador Samsung Internet da v0.5.2. São configurações locais ao usuário, separadas da inicialização do Android/Termux e do Debian.

## Integração de armazenamento e Thunar — v0.7.0

Instale `debian/thumbnailers/linudex-folder.thumbnailer` em `~/.local/share/thumbnailers/` do usuário Debian. O caminho Exec pressupõe `/home/linudex`; adapte-o para outro usuário. Instale o helper executável de `scripts/debian/linudex-folder-thumbnailer` em `~/.local/bin/` e instale ImageMagick. Forneça seus próprios PNGs licenciados em `~/.local/share/linudex/icons/`: `android-storage.png` e `sd-storage.png`. Os PNGs de terceiros não estão incluídos.

No Thunar, configure miniaturas como Sempre, encerre operações de arquivos, execute `thunar -q` e `pkill -x tumblerd` (o último pode retornar código diferente de zero se não estiver ativo) e reabra o Thunar. Adicione `~/AndroidStorage` e `~/SDStorage` à barra lateral de atalhos. As imagens personalizadas persistiram na visualização principal e na barra lateral no ambiente testado Thunar 4.20.2/Tumbler 4.20.0; trata-se de miniaturas, não de substituição nativa dos ícones.

A configuração XDG existente foi preservada: Downloads, Documents, Pictures, Music e Videos permanecem na pasta pessoal como links simbólicos para Download, Documents, Pictures, Music e Movies do Android, respectivamente. Desktop, Templates e Public permanecem privados no Debian. Não substitua pastas existentes por links antes de copiar e verificar seu conteúdo; veja [Software](../docs/software.pt.md). Não há exportação integral das preferências locais do Thunar nem dos ícones privados.


## Importante

Todas essas configurações são opcionais.

O Linudex deve continuar funcionando sem elas, e os scripts de instalação não devem depender de configurações cosméticas ou de conveniência, exceto quando isso estiver explicitamente documentado.

## Refinamentos de desktop — v0.8.0

- Em XFWM, use uma área de trabalho, desative scroll_workspaces e preserve snap/tile. Mantenha use_compositing=true para o escurecimento do Power Menu e fade da splash. O XML atualizado é uma referência; não sobrescreva ajustes locais não relacionados.
- Instale debian/autostart/linudex-quickmenu.desktop em ~/.config/autostart/. Ajuste o caminho Exec se o usuário não for linudex. O Genmon e o CSS existentes continuam.
- No Whisker, abra Propriedades → Comandos, substitua Sair... por /home/linudex/.local/bin/linudex-power-menu e desmarque o botão Bloquear tela. Não restaure um XML antigo do painel para aplicar esse ajuste.
- No Termux:X11, habilite Intercept system shortcuts pela interface. Veja [configuração Termux](termux/README.pt.md).
- Use o tema claro Android e linudex-go-dex para retornar ao DeX sem encerrar X11. A splash usa a logo LX já instalada em ~/share/icons/linudex/lx.png.

## Tela de bloqueio — v0.8.1

- Em Teclado do XFCE → Atalhos de aplicativos, associe Super+L a `/home/linudex/.local/bin/linudex-lockscreen`. Ctrl+Alt+L é uma alternativa; o XML de referência associa ambas as combinações ao mesmo executável, substituindo xflock4. Adapte o caminho para outro usuário sem sobrescrever atalhos não relacionados.
- Desative a inicialização automática do XFCE Screensaver, se presente. A credencial independente do LinuDex não utiliza PAM.
- Instale e configure a credencial antes de habilitar o novo iniciador; consulte [Scripts](../scripts/README.pt.md).
- Coloque imagens com licença adequada em `~/share/wallpapers/lockscreen/` (PNG, JPG, JPEG, WebP). Mantenha `~/share/wallpapers/lx-wpp.png` fora da coleção como fallback. Cópias com o mesmo nome e links simbólicos para o fallback são excluídos; remova manualmente cópias renomeadas.
- Mantenha o comando Sair do Whisker associado ao Power Menu. A ação Lock aciona a tela de bloqueio definitiva.
- Tab retorna da autenticação para o relógio; a tecla Esc física pode ser interceptada pelo DeX. Atalhos e acesso nativo ao Android permanecem fora da autoridade do bloqueio X11.
- O marcador opcional `~/.config/linudex/disable-startup-lock` desativa o bloqueio automático na próxima inicialização para recuperação. Remova-o após recuperar a sessão.

## Logs de eventos — v0.9.0

- Copie `termux/sdcard.path.example` para `~/.linudex/sdcard.path` no Termux nativo e substitua o exemplo pelo caminho real do volume Android. O arquivo é dispensável para armazenamento exclusivamente interno. A variável `LINUDEX_SDCARD_PATH`, quando não vazia, tem precedência para o seletor.
- Destino preferencial: `<microSD>/LinuDex/logs/`; fallback: `~/.linudex/logs/`. Bloqueios permanecem em `~/.linudex/run/logs/`.
- Limiar padrão de rotação: 2097152 bytes, mantendo três gerações anteriores. `LINUDEX_LOG_MAX_BYTES` pode alterar o limiar para testes.
- A configuração do seletor é independente do bind existente do microSD no Debian; preserve o bind funcional. O armazenamento compartilhado Android não aplica permissões Unix privadas como o armazenamento interno Termux. Nunca publique logs privados ou credenciais. Consulte [Scripts](../scripts/README.pt.md).

## Backup de configurações e diagnóstico — v0.9.0

- Instale os scripts em `~/.linudex/bin/` no Termux nativo e crie links simbólicos em `$PREFIX/bin/`: `linudex-backup` → `linudex-backup.sh`, `linudex-diagnostics` → `linudex-diagnostics.sh` (destinos absolutos). Consulte [Scripts](../scripts/README.pt.md).
- Os backups ficam sempre no armazenamento interno privado do Termux: `~/.linudex/backups/termux/` e `~/.linudex/backups/debian/`. A opção backups do seletor de armazenamento não é usada pelo utilitário final. Cada timestamp identifica um par correspondente de arquivos criptografados e arquivos SHA-256.
- A seleção Termux inclui, quando existentes, .bashrc, .termux, .shortcuts, .linudex/bin, .linudex/sdcard.path e os scripts start/stop/sessão/GPU listados no utilitário.
- A seleção Debian inclui perfis do shell, XFCE, GTK, Thunar, autostart, configurações LinuDex, menus, MIME/diretórios de usuário, executáveis locais, bibliotecas LinuDex, lançadores, ícones e wallpaper LX padrão, quando existentes. A credencial da tela de bloqueio fica dentro do arquivo criptografado; o marcador de bypass do bloqueio inicial é excluído. Coleção particular de wallpapers, documentos gerais, jogos, pacotes da distro, locks de runtime e logs centrais ficam fora da seleção.
- O diagnóstico utiliza a mesma configuração de cartão do seletor, mas verifica apenas leitura/travessia. O indicador legado Debian Backup detecta processos de backup integral PRoot, não o novo utilitário.
- Guarde a senha fora do arquivo e mantenha cópias criptografadas externas em mídia verificada. Nunca publique arquivos de backup, checksums, credenciais ou conteúdo privado de configurações. Consulte [Software](../docs/software.pt.md).

## Streaming Android nativo — v1.0.0

Os arquivos opcionais `xfce/launchers/youtube.desktop.example` e `xfce/launchers/netflix.desktop.example` são modelos, não exportações do dispositivo. Instale os auxiliares correspondentes conforme [Scripts](../scripts/README.pt.md). Prefira editar os lançadores existentes em `~/.local/share/applications/`: altere apenas `Exec` para `/home/linudex/.local/bin/linudex-youtube` ou `/home/linudex/.local/bin/linudex-netflix`, remova o `StartupWMClass` obsoleto do Chromium e preserve ícone, nome e categorias. Se a entrada estiver ausente, copie o modelo sem o sufixo `.example` e adapte o caminho do usuário. O ícone multimídia é um substituto do tema. O ícone da Netflix foi restaurado manualmente no dispositivo; a imagem local não está incluída. Atualize o painel XFCE e fixe novamente uma entrada recriada se necessário. Os exemplos WebApp do Chromium permanecem apenas como referência histórica. Janelas Android não expõem indicador de execução no XFCE; Android Window Proxy foi adiado.
