# Scripts do Linudex

[English](README.md)

Este diretório contém scripts auxiliares usados para reproduzir e operar a pilha de software do Linudex.

A partir da v0.2.0, os scripts cobrem não apenas a instalação inicial do Debian, mas também o ambiente desktop, áudio, aplicativos essenciais, inicialização automática pelo Android e atalhos manuais de controle.

Os scripts são separados de acordo com o ambiente em que devem ser executados. **Não execute todos os scripts a partir do mesmo shell.**

## Estrutura

```text
scripts/
├── README.md
├── README.pt.md
├── android/
│   └── android12-phantom-process.ps1
├── termux/
│   ├── setup-termux.sh
│   ├── install-debian.sh
│   ├── start-linudex.sh
│   ├── stop-linudex.sh
│   ├── boot/
│   │   └── 20-start-linudex
│   └── widget/
│       ├── Start-Linudex
│       └── Stop-Linudex
└── debian/
    ├── setup-debian.sh
    ├── install-desktop.sh
    └── install-apps.sh
```

## Mapa de execução

| Script                                  | Executar em                | Finalidade                                                                                   | Status     |
| --------------------------------------- | -------------------------- | -------------------------------------------------------------------------------------------- | ---------- |
| `termux/setup-termux.sh`                | Termux                     | Instala os pacotes necessários no Termux, incluindo PRoot-Distro, PulseAudio e Termux:X11.   | Pendente   |
| `termux/install-debian.sh`              | Termux                     | Instala Debian 13 ARM64 através do PRoot-Distro usando o nome local.                         | Pendente   |
| `debian/setup-debian.sh`                | Debian como root           | Atualiza o Debian, instala ferramentas básicas, cria o usuário `linudex` e configura `sudo`. | Pendente   |
| `debian/install-desktop.sh`             | Debian                     | Instala XFCE, suporte D-Bus/X11 e componentes necessários à sessão gráfica e ao áudio.       | Pendente   |
| `debian/install-apps.sh`                | Debian                     | Instala os aplicativos essenciais usados no ambiente Daily Driver da v0.2.0.                 | Pendente   |
| `termux/start-linudex.sh`               | Termux                     | Inicia PulseAudio, Termux:X11, Debian e a sessão XFCE.                                       | Pendente   |
| `termux/stop-linudex.sh`                | Termux                     | Encerra XFCE, Termux:X11 e PulseAudio.                                                       | Pendente   |
| `termux/boot/20-start-linudex`          | Termux:Boot                | Aguarda a inicialização do Android e executa automaticamente o Linudex.                      | Disponível |
| `termux/widget/Start-Linudex`           | Termux:Widget              | Permite iniciar o Linudex manualmente através de um atalho do Android/DeX.                   | Disponível |
| `termux/widget/Stop-Linudex`            | Termux:Widget              | Permite encerrar o Linudex manualmente através de um atalho do Android/DeX.                  | Disponível |
| `android/android12-phantom-process.ps1` | Windows PowerShell com ADB | Aplica o workaround para o Phantom Process Killer do Android 12.                             | Pendente   |

## Ordem recomendada de instalação

### 1. Preparar o Termux

No Termux:

```bash
chmod +x scripts/termux/*.sh
./scripts/termux/setup-termux.sh
```

O APK Android do Termux:X11 é um componente separado e ainda precisa ser instalado manualmente.

Se o Termux foi instalado pelo F-Droid, utilize a variante do APK Termux:X11 sem `sharedUid`.

Termux, Termux:X11, Termux:Boot e Termux:Widget devem utilizar fontes de instalação compatíveis entre si.

### 2. Instalar o Debian

No Termux:

```bash
./scripts/termux/install-debian.sh
```

Depois entre no Debian como root:

```bash
proot-distro login linudex
```

### 3. Configurar o Debian

Dentro do Debian, como root:

```bash
chmod +x /caminho/para/setup-debian.sh
/caminho/para/setup-debian.sh
```

O script:

- atualiza os pacotes do Debian;
- instala ferramentas básicas;
- cria o usuário `linudex`;
- adiciona o usuário ao grupo `sudo`;
- cria uma regra explícita em `/etc/sudoers.d/linudex`.

A regra explícita de `sudo` é necessária porque sessões PRoot podem não carregar os grupos suplementares do usuário da mesma maneira que uma instalação Linux convencional.

### 4. Instalar o desktop

Dentro do Debian:

```bash
/caminho/para/install-desktop.sh
```

Este script instala a base gráfica utilizada pelo Linudex:

```text
XFCE
D-Bus X11
PulseAudio utilities
PulseAudio Volume Control
```

### 5. Instalar os aplicativos essenciais

Ainda dentro do Debian:

```bash
/caminho/para/install-apps.sh
```

A v0.2.0 utiliza um conjunto enxuto de aplicativos para uso cotidiano:

```text
Firefox ESR
LibreOffice Writer
LibreOffice Calc
LibreOffice Impress
Evince
VLC
Ristretto
Mousepad
Galculator
Xarchiver
```

Também são instalados utilitários de compactação, integração com o Thunar, idioma pt-BR, correção ortográfica e fontes com maior compatibilidade com documentos do Microsoft Office.

## Phantom Process Killer — Android 12

O Linudex executa diversos processos filhos. O Android 12 pode encerrar essa árvore de processos através do Phantom Process Killer, causando:

```text
[Process completed (signal 9) - press Enter]
```

Com ADB configurado em um computador Windows:

```powershell
.\android12-phantom-process.ps1
```

O script aumenta o limite de processos phantom utilizado durante os testes do Linudex.

## Iniciar o Linudex manualmente

No Termux:

```bash
./scripts/termux/start-linudex.sh
```

O script:

1. encerra instâncias antigas do PulseAudio;
2. inicia a ponte de áudio;
3. remove instâncias residuais do Termux:X11;
4. inicia o servidor X11;
5. abre a Activity Android do Termux:X11;
6. entra no Debian como o usuário `linudex`;
7. inicia a sessão XFCE.

O script também executa uma rotina de limpeza quando a sessão termina.

## Encerrar o Linudex

Em uma sessão do Termux:

```bash
./scripts/termux/stop-linudex.sh
```

O script encerra:

```text
XFCE
Termux:X11
PulseAudio
```

## Inicialização automática com Termux:Boot

O arquivo:

```text
termux/boot/20-start-linudex
```

deve ser instalado em:

```text
~/.termux/boot/20-start-linudex
```

Exemplo:

```bash
mkdir -p ~/.termux/boot

cp scripts/termux/boot/20-start-linudex \
   ~/.termux/boot/20-start-linudex

chmod +x ~/.termux/boot/20-start-linudex
```

O Termux:Boot deve ser aberto manualmente pelo menos uma vez após a instalação.

Durante a inicialização, o script:

```text
Android boot
    ↓
período de estabilização
    ↓
start-linudex.sh
```

Um log do processo é armazenado em:

```text
~/linudex-boot.log
```

Para visualizar:

```bash
cat ~/linudex-boot.log
```

### Abertura automática do Termux:X11

O `start-linudex.sh` utiliza o Activity Manager do Android para abrir automaticamente a interface do Termux:X11.

Em alguns dispositivos pode ser necessário permitir ao Termux:

```text
Configurações
→ Aplicativos
→ Acesso especial
→ Aparecer sobre outros apps
→ Termux
```

Sem essa permissão, o Android pode bloquear a abertura da Activity do Termux:X11 quando o Linudex é iniciado em segundo plano pelo Termux:Boot.

## Controle pelo Termux:Widget

Os arquivos:

```text
termux/widget/Start-Linudex
termux/widget/Stop-Linudex
```

devem ser copiados para:

```text
~/.shortcuts/
```

Exemplo:

```bash
mkdir -p ~/.shortcuts

cp scripts/termux/widget/Start-Linudex ~/.shortcuts/
cp scripts/termux/widget/Stop-Linudex ~/.shortcuts/

chmod 700 ~/.shortcuts/Start-Linudex
chmod 700 ~/.shortcuts/Stop-Linudex
```

Depois disso, o Termux:Widget pode ser adicionado ao Android ou Samsung DeX para permitir controle manual do ambiente sem digitar comandos.

## Variáveis de configuração

Os scripts aceitam algumas variáveis de ambiente opcionais:

```bash
LINUDEX_DISTRO_NAME=linudex
LINUDEX_USER=linudex
LINUDEX_DISPLAY=:1
LINUDEX_DEBIAN_IMAGE=debian:13
LINUDEX_PULSE_SERVER=tcp:127.0.0.1
```

Os valores padrão reproduzem o ambiente oficial utilizado no desenvolvimento da v0.2.0.

## Segurança e escopo

- Nenhuma senha é armazenada no repositório.
- Os scripts não fazem root no Android.
- O Debian é executado através do PRoot-Distro.
- O usuário `root` dentro do PRoot não possui privilégios root reais sobre o Android.
- O servidor PulseAudio aceita conexões apenas pelo endereço local utilizado pelo Linudex.
- O workaround do Phantom Process Killer modifica uma configuração do Android através de ADB.
- Scripts destinados ao Android 12 não devem ser aplicados automaticamente em outras versões sem validação.
- Revise os scripts antes de executá-los em outro aparelho ou ambiente.

## Escopo da v0.2.0

A v0.2.0 expande a automação de scripts da v0.1.0 com:

- áudio através do PulseAudio;
- ambiente Daily Driver;
- aplicativos essenciais;
- inicialização automática;
- integração com Termux:Boot;
- integração com Termux:Widget;
- abertura automática do Termux:X11;
- gerenciamento mais completo de processos durante start/stop.

Configurações visuais do XFCE e preferências específicas do Termux:X11 são mantidas separadamente no diretório `configs/`.

## Scripts experimentais de compatibilidade — v0.3.0

Os scripts auxiliares abaixo foram utilizados durante o desenvolvimento, mas **ainda não foram publicados** neste repositório. Eles precisam ser exportados do aparelho de testes, revisados e versionados antes que as instruções possam ser consideradas um procedimento de instalação reproduzível.

| Script               | Executar em | Finalidade                                                                 | Status                 |
| -------------------- | ----------- | -------------------------------------------------------------------------- | ---------------------- |
| `start-linux-gpu.sh` | Termux      | Selecionar o perfil Linux OpenGL do VirGL/ANGLE                            | Pendente de publicação |
| `start-wine-gpu.sh`  | Termux      | Selecionar o perfil Direct3D do VirGL/ANGLE                                | Pendente de publicação |
| `run-x86_64.sh`      | Debian      | Executar programas Linux x86-64 com o Box64 compilado manualmente          | Pendente de publicação |
| `stop-xow64-wine.sh` | Debian      | Encerrar processos Wine do prefixo ativo sem desligar XFCE/X11             | Pendente de publicação |
| `depotdownloader.sh` | Debian      | Iniciar o DepotDownloader ARM64 com a variável de ambiente .NET necessária | Pendente de publicação |
| `xow64`              | Debian      | Executar programas Windows x86-64 no ambiente Wine configurado             | Pendente de publicação |

Os nomes correspondem a arquivos locais dos diretórios pessoais e não significam que esses scripts já existam em `scripts/` no repositório. Quando um script for publicado, atualize seu status e inclua o caminho correspondente. Não adicione links para arquivos inexistentes.

A configuração funcional do Wine usa Box64 0.3.4, Wine 9.18-staging e WineD3D 9.2. As builds experimentais do Box64 utilizadas na investigação de consumo da Steam não são necessárias para a configuração validada.

**Segurança:** o comando experimental `~/xow64 q` pode encerrar processos não relacionados do desktop e não deve ser documentado como encerramento seguro. Utilize `~/stop-xow64-wine.sh` somente depois que sua implementação testada for revisada e publicada.

Consulte [Configuração de software](../docs/software.pt.md) e [Arquitetura](../docs/architecture.pt.md) para detalhes.

## Integração de interface e monitor — v0.5.0

A v0.5.0 adiciona dois scripts do lado **Termux** (`android-monitor.sh` e `android-monitor-control.sh`) e três auxiliares do lado **Debian** (`linudex-status`, `linudex-desktop-button` e `linudex-toggle-desktop`). O monitor consulta `Termux:API` no Android e publica JSON em `$HOME/.linudex/status`; o Debian consulta esses arquivos e mostra dados via Genmon. Consulte [Arquitetura](../docs/architecture.pt.md) e [Software](../docs/software.pt.md).

| Local                         | Componente                   | Função                                               |
| ----------------------------- | ---------------------------- | ---------------------------------------------------- |
| Termux: `$HOME/.linudex/bin/` | `android-monitor.sh`         | Consulta bateria e Wi-Fi e grava JSON periodicamente |
| Termux: `$HOME/.linudex/bin/` | `android-monitor-control.sh` | Controla start/stop/status e PID do monitor          |
| Debian: `~/.local/bin/`       | `linudex-status`             | Traduz JSONs para tags do Genmon                     |
| Debian: `~/.local/bin/`       | `linudex-desktop-button`     | Define o botão de painel com ação de clique          |
| Debian: `~/.local/bin/`       | `linudex-toggle-desktop`     | Alterna visibilidade do desktop com X11/`wmctrl`     |
| Debian: `/usr/local/bin/`     | `chromium-gpu`               | Wrapper experimental de execução do Chromium         |

Os scripts Start/Stop locais já controlavam o monitor nos testes. A sessão Debian deve receber `LANG=pt_BR.UTF-8`; o Termux deve ter `termux-api` e o aplicativo Android Termux:API. O monitor e o serviço PulseAudio são recursos distintos: o primeiro é controlado pelos scripts Start/Stop, e o segundo continua sendo uma ponte TCP em loopback.

**Segurança:** não publicar o wrapper Chromium como opção de navegação segura; `--no-sandbox` remove o isolamento de processos do navegador. A geração e aplicação de arquivos de configuração do XFCE pertencem ao diretório [`configs/`](../configs/README.pt.md), não a este README.

## Auxiliares de usabilidade — v0.5.1

Os novos auxiliares foram validados no **Debian** em `~/.local/bin/`; a publicação de seus arquivos-fonte no repositório deve preceder a tag da v0.5.1.

| Arquivo                       | Função                                                                                               |
| ----------------------------- | ---------------------------------------------------------------------------------------------------- |
| `linudex-android-settings`    | Abre as telas Wi-Fi e Bluetooth pelo TermuxAm, sem usar `/system/bin/am`                             |
| `linudex-wifi-click`          | Acrescenta `<iconclick>` à saída de `linudex-status wifi`                                            |
| `linudex-quickmenu-indicator` | Emite ícone SVG e comando de clique para o Genmon da seta                                            |
| `linudex-quickmenu`           | Abre menu GTK sob demanda: Bluetooth, Photo Gallery (`gthumb`) e Settings (`xfce4-settings-manager`) |

O TermuxAm encontra-se em `/data/data/com.termux/files/usr/bin/am`; as ações utilizadas são `android.settings.WIFI_SETTINGS` e `android.settings.BLUETOOTH_SETTINGS`. Não foi necessário executar um daemon adicional. No Debian, `linudex-quickmenu` depende de `python3-gi` e `gir1.2-gtk-3.0`, além do `gthumb` para a galeria. Todos os textos e mensagens do QuickMenu final estão em inglês. Não confundir esses utilitários com os scripts de inicialização do Linudex, que permaneceram inalterados.

O LinuDex Search é um plugin compilado do XFCE, não um script de inicialização. Sua compilação requer `build-essential`, `pkg-config`, `libgtk-3-dev`, `libxfce4panel-2.0-dev` e `libxfce4ui-2-dev`. O código-fonte deverá ser publicado com o plugin antes da release; consultar [Software](../docs/software.pt.md) para o estado validado.

## Lançador Android do Samsung Internet — v0.5.2

O auxiliar `linudex-samsung-browser`, instalado em `~/.local/bin/` no Debian, utiliza o TermuxAm em `/data/data/com.termux/files/usr/bin/am` para abrir o pacote Android `com.sec.android.app.sbrowser`. O script aciona o **aplicativo Android**, e não um processo Debian/X11. Pode ser executado pelo menu XFCE ou fixado no Docklike; ao acioná-lo novamente, o Samsung Internet volta à frente no DeX testado.

```bash
install -Dm755 scripts/debian/linudex-samsung-browser "$HOME/.local/bin/linudex-samsung-browser"
"$HOME/.local/bin/linudex-samsung-browser"
```

O `.desktop` correspondente fica em `configs/`, pois se trata de uma configuração opcional da interface XFCE.

## Gráficos manuais e verificação da inicialização — v0.6.0

O `termux/start-linudex.sh` da v0.6.0 corrige as tentativas de abertura da atividade Android e aguarda o socket X11, removendo esperas fixas dessa etapa. A inicialização do PulseAudio e o comportamento de encerramento anteriores foram preservados.

Os novos utilitários opcionais reproduzem o caminho VirGL/ANGLE **manual** validado no Galaxy S10+ Mali-G76:

| Script | Ambiente | Função |
| --- | --- | --- |
| `termux/start-linux-gpu.sh` | Termux host | Iniciar `virgl_test_server_android --angle-gl` sob demanda e registrar `~/.linudex/logs/virgl.log` |
| `debian/linudex-gpu` | Debian guest | Aplicar `GALLIUM_DRIVER=virpipe` somente ao aplicativo solicitado |

Instale nos mesmos locais utilizados durante a validação no aparelho:

```bash
# Termux (a partir da raiz do repositório no host):
cp scripts/termux/start-linux-gpu.sh "$HOME/start-linux-gpu.sh"
chmod +x "$HOME/start-linux-gpu.sh"
bash "$HOME/start-linux-gpu.sh"

# Debian (de uma cópia do repositório acessível no Debian):
install -Dm755 scripts/debian/linudex-gpu "$HOME/.local/bin/linudex-gpu"
linudex-gpu glxgears -info
```

O `linudex-gpu` exige o servidor VirGL já ativo e o socket compartilhado `/tmp/.virgl_test`. Ele **não** inicia ou encerra o servidor automaticamente, não modifica o renderizador do XFCE nem configura o Mesa globalmente. Testes de desempenho em aplicativos reais foram adiados. O fluxo experimental `start-wine-gpu.sh` da v0.3.0 não foi substituído nem validado por esses scripts. Consulte [Benchmarks](../docs/benchmarks.pt.md).

## Auxiliares de lançamento dos jogos Android — v0.6.1

Os scripts abaixo foram **criados e testados localmente no Debian** em `~/.local/bin/`. Ainda não fazem parte do diretório `scripts/debian/` versionado. Não presumir que um clone novo os instale automaticamente. Utilizam o gerenciador de atividades Android do TermuxAm; diferentemente de `linudex-gpu` da v0.6.0, não alteram Mesa nem VirGL.

| Script local | Ação Android validada | Comportamento |
| --- | --- | --- |
| Lançador Cinderbox existente | Entrada **Stardew Valley** | Preservado na v0.6.1. Veja [LDX-004](#cinderbox-ldx-004) para a atualização. |
| `linudex-goose` | `com.dalmac.untitledgooseport/.UnityPlayerActivity` | Abre Untitled Goose Game diretamente |
| `linudex-botw` | `com.botwrecomp.android/com.botwrecompandroid.BOTWRecompAndroidActivity` | Abre BOTWRecompAndroid diretamente |
| `linudex-lovers` | `com.winlator/.MainActivity` | Abre a seção **Atalhos** previamente selecionada no Winlator; selecionar Lovers dentro do aplicativo |

Cada auxiliar novo testado contém o shebang Bash e uma chamada correspondente:

```bash
/data/data/com.termux/files/usr/bin/am start --user 0 -n PACOTE/ACTIVITY
```

Utilize o par correspondente da tabela no lugar do exemplo e marque o arquivo como executável com `chmod +x`. Intents `MAIN` implícitos somente com o pacote falharam no aparelho; os pares explícitos com `-n` funcionaram. Se uma atualização de APK alterar a Activity, verifique `adb shell dumpsys package <pacote>` no host e procure a entrada `MAIN` / `LAUNCHER`.

### Exemplo reutilizável de script de inicialização

Cada pessoa pode adaptar o script ao jogo Android instalado. No Debian, crie `~/.local/bin/linudex-meu-jogo` com este **modelo** (pacote e Activity são exemplos fictícios, não um jogo validado):

```bash
#!/usr/bin/env bash

PACKAGE="com.example.game"
ACTIVITY=".MainActivity"

/data/data/com.termux/files/usr/bin/am start --user 0 -n "$PACKAGE/$ACTIVITY"
```

Descubra o pacote instalado e a Activity inicial por ADB, no host Android ou em um computador conectado:

```bash
adb shell pm list packages -3
adb shell dumpsys package com.example.game
```

Procure a entrada `android.intent.action.MAIN` com `android.intent.category.LAUNCHER`. Substitua as duas variáveis pelo par real `pacote/Activity`; algumas Activities usam o nome de classe completo em vez da abreviação iniciada por ponto. Em seguida, execute `chmod +x ~/.local/bin/linudex-meu-jogo` e teste o arquivo **a partir do Debian** antes de criar a entrada XFCE. Esse método exige uma Activity acessível externamente; aplicativos como o Winlator podem expor apenas a interface principal, não o jogo Windows selecionado.

O exemplo genérico de `.desktop` está em [Configurações](../configs/README.pt.md).

Os arquivos desktop instalados localmente são `~/.local/share/applications/untitled-goose-game.desktop`, `zelda-botw.desktop` e `lovers.desktop`. O campo `Exec` chama os auxiliares locais; os ícones são escolhidos separadamente pelo editor do XFCE. Consulte [Configurações](../configs/README.pt.md). Nenhum lançador novo foi adicionado ao boot automático do Linudex.

## Armazenamento compartilhado e miniaturas de pastas — v0.7.0

No Termux nativo, identifique o volume microSD acessível (o aparelho testado utilizou `/storage/F0E9-334E`). Defina `LINUDEX_SDCARD_PATH` com seu caminho real antes de executar `start-linudex.sh`, inclusive no ambiente do lançador automático, se utilizado. Sem caminho configurado e acessível, a inicialização prossegue sem o bind opcional. O destino é `/mnt/linudex-sd`; no Debian, crie uma única vez `ln -sT /mnt/linudex-sd ~/SDStorage`. Não torne gravável o diretório subjacente quando estiver sem bind. O aparelho testado usou caminho fixo; a variável de ambiente é uma adaptação reutilizável do repositório, ainda não testada separadamente no aparelho.

O helper opcional `debian/linudex-folder-thumbnailer` deve ficar em `~/.local/bin/linudex-folder-thumbnailer`, com permissão de execução. Instale ImageMagick, forneça PNGs locais devidamente licenciados chamados `android-storage.png` e `sd-storage.png` em `~/.local/share/linudex/icons/` e registre o thumbnailer conforme [Configurações](../configs/README.pt.md). O helper seleciona imagens somente para os dois armazenamentos, sem alterar seu conteúdo. Nenhum ícone de terceiros é distribuído. Veja [Software](../docs/software.pt.md) para migração, validação e reversão.

## Ciclo de vida e experiência desktop — v0.8.0

| Script | Ambiente | Função |
| --- | --- | --- |
| `termux/start-linudex.sh` | Termux | Bloqueio exclusivo flock |
| `termux/linudex-session-loop.sh` | Termux | Controlador de reinicialização |
| `termux/start-linudex-session.sh` | Termux | Inicialização e cleanup centralizado |
| `termux/stop-linudex.sh` | Termux | Encerramento controlado |
| `termux/start-linux-gpu.sh` / `stop-linux-gpu.sh` | Termux | Servidor VirGL com PID gerenciado |
| `debian/linudex-quickmenu` / `linudex-quickmenu-service` / `linudex-quickmenu-legacy` | Debian | Lançador D-Bus, serviço e fallback |
| `debian/linudex-go-dex` | Debian | Retorna ao HOME Samsung |
| `debian/linudex-restart` / `linudex-shutdown` | Debian | Controle da sessão Linux |
| `debian/linudex-power-menu` | Debian | Menu GTK3 em português |
| `debian/linudex-desktop-start` / `linudex-splash` | Debian | Inicialização gráfica e splash |

No host, instale util-linux e os scripts de ciclo de vida no HOME:
```bash
for script in start-linudex.sh linudex-session-loop.sh start-linudex-session.sh stop-linudex.sh start-linux-gpu.sh stop-linux-gpu.sh; do
    install -m 755 "scripts/termux/$script" "$HOME/$script"
done
mkdir -p ~/.termux/boot
install -m 755 scripts/termux/boot/20-start-linudex ~/.termux/boot/20-start-linudex
```

No Debian, a partir de uma cópia acessível do repositório:
```bash
sudo apt install python3-gi gir1.2-gtk-3.0 python3-cairo python3-gi-cairo libglib2.0-bin x11-utils
mkdir -p ~/.local/bin ~/.config/autostart
for script in linudex-quickmenu linudex-quickmenu-service linudex-quickmenu-legacy linudex-go-dex linudex-restart linudex-shutdown linudex-power-menu linudex-desktop-start linudex-splash; do
    install -m 755 "scripts/debian/$script" "$HOME/.local/bin/$script"
done
install -m 644 configs/debian/autostart/linudex-quickmenu.desktop ~/.config/autostart/
```

Adapte o usuário no Exec do autostart se necessário. Preserve a logo LX no caminho ~/share/icons/linudex/lx.png, o CSS anterior do QuickMenu, o monitor Android e o bind opcional do cartão. Habilite o compositor XFWM para os efeitos visuais. Reinicie a sessão para ativar o serviço. Configure o Whisker conforme o guia de configurações. O servidor VirGL inicia automaticamente, mas linudex-gpu continua sendo a opção por aplicativo. O stop externo usa SIGTERM; salve os trabalhos. Os scripts de reinicialização e encerramento no Debian usam logout XFCE. O controle não desliga o Android.

## Tela de bloqueio e autenticação — v0.8.1

| Script | Finalidade |
| --- | --- |
| `debian/lib/lock_auth.py` | Credencial Scrypt independente e controle de tentativas |
| `debian/lib/lock_wallpaper.py` | Seleção aleatória de wallpapers locais e fallback |
| `debian/linudex-lockscreen` | Tela GTK3/Cairo e captura de entrada |
| `debian/linudex-power-menu` | Bloqueio, reinício e desligamento |
| `debian/linudex-splash` / `linudex-desktop-start` | Transição inicial após captura de entrada |

Execute no Debian como usuário do desktop, na raiz do repositório:

```bash
sudo apt install python3-pil
mkdir -p ~/.local/lib/linudex ~/.local/bin ~/share/wallpapers/lockscreen
mkdir -p -m 700 ~/.config/linudex
install -m 644 scripts/debian/lib/*.py ~/.local/lib/linudex/
install -m 755 scripts/debian/linudex-lockscreen ~/.local/bin/
python3 ~/.local/lib/linudex/lock_auth.py --setup
python3 ~/.local/lib/linudex/lock_auth.py --test
linudex-lockscreen --test-lock
```

Se já existir credencial, use `--test` em vez de `--setup`. Salve o trabalho antes de testar. Somente após validar autenticação e captura, instale o novo menu de energia, splash e iniciador:

```bash
for script in linudex-power-menu linudex-splash linudex-desktop-start; do
    install -m 755 "scripts/debian/$script" "$HOME/.local/bin/$script"
done
```

O iniciador atualizado exige credencial, exceto quando existe `~/.config/linudex/disable-startup-lock`. Recuperação: encerre a sessão pelo Termux nativo, entre no Debian sem DISPLAY, use `lock_auth.py --reset` ou crie o marcador de desativação; remova-o para reativar a autenticação inicial. A verificação de DISPLAY evita uso acidental, não acesso não autorizado. Consulte [Software](../docs/software.pt.md). Nunca publique credenciais, cache, backups ou coleção privada de wallpapers.

A execução normal (ou `--lock`) não tem timeout; `--preview`, `--test-auth` e `--test-lock` mantêm o timeout de desenvolvimento de 180 segundos. Código 0 indica autenticação bem-sucedida no modo definitivo; 75 indica instância duplicada. Falha de captura retorna código não zero. A splash aguarda notificação por pipe antes do fade e solicita logout se o bloqueio falhar. Trata-se de bloqueio de conveniência da sessão X11, não de segurança no nível do Android.

## Centralização de logs de eventos — v0.9.0

| Script | Finalidade |
| --- | --- |
| `termux/linudex-storage.sh` | Selecionar microSD gravável ou armazenamento interno para logs/backups |
| `termux/linudex-logger.sh` | Eventos INFO/WARN/ERROR com data/hora, rotação e preparação de logs brutos |
| `termux/boot/20-start-linudex` | Eventos de boot, com log legado como fallback |
| `termux/start-linudex.sh`, `termux/linudex-session-loop.sh`, `termux/start-linudex-session.sh` | Eventos do ciclo de vida da sessão |

No Termux nativo, salve o trabalho, encerre o LinuDex e faça cópias dos scripts existentes fora do diretório de boot antes de instalar. Mantenha apenas um script de boot ativo do LinuDex; a entrada sem extensão é a canônica. Instale a partir da raiz do repositório:

```bash
mkdir -p ~/.linudex/bin ~/.linudex/run
install -m 700 scripts/termux/linudex-storage.sh ~/.linudex/bin/
install -m 700 scripts/termux/linudex-logger.sh ~/.linudex/bin/
# Substitua pelo caminho real do microSD; omita se não houver cartão.
printf '%s\n' '/storage/XXXX-XXXX' > ~/.linudex/sdcard.path
for script in start-linudex.sh linudex-session-loop.sh start-linudex-session.sh; do
    install -m 700 "scripts/termux/$script" "$HOME/$script"
done
install -m 700 scripts/termux/boot/20-start-linudex ~/.termux/boot/20-start-linudex
```

O script de sessão do repositório preserva a configuração existente do bind via `LINUDEX_SDCARD_PATH`; mantenha o bind funcional do dispositivo. O seletor lê `sdcard.path` separadamente, exceto quando a variável de ambiente não está vazia. Não publique logs privados ou credenciais.

Execute `~/.linudex/bin/linudex-logger.sh write logger-test INFO "test"` e consulte o diretório selecionado (use `linudex-storage.sh logs`). Use `LINUDEX_SDCARD_PATH=/storage/0000-0000` para simular ausência do cartão. A rotação ocorre antes da escrita quando o arquivo atual atinge 2 MiB, preservando três gerações anteriores. `LINUDEX_LOG_MAX_BYTES` permite alterar o limiar para testes. `prepare` é reservado à saída bruta de serviços e só deve ser chamado quando o escritor correspondente estiver inativo. Apenas boot e sessão estão integrados; saídas individuais e o log legado de boot sem rotação permanecem separados.

## Backup criptografado de configurações — v0.9.0

`termux/linudex-backup.sh` cria arquivos correspondentes do Termux e Debian no Termux nativo. Encerre o desktop e outras sessões Debian antes da execução. Instale GnuPG, tar, gzip, coreutils e util-linux (flock), além do PRoot-Distro. Instale a partir da raiz do repositório (se o link já existir, confira seu destino):

```bash
mkdir -p ~/.linudex/bin
install -m 700 scripts/termux/linudex-backup.sh ~/.linudex/bin/
bash -n ~/.linudex/bin/linudex-backup.sh
ln -s "$HOME/.linudex/bin/linudex-backup.sh" "$PREFIX/bin/linudex-backup"
linudex-backup
```

Informe e confirme a senha. Ambos os arquivos usam Gzip e GPG AES-256; verificações de descriptografia/TAR e SHA-256 precedem a publicação a partir de diretório temporário. O destino é exclusivamente `~/.linudex/backups/{termux,debian}/`, nunca o cartão; os eventos ficam em `recovery.log`. Copie os pares criptografados e checksums para armazenamento externo confiável e guarde a senha separadamente. Não é backup integral da distro. Veja [Software](../docs/software.pt.md) para restauração seletiva.

## Diagnóstico do sistema — v0.9.0

`termux/linudex-diagnostics.sh` informa presença de serviços, acessibilidade do cartão configurado, componentes executáveis, dependências de backup, presença do processo experimental de backup completo PRoot, RAM/swap e espaço em disco. Instale a partir da raiz do repositório:

```bash
mkdir -p ~/.linudex/bin
install -m 700 scripts/termux/linudex-diagnostics.sh ~/.linudex/bin/
bash -n ~/.linudex/bin/linudex-diagnostics.sh
ln -s "$HOME/.linudex/bin/linudex-diagnostics.sh" "$PREFIX/bin/linudex-diagnostics"
linudex-diagnostics
```

Execute no Termux nativo com o desktop encerrado ou em uma segunda sessão Termux com o desktop ativo. `LINUDEX_SDCARD_PATH=/storage/0000-0000 linudex-diagnostics` simula ausência. STOPPED é normal com desktop inativo; a linha Debian Backup detecta apenas `proot-distro backup`, não o utilitário de configurações. AVAILABLE para o cartão indica acessibilidade, não teste de escrita ou integridade da mídia. O relatório é somente leitura e não garante saúde dos serviços.

## Lançadores Android nativos de streaming — v1.0.0 (pré-lançamento)

Os auxiliares testados `debian/linudex-youtube` e `debian/linudex-netflix` substituem a execução dos antigos WebApps de streaming no Chromium. Instale primeiro os aplicativos Android oficiais e, a partir do repositório dentro do Debian, instale os scripts como usuário do desktop:

```bash
mkdir -p ~/.local/bin
install -m 755 scripts/debian/linudex-youtube scripts/debian/linudex-netflix ~/.local/bin/
```

Ambos acionam o TermuxAm com MAIN/LAUNCHER e flags `0x10200000` para solicitar a abertura/reutilização normal da tarefa Android. O YouTube utiliza o pacote `com.google.android.youtube`; a Netflix utiliza o componente explícito `com.netflix.mediaclient/.ui.launch.UIWebViewActivity`, pois o Intent somente com o pacote não foi resolvido no dispositivo testado. O componente pode mudar após uma atualização do aplicativo. Os lançadores não exigem VirGL, não iniciam o Chromium e não instalam os aplicativos Android. Teste cada um antes de alterar as entradas XFCE. Consulte [Configurações](../configs/README.pt.md) e [Problemas](../docs/troubleshooting/troubleshooting-v1.0.0.pt.md).

As janelas Android são exibidas pelo DeX sobre o Termux:X11, não dentro do XFCE; o Docklike não as acompanha como janelas X11 nativas. A proposta Android Window Proxy está fora do escopo da v1.0.0. Os demais aplicativos Chromium e scripts de inicialização não foram alterados.

## Abrir LinuDex (LDX-003)

No Termux nativo, a partir da raiz do repositório, com o Termux:Widget e o controlador de sessão já instalados, execute

```bash
mkdir -p "$HOME/.shortcuts/tasks" "$HOME/.termux/widget/dynamic_shortcuts"
chmod 700 "$HOME/.shortcuts" "$HOME/.shortcuts/tasks"
install -m 700 "scripts/termux/widget/Abrir LinuDex" "$HOME/.shortcuts/tasks/Abrir LinuDex"
ln -s "$HOME/.shortcuts/tasks/Abrir LinuDex" "$HOME/.termux/widget/dynamic_shortcuts/Abrir LinuDex"
```

Crie o link apenas na primeira instalação. No Termux:Widget, selecione **Dynamic Shortcuts → CREATE SHORTCUTS**. No DeX, clique com o botão direito no ícone do Termux:Widget. Segure **Abrir LinuDex** com o botão esquerdo e arraste para a área de trabalho.

## Cinderbox (LDX-004)

No Debian, execute na raiz do repositório. Mantenha o atalho e o ícone existentes do Stardew Valley.

```bash
install -Dm755 scripts/debian/linudex-cinderbox "$HOME/.local/bin/linudex-cinderbox"
```

O lançador usa `0x10008000` (NEW_TASK + CLEAR_TASK). Para retomar uma partida minimizada, use os Recentes do DeX. Clicar no lançador pode encerrar a atividade e perder progresso não salvo. A tela preta ainda pode ocorrer após sair pelo menu do jogo.
