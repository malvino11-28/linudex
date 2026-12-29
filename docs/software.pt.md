# Configuração de software

[English](software.md)

Este documento descreve a configuração do LinuDex, incluindo a base Debian/XFCE e as integrações acrescentadas durante o desenvolvimento. O ambiente atual inclui gerenciamento de sessão, VirGL + ANGLE opcional por aplicativo, armazenamento compartilhado, integração Android/DeX, autenticação, logs, diagnóstico e backups de configurações. As seções seguintes preservam os procedimentos e registros de cada etapa; não constituem ainda um instalador completo validado da v1.0.0.

## Pilha final da v0.2.0

```text
Android 12 / One UI 4.1
├── Samsung DeX
├── Termux:Boot
├── Termux:Widget
└── Termux (build do F-Droid)
    ├── PulseAudio
    ├── Termux:X11
    └── PRoot-Distro
        └── Debian 13 ARM64 (`linudex`)
            └── XFCE
```

## 1. Host Termux

O Termux foi instalado pelo F-Droid. O ambiente host foi atualizado e os pacotes principais passaram a ser instalados pelos scripts do projeto. Os requisitos do host na v0.2.0 incluem:

```text
git
curl
wget
nano
openssh
proot-distro
x11-repo
termux-x11-nightly
pulseaudio
```

A arquitetura do aparelho foi confirmada com:

```bash
uname -m
```

Arquitetura esperada:

```text
aarch64
```

## 2. Instalação do Debian

O Debian 13 ARM64 foi instalado através do PRoot-Distro com o nome local `linudex`.

O ambiente pode ser acessado com:

```bash
proot-distro login linudex
```

A configuração básica do Debian incluiu atualização dos pacotes e instalação dos utilitários comuns:

```bash
apt update
apt upgrade
apt install -y sudo git curl wget nano ca-certificates locales procps htop file unzip zip
```

![Debian 13 instalado através do PRoot-Distro](../images/screenshots/debian-13-installed.png)

## 3. Usuário desktop sem root

Foi criado um usuário dedicado chamado `linudex` para uso normal do desktop.

Como as sessões iniciadas pelo PRoot-Distro não expuseram o grupo suplementar `sudo` como esperado, foi adicionada uma regra explícita ao sudoers usando `visudo`:

```text
linudex ALL=(ALL:ALL) ALL
```

A configuração foi validada com:

```bash
sudo whoami
```

Resultado esperado:

```text
root
```

Consulte [Troubleshooting](troubleshooting/README.pt.md) para entender por que isso foi necessário.

## 4. XFCE

XFCE e o suporte D-Bus para X11 foram instalados dentro do Debian:

```bash
sudo apt update
sudo apt install -y xfce4 dbus-x11
```

A configuração do desktop na v0.2.0 utiliza:

- saída 1920×1080 pelo Termux:X11;
- DPI 115;
- compositor do XFCE desativado;
- painel de 40 px com Whisker Menu;
- layout de desktop simplificado;
- `Ctrl+Alt+T` para `xfce4-terminal`;
- `Super+E` para Thunar;
- `Super+B` para Firefox ESR.

As configurações reproduzíveis correspondentes ficam em `configs/`.

## 5. Termux:X11

No lado do Termux, o repositório X11 e o componente de linha de comando do Termux:X11 são instalados pelo script de setup. O aplicativo Android correspondente do Termux:X11 também é necessário.

Como a instalação principal do Termux veio do F-Droid, foi utilizada a variante do APK Termux:X11 sem `sharedUid`.

As preferências da v0.2.0 utilizam saída exata em 1920×1080 e modo fullscreen. As preferências exportadas do Termux:X11 ficam armazenadas em `configs/termux/`.

## 6. Inicialização da sessão gráfica

O fluxo normal da v0.2.0 utiliza `scripts/termux/start-linudex.sh` em vez de digitar manualmente todos os comandos.

O script inicia a pilha nesta ordem:

```text
PulseAudio
    ↓
Servidor Termux:X11
    ↓
Activity Android do Termux:X11
    ↓
PRoot-Distro
    ↓
Debian como usuário `linudex`
    ↓
D-Bus
    ↓
XFCE
```

A sessão Debian subjacente continua utilizando diretório temporário compartilhado e `DISPLAY=:1`.

![Linudex executando XFCE e Firefox através do Termux:X11](../images/screenshots/linudex-xfce-firefox.png)

## 7. Armazenamento compartilhado do Android

O armazenamento compartilhado do Android foi habilitado pelo Termux e exposto ao usuário Debian como `~/AndroidStorage`.

Isso fornece um caminho prático para troca de arquivos entre Android/DeX e o desktop Debian sem precisar copiar arquivos através de ADB ou serviços de rede.

## 8. Integração de áudio

O PulseAudio executa no lado do Termux e disponibiliza um servidor TCP local. Os aplicativos Debian utilizam:

```text
PULSE_SERVER=tcp:127.0.0.1
```

O fluxo resultante é:

```text
Aplicativo Debian
       ↓
Cliente PulseAudio
       ↓
tcp:127.0.0.1
       ↓
PulseAudio no Termux
       ↓
Áudio Android / DeX
```

O áudio foi validado com Firefox ESR e a interface PulseAudio Volume Control.

![Áudio do Firefox ESR roteado através do PulseAudio](../images/screenshots/linudex-v0.2-audio.png)

## 9. Aplicativos essenciais

O ambiente Daily Driver da v0.2.0 inclui:

- Firefox ESR;
- Evince;
- VLC;
- Ristretto;
- Mousepad;
- Galculator;
- Xarchiver e integração de compactação com o Thunar;
- LibreOffice Writer, Calc e Impress;
- localização do LibreOffice e correção ortográfica em português do Brasil;
- fontes Carlito, Caladea, Liberation e Noto para maior compatibilidade com documentos.

A lista de pacotes é automatizada por `scripts/debian/install-apps.sh`.

![LibreOffice Writer executando no Linudex](../images/screenshots/linudex-v0.2-libreoffice.png)

## 10. Inicialização automática e controle manual

O Termux:Boot é utilizado para iniciar o Linudex automaticamente após o boot do Android. O script de boot aguarda `sys.boot_completed`, reserva um período para estabilização do ambiente gráfico e então executa `start-linudex.sh`.

O processo de boot grava o log em:

```text
~/linudex-boot.log
```

Como o Android pode restringir Activities iniciadas em segundo plano, foi concedida ao Termux a permissão **Aparecer sobre outros apps** para permitir que a Activity do Termux:X11 seja aberta automaticamente durante o boot.

O Termux:Widget fornece atalhos manuais `Start-Linudex` e `Stop-Linudex` para situações em que o ambiente Debian precisa ser iniciado ou encerrado a partir do Android/DeX.

## 11. Ajustes no host Android

Para o ambiente da v0.2.0:

- Termux e Termux:X11 estão configurados sem restrições de bateria.
- RAM Plus está configurado para 8 GB. Trata-se de memória virtual baseada no armazenamento, e não RAM física.
- O carregamento está limitado a 85% para reduzir desgaste da bateria durante uso estacionário.
- Nas Opções do desenvolvedor do Android, **Tamanho de buffer de logger** está definido como **Desativado**.
- Nas Opções do desenvolvedor do Android, **Processamento acelerado** está ativado.
- O limite de processos phantom do Android 12 é aumentado durante os testes após encerramentos repetidos por `signal 9`. Consulte [Troubleshooting](troubleshooting/README.pt.md).

As opções de buffer do logger e processamento acelerado são documentadas como ajustes do host; não foi realizado um benchmark isolado para atribuir ganho de desempenho quantificado a nenhuma das duas.

## 12. Limitações atuais da v0.2.0

- O workaround atual do Phantom Process Killer utiliza comportamento temporário `until_reboot` e pode precisar ser reaplicado após reiniciar o aparelho.
- A validação final do layout de teclado depende do teclado físico.
- Ajustes finais de mouse e escala de tela devem ser validados novamente com o conjunto definitivo de monitor/hub.
- O cold boot automático diretamente na configuração HDMI final do Samsung DeX ainda depende de validação com o hardware definitivo.
- O gabinete físico e a refrigeração ativa pertencem à fase de hardware.

## 13. Compatibilidade experimental x86/x86-64 (v0.3.0)

O desktop da v0.2.1 continua sendo a base estável. A versão v0.3.0 adiciona componentes opcionais de compatibilidade com softwares Linux e Windows x86-64, sem alterar a sequência normal de inicialização do XFCE.

### Software testado

| Componente               | Versão testada              | Observações                                   |
| ------------------------ | --------------------------- | --------------------------------------------- |
| Box64, base Wine         | 0.3.4 (`/usr/bin/box64`)    | Configuração funcional para programas Windows |
| Box64, aplicativos Linux | 0.4.5 compilado manualmente | Wrapper local `~/run-x86_64.sh`               |
| Wine                     | 9.18-staging                | Prefixo selecionado `.xow64_test`             |
| WineD3D                  | 9.2                         | Compatibilidade Direct3D                      |
| VirGL / ANGLE            | Perfis OpenGL e Direct3D    | Ponte gráfica para Vulkan do Android          |
| DepotDownloader          | 3.4.0 Linux ARM64           | Download de depots sem SteamWebHelper         |

Estas são versões utilizadas durante o desenvolvimento, não um procedimento automatizado de instalação a partir do zero. Nem todos os wrappers gráficos e de compatibilidade utilizados localmente estão publicados no repositório.

### Perfil gráfico Linux x86-64

Execute no **Termux**, com o desktop já iniciado:

```bash
~/start-linux-gpu.sh
```

O auxiliar seleciona o perfil `gl` e o modo ANGLE `vulkan`. Dentro do **Debian**, os aplicativos Linux x86-64 são iniciados pelo wrapper Box64 configurado localmente. O Xonotic foi testado por esse caminho.

### Perfil gráfico Windows x86-64

Execute no **Termux**:

```bash
~/start-wine-gpu.sh
```

Entre no Debian com o diretório temporário compartilhado do X11, se necessário:

```bash
proot-distro login linudex --user linudex --shared-tmp --env DISPLAY=:1 --env PULSE_SERVER=tcp:127.0.0.1
```

Execute no **Debian**, com o prefixo Wine já configurado:

```bash
cd "$HOME/xow64_prefix/.xow64_test/drive_c/Games/Seraph-Depot"
~/xow64 r "Seraph's Last Stand.exe"
```

Para encerrar, utilize `~/stop-xow64-wine.sh` no Debian. Evite o comando experimental `~/xow64 q`, pois ele pode encerrar processos do X11/desktop que não pertencem ao Wine. Não é necessário reiniciar todo o desktop para alternar os perfis, a menos que surja algum problema.

### DepotDownloader

O DepotDownloader 3.4.0 nativo ARM64 foi instalado em `~/opt/depotdownloader-3.4.0`. No ambiente Android/PRoot testado, o runtime .NET precisou da seguinte variável para iniciar:

```bash
DOTNET_GCHeapHardLimit=1C0000000
```

O valor representa um limite do heap do coletor de lixo do .NET, e não um requisito de 7 GiB de RAM física disponível. O auxiliar local `~/depotdownloader.sh` define essa variável antes de iniciar o aplicativo. Credenciais e códigos Steam Guard devem ser informados interativamente e não podem ser publicados no repositório.

O DepotDownloader permite baixar arquivos de jogos da própria conta sem executar a interface Steam completa. Ele não garante funcionamento sem o cliente Steam e não contorna DRM ou exigências do Steamworks.

### Estado de compatibilidade

- Linux x86-64: Xonotic executou pelo caminho Box64/OpenGL.
- Windows x86-64: Seraph's Last Stand executou sem manter a Steam aberta, com baixo desempenho observado.
- Windows x86-64: 9 Kings inicializou a Unity, mas não chegou à partida; foram observadas limitações gráficas e comportamento de inicialização da Steam.
- Linux x86-64: Terraria iniciou o executável pelo Box64, mas solicitou inicialização pelo cliente Steam.

As medições de desempenho e limitações de reprodução estão em [Benchmarks](benchmarks.pt.md), com detalhes dos erros em [Troubleshooting](troubleshooting/README.pt.md).

## 14. Interface inspirada no Windows 10

A v0.5.0 personaliza o XFCE do Debian 13 ARM64, preservando Termux:X11, PRoot-Distro e Samsung DeX como base. O resultado foi validado no Galaxy S10+ utilizado no desenvolvimento; os componentes visuais são opcionais e não alteram a base histórica da v0.2.x.

### Interface e dependências

- Tema GTK e ícones **Windows 10** de B00merang instalados no usuário (`~/.themes/Windows 10` e `~/.icons/Windows 10`).
- Painel inferior do XFCE com 40 px de altura, 100% da largura, fundo escuro e borda configurada; painel superior com ocultação automática. O `xfwm4.xml` exportado indica `use_compositing=true` nesta configuração, diferentemente dos testes antigos.
- **Whisker Menu** com imagem `~/share/icons/linudex/lx.png`, área de clique ajustada em `~/.config/gtk-3.0/gtk.css`; **Docklike** para aplicativos fixados e janelas abertas.
- Launcher de pesquisa com `Exec=xfce4-appfinder --collapsed`, SVG em `~/.local/share/linudex/search.svg` e botão de 280 px. É um lançador clicável, não uma caixa de digitação direta.
- Genmon de Wi-Fi e bateria do Android, plugin PulseAudio, systray e relógio digital com hora `%R` e data `%d/%m/%Y`.
- Botão **Mostrar área de trabalho** implementado com Genmon, `xprop -root _NET_SHOWING_DESKTOP` e `wmctrl -k on|off`, substituindo o botão padrão.

Os pacotes XFCE necessários incluem `xfce4-whiskermenu-plugin`, `xfce4-docklike-plugin`, `xfce4-genmon-plugin`, `xfce4-pulseaudio-plugin` e `xfce4-panel-profiles`; os comandos auxiliares incluem `wmctrl`, `x11-utils` (`xprop`) e Python 3. O uso de cada componente pressupõe que o Termux:X11 esteja iniciado no display `:1` e que a sessão XFCE tenha um barramento D-Bus de sessão.

### Teclado brasileiro e atalhos

Configuração XKB no XFCE: layout `br`, variante vazia (ABNT2 padrão). A sessão foi configurada para `LANG=pt_BR.UTF-8`. **Para que acentos sejam compostos corretamente com o teclado físico, é necessário ativar `Prefer scancodes when possible` nas preferências do aplicativo Android Termux:X11.** Esse ajuste não é aplicado automaticamente pela importação dos XML do XFCE.

| Atalho    | Ação validada                                                                                              |
| --------- | ---------------------------------------------------------------------------------------------------------- |
| `Super`   | Whisker Menu                                                                                               |
| `Super+E` | Thunar                                                                                                     |
| `Super+R` | Application Finder recolhido                                                                               |
| `Super+T` | XFCE Terminal                                                                                              |
| `Super+D` | Mostrar área de trabalho (verificar a persistência no XML final; o backup enviado não contém a combinação) |
| `Alt+Tab` | Alternar janelas                                                                                           |
| `Alt+F4`  | Fechar janela                                                                                              |

### Integração do estado Android

O monitor Termux consulta `termux-battery-status` e `termux-wifi-connectioninfo` (pacote de comandos **Termux:API** e aplicativo Android correspondente). Os JSONs ficam em `$HOME/.linudex/status/` do Termux; o script `linudex-status` do Debian os lê pelo caminho compartilhado e produz texto/ícones do Genmon. O monitor consulta os dois serviços sequencialmente e espera 45 segundos ao fim do ciclo; os Genmon de bateria e Wi-Fi atualizam a cada 15 segundos. Dados com mais de 180 segundos ou inválidos são mostrados como indisponíveis. A inicialização e o encerramento do monitor devem ser integrados aos scripts Start/Stop e à limpeza da sessão. Consulte [Arquitetura](architecture.pt.md).

### Chromium ARM64, Widevine e aplicações web

No dispositivo foi testado o **Chromium 156.0.8078.79**, em Debian 13 ARM64. O wrapper local `/usr/local/bin/chromium-gpu` utiliza `GALLIUM_DRIVER=virpipe`, `--use-gl=egl`, `--ignore-gpu-blocklist` e, na configuração que iniciou, `--no-sandbox` e `--disable-gpu-sandbox`. É necessário propagar os argumentos com `"$@"` no comando `exec`. O Chromium atual **não iniciou com a sandbox habilitada** no PRoot testado; essa variante é **experimental e insegura para navegação geral**, não deve ser proposta como padrão seguro. Consulte [Troubleshooting](troubleshooting/troubleshooting-v0.5.0.pt.md).

O User-Agent global que imitava ChromeOS impedia a conclusão de desafios Cloudflare nos sites testados; removê-lo do navegador geral corrigiu o problema. A Netflix dependeu de uma identificação ChromeOS separada e de Widevine. O DRM foi instalado usando o projeto externo [Asahi Linux Widevine Installer](https://github.com/AsahiLinux/widevine-installer), com ferramentas auxiliares como `squashfs-tools`.

Para criar **Netflix** e **YouTube** como WebApps, no Chromium usar **⋮ → Cast, save and share → Install [site]**. Depois, localizar o `.desktop` gerado em `~/.local/share/applications/` e ajustar `Exec`, `--app=https://...`, `--class=NomeApp` e `StartupWMClass=NomeApp`; preservar `Icon=` gerado pelo navegador. Quando necessário, usar `--user-data-dir` próprio para isolar o perfil. No caso do YouTube, o método de fixação validado foi: **abrir o aplicativo, clicar com o botão direito no ícone da janela no Docklike e selecionar “Fixar no dock”**. Fixá-lo diretamente pelo Whisker não funcionou.

A Netflix utiliza User-Agent próprio no lançador, de forma que o navegador geral mantenha o User-Agent padrão. Exemplo do sufixo para o script de inicialização do WebApp: `--user-agent="Mozilla/5.0 (X11; CrOS aarch64 15329.44.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36" "$@"`. O `Exec` final do WebApp deve ser verificado na instalação antes de copiar para outro aparelho.

### Recursos e instalação

As configurações editáveis e recursos próprios do Linudex devem ser preservados em `configs/`. O wallpaper será disponibilizado separadamente em `images/`. Os ícones individuais de Netflix e YouTube são gerados pelo Chromium durante a instalação e não devem ser versionados como dependências fixas. Aplicar um CSS consolidado apenas depois de confirmar visualmente o resultado no dispositivo. Para instalação e recuperação das configurações, consulte [`configs/README.pt.md`](../configs/README.pt.md) e [`scripts/README.pt.md`](../scripts/README.pt.md).

## 15. Refinamentos de usabilidade do desktop

A v0.5.1 preserva a base Android/Termux/PRoot-Distro/Debian e concentra os ajustes no **painel inferior do XFCE**, que passou a ser o único painel utilizado. O painel superior foi removido por não ser mais necessário. A experiência do Docklike, do Whisker Menu e dos indicadores existentes foi mantida.

### LinuDex Search

O lançador visual da v0.5.0 foi substituído pelo **LinuDex Search v3**, plugin do XFCE Panel desenvolvido em C/GTK 3. O campo é editável diretamente na barra, com 280 px de largura e aproximadamente 36 px de altura; os resultados aparecem em uma janela GTK posicionada acima do painel, exibindo até oito aplicativos por busca, com nomes e ícones. Foi validada a pesquisa por nome, abertura por clique ou Enter, seleção por setas, fechamento com Esc e limpeza após executar um aplicativo. O menu de resultados também fecha ao perder o foco.

A aparência conserva o fundo `#343434`, a borda `#585858`, a lupa vetorial e o texto _Pesquisar_ da versão anterior. O SVG da lupa e o texto real foram separados para evitar sobreposição e perda de contraste. Os ícones dos resultados são limitados proporcionalmente a **24 × 24 px**, corrigindo o tamanho excessivo observado no LocalSend. O CSS do plugin fica isolado em `~/.config/linudex-search/style.css`, sem substituir o GTK CSS do painel.

Para compilar no Debian 13 ARM64, foram utilizados `build-essential`, `pkg-config`, `libgtk-3-dev`, `libxfce4panel-2.0-dev` e `libxfce4ui-2-dev`. O plugin utiliza os arquivos `linudexsearch.c`, `linudexsearch.desktop`, `search-icon.svg`, `style.css`, `build.sh` e `install.sh`. A instalação local coloca a biblioteca no diretório de plugins do XFCE e reinicia o painel com `xfce4-panel -r`. **O código-fonte e as configurações da v0.5.1 deverão ser integrados ao repositório antes de marcar a release.**

### Menu de utilitários e atalhos Android

Foi adicionado um Genmon com **seta para cima** para abrir o `linudex-quickmenu`, menu GTK sob demanda com três atalhos: **Bluetooth** (configurações do Android), **Photo Gallery** (`gthumb`) e **Settings** (`xfce4-settings-manager`). O menu usa fundo escuro `#202020`, destaque `#383838` e rótulos em inglês. Não mantém um daemon ativo após seu fechamento.

O Genmon de Wi-Fi foi tornado clicável pelo script `linudex-wifi-click`, que reaproveita a saída de `linudex-status wifi` e acrescenta a ação `<iconclick>`. O ícone continua indicando o estado da rede; sua escala final foi ajustada para **0.75** com um seletor CSS restrito ao `genmon-14`. O clique abre as configurações **do Android**, sem instalar gerenciadores de rede Linux para controlar o dispositivo.

Os atalhos do Android usam `linudex-android-settings` e o executável TermuxAm `/data/data/com.termux/files/usr/bin/am`, com as ações `android.settings.WIFI_SETTINGS` e `android.settings.BLUETOOTH_SETTINGS`. Foi validado o acionamento a partir do Debian. A chamada direta a `/system/bin/am` não funciona nessa sessão por rejeição de identidade/UID; ela não deve ser usada para esses atalhos.

O **Thunar** recebeu um ícone de pasta convencional pelo editor de lançadores, sem substituição do gerenciador de arquivos. O **gThumb** foi instalado como galeria de imagens. A bateria, o relógio, o Docklike e a pesquisa foram preservados durante os ajustes finais.

### Armazenamento compartilhado

O acesso ao `~/AndroidStorage` estava bloqueado tanto no Termux quanto no Debian, embora os links simbólicos existissem. Foi restaurado ao ativar **Acesso a todos os arquivos** nas permissões especiais do Android para **Termux e Termux:API**. O acesso pelo Debian foi confirmado sem alterações no PRoot, em `--bind` ou nos scripts de inicialização. Esta correção pontual não amplia o escopo da v0.5.1 para uma reformulação da integração Android–Debian. Consulte [Troubleshooting v0.5.1](troubleshooting/troubleshooting-v0.5.1.pt.md).

## 16. Segurança de navegação e integração com navegador Android — v0.5.2

A v0.5.2 investiga as limitações de segurança dos navegadores executados no Debian por PRoot. Chromium e Brave, no ambiente testado, exigiam `--no-sandbox` ou não funcionavam de maneira confiável com os requisitos normais de isolamento. Esse parâmetro desabilita proteções importantes e não deve ser tratado como solução de segurança para navegação geral. O Chromium permanece como alternativa para os WebApps Netflix/YouTube já testados, com essa limitação conhecida.

O Firefox ESR foi investigado por diagnósticos do navegador e dados de processos em `/proc`. Algumas observações mostraram `NoNewPrivs: 1` e `Seccomp: 2`, mas não comprovaram o funcionamento de todo o isolamento multiprocessos e das proteções de namespaces. Diagnósticos anteriores também indicaram indisponibilidade de user namespaces. Portanto, **não é correto afirmar nem que o sandbox completo foi validado nem que todas as proteções do Firefox estavam desativadas**.

Tentou-se GNOME Web com Bubblewrap, mas a execução testada falhou com `execvp /usr/bin/true: No such file or directory`, sem diagnóstico definitivo da causa. O LibreWolf abriu, porém apresentou desempenho insatisfatório em sites pesados, como ChatGPT, YouTube e GitHub. Como resultado, priorizou-se o **Samsung Internet nativo do Android**, executado pelo Samsung DeX, em vez de depender de um sandbox de navegador Linux não validado no PRoot.

Essa é uma escolha prática de implantação, não uma certificação de segurança do Samsung Internet. Aplicativos do Android continuam sujeitos ao modelo de execução e proteção do próprio Android; o launcher XFCE não transfere o navegador para o Debian.

## 17. Desempenho e manutenção — v0.6.0

O Galaxy S10+ testado (`SM-G975F`) utiliza Exynos 9820/Mali-G76, Android 12, Termux 0.118.3 (F-Droid), Termux:X11 e Debian ARM64 pelo PRoot-Distro. O Debian passou de 13.6 para **13.8** (121 pacotes; a simulação não previa adições ou remoções). Após a atualização, `apt list --upgradable` e `dpkg --audit` não indicaram pendências nem inconsistências.

### Inicialização e gráficos

O `scripts/termux/start-linudex.sh` aguarda o socket do Termux:X11 com tentativas limitadas no lugar de uma espera inicial fixa de dois segundos, corrige o loop da atividade Android e remove a espera redundante de três segundos antes do monitor de estado. A versão alterada passou no `bash -n` e iniciou a sessão gráfica normalmente. O PulseAudio e o encerramento abrangente foram preservados.

No Termux, `scripts/termux/start-linux-gpu.sh` inicia manualmente `virgl_test_server_android --angle-gl`. No Debian, instale `scripts/debian/linudex-gpu` em `~/.local/bin/linudex-gpu` e execute `linudex-gpu glxgears -info` com o servidor ativo. O auxiliar define `GALLIUM_DRIVER=virpipe` para **um único processo**. O teste identificou `virgl (ANGLE (ARM, Mali-G76, ...))`; `glxinfo -B` produziu `BadMatch (X_GetImage)`, embora `glxgears` funcionasse. Não definir `MESA_GL_VERSION_OVERRIDE`, `MOZ_X11_EGL` ou `LD_PRELOAD` globalmente. Automação de start/stop/status do VirGL e otimização por aplicativo foram adiadas.

### Manutenção e configurações preservadas

Diretórios selecionados de cache de navegadores Linux foram removidos de `~/.cache` (aproximadamente 1,1 GB de cache total antes da limpeza); perfis dos aplicativos e caches Mesa/Box64/XFCE foram preservados. A economia é de armazenamento, não de RAM ou velocidade comprovadas. A inspeção RSS/PSS não indicou consumo anormal do painel XFCE. Testes PRoot não justificaram mudar `--shared-tmp`, `--sysvipc`, `--link2symlink` ou bindings. O ADB confirmou bucket de standby 5, execução em segundo plano permitida, exceções Doze para Termux/Termux:X11/Termux:API e o limite phantom anterior de 2147483647. O estado térmico permaneceu 0 nas amostras em repouso e após dez minutos de vídeo/múltiplas abas. Não foram aplicadas novas configurações globais de energia, temperatura ou RAM Plus. Consulte [Benchmarks](benchmarks.pt.md).

## 18. Jogos Android e lançadores XFCE — v0.6.1

As quatro entradas da categoria **Jogos** do Whisker utilizam o ambiente de jogos nativo do Android/DeX, não o servidor X11 do Debian. O Debian chama o TermuxAm em `/data/data/com.termux/files/usr/bin/am` para iniciar explicitamente uma Activity Android. Isso evita o erro `unable to resolve Intent` observado ao solicitar a abertura somente pelo pacote. Os scripts e lançadores `.desktop` são opcionais e locais ao usuário; os scripts de boot não foram modificados.

| Jogo | Método de execução no Android | Comportamento do lançador XFCE |
| --- | --- | --- |
| Stardew Valley | Versão de PC pelo Cinderbox | Lançador local **Stardew Valley** existente, preservado |
| Untitled Goose Game | Port Android de Dalmac, `com.dalmac.untitledgooseport` | `linudex-goose` chama `com.dalmac.untitledgooseport/.UnityPlayerActivity` |
| The Legend of Zelda: Breath of the Wild | BOTWRecompAndroid, `com.botwrecomp.android` | `linudex-botw` chama `com.botwrecomp.android/com.botwrecompandroid.BOTWRecompAndroidActivity` |
| Lovers in a Dangerous Spacetime | Jogo Windows pelo Winlator 11.2 | `linudex-lovers` abre `com.winlator/.MainActivity`; é necessário **selecionar Lovers nos Atalhos do Winlator** |

Os auxiliares novos foram testados em `~/.local/bin/linudex-goose`, `linudex-botw` e `linudex-lovers`, com entradas `~/.local/share/applications/untitled-goose-game.desktop`, `zelda-botw.desktop` e `lovers.desktop`. Os arquivos de desktop utilizam `Categories=Game;`, `Terminal=false` e ícones de imagem escolhidos no editor do XFCE; a fixação no Docklike é opcional. Consulte [Scripts](../scripts/README.pt.md) e [Configurações](../configs/README.pt.md). Se um lançador falhar após atualizar o APK, confira novamente o nome da Activity do Android.

A seção **Atalhos** do Winlator já contém o Lovers funcional, evitando abrir o desktop Windows do container. A Activity de exibição do jogo não é exportada para outros aplicativos Android; portanto, o fluxo XFCE validado abre a interface do Winlator, **não inicia o jogo diretamente**. A configuração jogável usa **1280×720**, Vortek, WineD3D para Direct3D, VirGL para OpenGL, Box64 Performance, VSync desligado e limite de 30 FPS. Alternativas DXVK/VirGL e WineD3D/Gladio foram descartadas por corrupção gráfica ou desempenho insuficiente.

**Ajustes do Android:** não foram aplicados overclock, root, mudanças nos limites térmicos, perfis globais de energia nem novos ajustes de memória. A opção Game Booster no Game Hub/Game Plugins pôde ser ativada, mas não acessada no dispositivo; não houve ganho mensurado. As limitações de FPS do BOTW não foram resolvidas por ajustes gerais do host. Consulte [Benchmarks](benchmarks.pt.md).

**Teste excluído:** o `peiikai/LASRecomp` oficial Beta 6.1 para Link's Awakening encerrou no Android 12 durante `LASRecompActivity.unpackBuilder`, com `java.lang.NoSuchMethodError: InputStream.readAllBytes()`. Um driver personalizado soulexit PanVK funcionava em uma build de teste anterior, mas não foi a causa dessa exceção Java de inicialização. Não foi validado um APK substituto compatível para a seleção final de quatro jogos.

**Créditos de terceiros:** jogos e camadas de compatibilidade não são desenvolvidos pelo Linudex: Stardew Valley / ConcernedApe, Cinderbox, Untitled Goose Game / House House e o port Android de Dalmac, Lovers in a Dangerous Spacetime / Asteroid Base, [Winlator](https://github.com/brunodev85/winlator), The Legend of Zelda: Breath of the Wild / Nintendo e BOTWRecompAndroid. LASRecomp e seus colaboradores recebem crédito pelo teste separado de compatibilidade malsucedido. O repositório não distribui binários dos jogos, dados proprietários nem arte de terceiros.

## 19. Storage Integration — v0.7.0

### Host e microSD

O Galaxy S10+ com Android 12 e a permissão de acesso a todos os arquivos já concedida ao Termux expôs um microSD de 128 GB em `/storage/F0E9-334E`. Em 28/11/2026, `df -h` mostrou 117 GiB disponíveis no cartão (2,5 MiB usados) e 31 GiB livres no volume interno de 110 GiB. A listagem de `/storage` falhou, mas a listagem direta do volume e a criação/exclusão de arquivo de teste funcionaram. O diretório privado do Termux no cartão não existia e não foi necessário. Essas permissões são específicas da configuração testada.

No Termux, teste primeiro o caminho real com `ls -la /storage/F0E9-334E/` e depois o bind em sessão separada:

```bash
proot-distro login linudex --user linudex --bind /storage/F0E9-334E:/mnt/linudex-sd
```

No Debian, verifique `ls -la /mnt/linudex-sd/` e crie/exclua um arquivo temporário com `teste=$(mktemp /mnt/linudex-sd/.linudex-test.XXXXXX) && rm -- "$teste"`. Saia da sessão de teste. O script testado utilizou bind condicional com caminho fixo; a variante do repositório usa `LINUDEX_SDCARD_PATH` (não testada separadamente no aparelho). Defina o caminho real no ambiente de inicialização, inclusive nos lançadores automáticos, se utilizados:

```bash
LINUDEX_SDCARD_PATH=/storage/F0E9-334E bash ~/start-linudex.sh
```

Na sessão principal do Debian crie uma vez `ln -sT /mnt/linudex-sd ~/SDStorage`. O link existente `~/AndroidStorage -> /storage/emulated/0` foi preservado. Não altere permissões para tornar gravável o ponto de montagem sem bind; confira acesso e capacidade com `ls -la ~/SDStorage/` e `df -h ~/SDStorage`. Mantenha o cartão conectado durante operações de arquivos.

### Diretórios pessoais

Mantenha `~/.config/user-dirs.dirs` intacto. Os diretórios originais foram copiados, comparados byte a byte e preservados em backup antes da substituição por links simbólicos:

| Pasta pessoal Debian | AndroidStorage |
| --- | --- |
| Downloads | Download |
| Documents | Documents |
| Pictures | Pictures |
| Music | Music |
| Videos | Movies |

Desktop, Templates, Public, Games, dados privados de aplicativos e prefixos Wine não foram migrados. Feche aplicativos que utilizem as pastas. Para cada par, confira a existência dos diretórios, se a origem contém somente arquivos comuns e diretórios, e se o destino permite escrita. Utilize `cp -rn "$origem/." "$destino/"` e compare cada arquivo de origem com o correspondente no destino usando `cmp`; interrompa se houver conflitos ou erros. Preserve e verifique também diretórios vazios. Só após verificar todas as cópias, mova os diretórios originais para um backup único em `~/.linudex/storage-backup-v0.7.0.XXXXXX` (criado com mktemp -d) e utilize `ln -sT "$destino" "$origem"` para cada link. Se a criação falhar, restaure o diretório original imediatamente. Preserve os backups até confirmar a migração. Para reversão, preserve primeiro os arquivos novos compartilhados, remova somente os links simbólicos verificados (nunca exclua recursivamente o destino) e mova os diretórios originais de volta. Não remova arquivos Android durante a reversão.

### Thunar e validações

Thunar 4.20.2, Tumbler 4.20.0 e GVFS 1.57.2 já estavam instalados; ImageMagick foi instalado. O thumbnailer e seu registro são descritos em [Scripts](../scripts/README.pt.md) e [Configurações](../configs/README.pt.md). Os PNGs locais são fornecidos pelo usuário, não distribuídos. Adicione os dois links de armazenamento como atalhos laterais; os ícones personalizados permaneceram visíveis no ambiente testado.

Validações reportadas como aprovadas em 28/11: reinicialização completa do celular, inicialização normal do desktop, persistência de atalhos e ícones, leitura/escrita/exclusão nos dois armazenamentos e cinco pastas pessoais, visibilidade bidirecional de arquivo de teste em Downloads, downloads via Chromium e Samsung Internet, salvamento no LibreOffice, capturas XFCE, cópia/exclusão no microSD e lançadores de jogos. Uma cópia temporária do script de inicialização com caminho de cartão inexistente simulou sua ausência: XFCE e pastas internas continuaram disponíveis, sem gravar no ponto vazio. Remoção física durante sessão e compatibilidade universal não foram testadas. O armazenamento compartilhado não preserva toda a semântica Linux; mantenha scripts executáveis, binários, links e estado privado de aplicativos no Debian.

## 20. Desktop Experience & Lifecycle Integration — v0.8.0

### Sessão gráfica e QuickMenu

No XFCE, configure uma única área de trabalho e desative a troca por scroll em `/general/scroll_workspaces` no canal `xfwm4`. Preserve o encaixe de janelas. No Termux:X11, habilite **Intercept system shortcuts** e mantenha as preferências de scancodes e captura DeX existentes; Alt+Tab foi validado dentro do XFCE. Esc físico continua interceptado pelo DeX no aparelho testado.

O QuickMenu agora é um serviço GTK3 na sessão D-Bus (`org.linudex.QuickMenu`), iniciado pelo arquivo `linudex-quickmenu.desktop` em `~/.config/autostart/`. O lançador solicita o método Show e recorre à versão legacy se a chamada falhar. O CSS, o Genmon e os três atalhos existentes permanecem.

### Inicialização e encerramento

Instale `util-linux` no Termux para disponibilizar `flock`. Copie os scripts do host para o HOME do Termux e os auxiliares Debian para `~/.local/bin/`, com permissão de execução, conforme [Scripts](../scripts/README.pt.md). Em Termux:Boot, configure bateria irrestrita e abra o aplicativo uma vez. Instale `20-start-linudex` em `~/.termux/boot/`. A espera após `sys.boot_completed=1` é de cinco segundos; três segundos foram insuficientes nos testes.

O controlador mantém um bloqueio exclusivo durante inicialização, sessão e reinicialização. PulseAudio, Termux:X11, monitor Android, VirGL/ANGLE e o bind opcional do microSD são gerenciados pelo script de sessão. O caminho do cartão permanece configurável por `LINUDEX_SDCARD_PATH`. A aceleração continua opcional por aplicativo: `linudex-gpu <aplicativo>`. O servidor inicia automaticamente, mas sua indisponibilidade não impede o desktop.

### Integração Android e menu de energia

O script `linudex-go-dex` abre o launcher HOME da Samsung, sem enviar ACTION_STOP ao Termux:X11. No aparelho testado, isso preservou a maximização ao voltar ao XFCE. O tema claro do Android aproxima a barra de título do DeX da aparência do desktop. Aplicativos Android continuam executando fora do Debian.

Instale `python3-gi`, `gir1.2-gtk-3.0`, `python3-cairo`, `python3-gi-cairo` e `libglib2.0-bin`. No Whisker Menu, abra Propriedades → Comandos, configure Sair... como `/home/linudex/.local/bin/linudex-power-menu` e oculte o botão Bloquear tela. O menu em português usa fontes maiores e escurecimento de 35% com compositor ativo; sem compositor, apresenta uma janela normal. Reiniciar e Desligar controlam apenas a sessão Linux. Salve os trabalhos antes de executar essas ações.

### Splash Screen

O controlador `linudex-desktop-start` inicia a splash em paralelo e usa exec para preservar o processo principal XFCE. A interface GTK3 utiliza a logo `~/share/icons/linudex/lx.png`, spinner e fundo escuro. O tempo mínimo aprovado é 11 segundos, seguido da verificação do gerenciador de janelas, painel e xfdesktop; a espera máxima é 20 segundos, seguida de fade-out de 800 ms quando o compositor está disponível. Sem compositor, encerra sem animação. Teste com `linudex-splash --preview`; o log fica em `$XDG_RUNTIME_DIR/linudex-splash.log`. A splash não é uma tela de autenticação.

### Limitações

O APK de lançamento próprio, o bloqueio personalizado e wallpapers rotativos foram adiados. O bloqueio nativo XFCE apresentou falha PAM sem sudo; não foram alteradas permissões ou configurações PAM. Os atalhos personalizados e os menus de energia Android testados não funcionaram no monitor DeX. Não há desligamento físico integrado. Veja [Troubleshooting](troubleshooting/troubleshooting-v0.8.0.pt.md).

## Lock Screen & Authentication — v0.8.1

Instale os módulos e scripts atualizados conforme [Scripts](../scripts/README.pt.md). Pillow é a dependência adicional (`python3-pil`); GTK3, Cairo e GdkPixbuf já são utilizados no desktop. Desative o autostart do XFCE Screensaver, se presente. Não são necessárias alterações no PAM, sudoers ou credencial Android.

Antes de substituir o iniciador do desktop, configure e teste a senha independente:

```bash
python3 ~/.local/lib/linudex/lock_auth.py --setup
python3 ~/.local/lib/linudex/lock_auth.py --test
timeout -k 5s 190s linudex-lockscreen --test-lock
```

Se já existir credencial, ignore o setup. Use uma senha distinta de pelo menos seis caracteres (recomenda-se uma senha única mais longa). O JSON possui modo 600 e nunca deve ser publicado. `--change` exige a senha atual. `--reset` substitui a credencial e destina-se ao login de recuperação pelo Termux nativo, sem DISPLAY/WAYLAND_DISPLAY.

Coloque fotografias com licença adequada em `~/share/wallpapers/lockscreen/`; mantenha `lx-wpp.png` na pasta superior. Coleção vazia usa o padrão; uma imagem selecionada ilegível utiliza o padrão ou fundo sólido. A última seleção é armazenada em cache para evitar repetições consecutivas quando possível. Os originais não são modificados.

Após validar o bloqueio independente, instale o menu de energia, splash e iniciador atualizados. Bloqueie manualmente pelo Power Menu ou Super+L (Ctrl+Alt+L como alternativa). Clique ou pressione uma tecla para autenticar; Tab retorna ao relógio. Esc é interceptado pelo DeX no ambiente testado. A autenticação correta preserva aplicativos abertos no bloqueio manual.

A autenticação inicial é habilitada por padrão após instalar o iniciador atualizado. Se precisar recuperar, salve o trabalho se possível, encerre o LinuDex pelo Termux nativo, entre na distro e crie o marcador:
```bash
# Termux nativo
~/stop-linudex.sh
proot-distro login linudex --user linudex
# Dentro do Debian sem DISPLAY
touch ~/.config/linudex/disable-startup-lock
# Redefinição opcional da senha:
python3 ~/.local/lib/linudex/lock_auth.py --reset
exit
# Termux nativo
~/start-linudex.sh
```

Remova o marcador dentro do Debian após a recuperação para reativar a autenticação inicial. Consulte `/tmp/runtime-linudex/linudex-splash.log` para diagnóstico da transição. Se a credencial estiver ausente, configure-a com --setup antes de reativar. O bloqueio é limitado à interação cotidiana com a sessão X11; o bloqueio nativo Android continua necessário. Consulte [Problemas da v0.8.1](troubleshooting/troubleshooting-v0.8.1.pt.md).

## 22. System Reliability & Recovery — v0.9.0

### Centralização de logs de eventos

O seletor no Termux nativo lê `~/.linudex/sdcard.path` ou a variável `LINUDEX_SDCARD_PATH` quando não vazia. Cria e testa o destino escrevendo e excluindo um arquivo temporário. Os logs priorizam `<microSD>/LinuDex/logs/`, com fallback para `~/.linudex/logs/`. O seletor também prepara o diretório de backups; esta seção não comprova validação de backup ou restauração.

Instale os utilitários de armazenamento e logs antes de atualizar os controladores de boot e sessão; consulte [Scripts](../scripts/README.pt.md) e [Configurações](../configs/README.pt.md). A espera de boot permanece em cinco segundos após a conclusão do boot Android. Eventos de boot ficam em `boot.log`; ciclo de vida, solicitações duplicadas, inicialização e cleanup ficam em `session.log`. Cada linha estruturada contém horário local, INFO/WARN/ERROR, categoria e mensagem.

```bash
# Termux nativo
LOG_DIR=$(~/.linudex/bin/linudex-storage.sh logs)
tail -n 40 "$LOG_DIR/session.log"
cat "$LOG_DIR/boot.log"
# Se o cartão estava ausente ou a escrita falhou:
ls -l ~/.linudex/logs/
```

A rotação ocorre antes da escrita quando o arquivo atinge 2 MiB, mantendo .1 até .3. O limiar não é um limite rígido. Os bloqueios ficam no Termux; falha de escrita estruturada não interrompe os scripts de sessão integrados. O boot preserva `~/linudex-boot.log` sem rotação para saída bruta do controlador e fallback; uma falha ao abrir esse redirecionamento bruto ainda pode impedir o boot. VirGL, monitor, PulseAudio, X11 e splash mantêm os destinos anteriores. A preparação de logs brutos existe, mas não está integrada nesses serviços. A remoção física durante escritas não foi validada; não há migração automática do histórico. Não registre credenciais.

Em 29/11/2026, o usuário relatou aprovação da seleção do armazenamento, ausência simulada, rotação, severidade, escritas concorrentes, preparação de log bruto, execução manual do boot, início normal, bloqueio de duplicidade, reinício e encerramento. O teste de cold boot completo do Android foi posteriormente aprovado. Consulte [Problemas](troubleshooting/troubleshooting-v0.9.0.pt.md).

### Backup criptografado de configurações e restauração seletiva

Instale o utilitário conforme [Scripts](../scripts/README.pt.md). Encerre o LinuDex e todas as demais sessões Debian antes de executar `linudex-backup` no Termux nativo. O lock rejeita sessões desktop ativas. Informe e confirme uma senha. O script arquiva caminhos selecionados existentes, comprime com Gzip, criptografa com GPG AES-256 e verifica descriptografia, Gzip/TAR e SHA-256 antes de mover os pares correspondentes e checksums para `~/.linudex/backups/termux/` e `~/.linudex/backups/debian/`. O microSD não recebe o conteúdo do backup; eventos de recuperação utilizam o logger existente. Consulte [Configurações](../configs/README.pt.md) para a seleção. A credencial do bloqueio está no arquivo criptografado, mas o marcador de bypass inicial é excluído. Não há backup integral da distro, instalação de pacotes, documentos pessoais, jogos ou coleção particular de wallpapers.

#### Teste de restauração não destrutivo

Execute no Termux nativo com LinuDex encerrado, apenas com arquivos confiáveis criados pelo utilitário. Seleciona o backup Termux mais recente e exige timestamp Debian correspondente; se for um backup manual sem par, selecione explicitamente o par correto. Extrai ambos em diretórios temporários privados, compara dois scripts representativos e remove os dados temporários na saída. A comparação pressupõe que os originais não mudaram após o backup.

```bash
(
    set -euo pipefail
    umask 077
    BASE="$HOME/.linudex"
    flock -n 9 || exit 1
    shopt -s nullglob
    FILES=("$BASE"/backups/termux/termux-*.tar.gz.gpg)
    [ "${#FILES[@]}" -gt 0 ]
    TERMUX_FILE="${FILES[-1]}"
    DATE=$(basename "$TERMUX_FILE")
    DATE="${DATE#termux-}"
    DATE="${DATE%.tar.gz.gpg}"
    DEBIAN_FILE="$BASE/backups/debian/debian-config-$DATE.tar.gz.gpg"
    [ -f "$DEBIAN_FILE" ]
    STAGING=$(mktemp -d "$BASE/.restore-test-XXXXXX")
    trap 'unset PASSWORD; rm -rf -- "$STAGING"' EXIT
    mkdir -p "$STAGING/termux" "$STAGING/debian"
    read -r -s -p "Backup password: " PASSWORD
    echo
    restore_test() {
        local file="$1" destination="$2"
        (cd "$(dirname "$file")"; sha256sum -c "$(basename "$file").sha256")
        gpg --batch --pinentry-mode loopback --passphrase-fd 3 \
            --no-symkey-cache --decrypt "$file" 3<<< "$PASSWORD" |
            gzip -dc |
            tar --ignore-zeros --no-same-owner -xf - -C "$destination"
    }
    restore_test "$TERMUX_FILE" "$STAGING/termux"
    restore_test "$DEBIAN_FILE" "$STAGING/debian"
    unset PASSWORD
    cmp "$HOME/start-linudex.sh" "$STAGING/termux/start-linudex.sh"
    proot-distro login linudex --user linudex -- /bin/bash -c \
        'cat "$HOME/.local/bin/linudex-desktop-start"' > "$STAGING/debian-original"
    cmp "$STAGING/debian-original" "$STAGING/debian/.local/bin/linudex-desktop-start"
    echo "Restoration test: OK"
) 9>"$HOME/.linudex/run/session.lock"
```

#### Recuperação seletiva manual

Use as mesmas etapas de checksum e descriptografia/extração em um diretório privado de staging mantido para inspeção (omita a limpeza automática apenas nessa recuperação deliberada). Confira os caminhos do arquivo e revise os arquivos extraídos antes de copiar. Mantenha LinuDex e demais sessões Debian encerrados. Guarde versões atuais separadamente; restaure somente arquivos escolhidos individualmente no home correspondente do Termux nativo ou do usuário Debian, sem sobrepor todo o arquivo a uma instalação em execução. Transfira arquivos Debian por staging privado explicitamente acessível ao PRoot e copie como o usuário Debian, preservando permissões executáveis necessárias. Não siga links simbólicos arquivados nem sobrescreva credenciais, scripts de inicialização ou autostart sem inspeção. Recrie links dos comandos e verifique sintaxe conforme Scripts. Reative a autenticação inicial somente após conferir a credencial restaurada. Exclua os dados descriptografados após a inspeção. Trata-se de orientação manual, não restauração real ou em instalação nova validada.

Guarde cópias criptografadas e checksums em mídia confiável separada e a senha à parte. Cópias internas não protegem contra perda do aparelho. O backup integral PRoot foi rejeitado após falhas de integridade; veja [Problemas](troubleshooting/troubleshooting-v0.9.0.pt.md).

### Diagnóstico do sistema

Instale e execute `linudex-diagnostics` no Termux nativo (veja [Scripts](../scripts/README.pt.md)). O relatório somente leitura lista PulseAudio, Termux:X11, VirGL + ANGLE, Android Monitor e sessão XFCE; acessibilidade do cartão; executabilidade dos scripts centrais; dependências de backup e processo experimental de backup integral PRoot; RAM/swap e espaço em disco. STOPPED é normal com desktop inativo. Repita em outra sessão Termux com XFCE ativo. A variável inválida `LINUDEX_SDCARD_PATH=/storage/0000-0000` simula ausência do cartão. Presença de processos não é teste de saúde; acessibilidade não comprova confiabilidade nem escrita. A linha Debian Backup não detecta `linudex-backup`. Os testes relatados de sessão ativa e cold boot foram aprovados em 29/11/2026.

## Streaming Android nativo — v1.0.0

O feedback de uso cotidiano identificou problemas de reprodução e navegação nos WebApps do Chromium. YouTube e Netflix passam a utilizar os aplicativos Android oficiais no DeX, acionados pelo XFCE via TermuxAm. Instale os aplicativos nativos, instale os dois auxiliares Debian conforme [Scripts](../scripts/README.pt.md) e atualize as entradas existentes conforme [Configurações](../configs/README.pt.md). Os testes de aceitação nativos passaram; o feedback da usuária permanece pendente. Não foi introduzido Android Window Proxy nem mudanças gráficas globais. Consulte [Problemas da v1.0.0](troubleshooting/troubleshooting-v1.0.0.pt.md) para os diagnósticos malsucedidos do Chromium e testes intermediários do Samsung Internet.
