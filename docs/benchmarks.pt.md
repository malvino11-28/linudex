# Benchmarks

[English](benchmarks.md)

A validação inicial da v0.1 foi focada em cargas práticas de desktop, e não em pontuações de benchmarks sintéticos.

## Metodologia

- Debian 13 ARM64 executado através do PRoot-Distro.
- XFCE renderizado através do Termux:X11.
- Uso de CPU coletado pelo Android via ADB (`dumpsys cpuinfo`), pois as restrições do SELinux do Android impedem leituras globais confiáveis de CPU pelo `htop` dentro do PRoot.
- RAM coletada dentro do Debian com `free -h`.
- Temperatura da bateria coletada via ADB (`dumpsys battery`).
- Cada carga foi mantida tempo suficiente para estabilizar antes do registro dos valores.

A temperatura da bateria não corresponde à temperatura do SoC.

## Resultados

| Teste                        | RAM usada | RAM disponível | CPU total | Divisão da CPU          | Temp. bateria | Estabilidade |
| ---------------------------- | --------: | -------------: | --------: | ----------------------- | ------------: | ------------ |
| XFCE em idle                 |   3.4 GiB |        3.8 GiB |       10% | 4.9% user + 5.9% kernel |       27.8 °C | Estável      |
| XFCE + Firefox               |   3.4 GiB |        3.9 GiB |       13% | 6.0% user + 7.2% kernel |       29.8 °C | Estável      |
| Firefox + 5 abas             |   3.4 GiB |        3.8 GiB |       16% | 7.5% user + 8.3% kernel |       30.7 °C | Estável      |
| YouTube 1440p no Firefox ESR |   4.2 GiB |        3.1 GiB |       62% | 40% user + 22% kernel   |       33.0 °C | Estável      |

A RAM total reportada durante estes testes foi de aproximadamente 7.2 GiB.

![YouTube workload and RAM monitoring](../images/benchmarks/youtube-1440p-ram.png)

## Observações

- Todas as cargas registradas na v0.1 permaneceram estáveis.
- YouTube em 1440p foi a carga mais pesada testada e produziu o maior aumento tanto no uso de CPU quanto no consumo de RAM.
- A temperatura da bateria permaneceu em 33.0 °C durante o teste de 1440p.
- Os resultados validam a pilha de software como prova de conceito utilizável, mas ainda não medem temperatura do SoC, eficiência da decodificação de vídeo por hardware ou throttling térmico de longa duração.
- Depois do aumento do limite de processos phantom do Android 12, os encerramentos aleatórios anteriores por `SIGKILL` (`signal 9`) deixaram de ser observados durante os testes.

## Métricas para preservar nos próximos testes

Para manter comparações consistentes, registre no mínimo:

```text
CPU total: XX%
RAM usada: X.X GiB
RAM disponível: X.X GiB
Temperatura da bateria: XX.X °C
Estabilidade: Estável / Instável
```

Para CPU, use a linha final `XX% TOTAL` de `adb shell dumpsys cpuinfo`. Para a temperatura da bateria, use o campo `temperature:` de `adb shell dumpsys battery` dividido por 10.

## v0.3.0 — Testes de compatibilidade x86-64 e gráficos

A v0.3.0 introduziu experimentos com Box64, WineD3D e a ponte gráfica VirGL/ANGLE. Os resultados foram obtidos no Galaxy S10+ com Debian ARM64 pelo PRoot-Distro. Esses números descrevem a configuração testada e não são uma medição geral da capacidade física da GPU Mali-G76.

### Benchmark OpenGL — GLMark2

| Renderizador / resolução | Pontuação | Observações                             |
| ------------------------ | --------: | --------------------------------------- |
| VirGL/ANGLE em 1280×720  |        67 | Ponte OpenGL acelerada                  |
| VirGL/ANGLE em 1920×1080 |        40 | Resolução de saída mais alta            |
| llvmpipe em 1280×720     |        51 | Comparação por renderização em software |

O caminho VirGL/ANGLE superou o llvmpipe em 720p, mas permaneceu lento em cargas 3D exigentes. Testar `vulkan-null` no lugar de `vulkan` não melhorou a pontuação observada em 720p.

### Xonotic — Linux x86-64

O Xonotic 0.8.6 executou pelo Box64 0.4.5 compilado manualmente e pelo perfil gráfico Linux OpenGL. O timedemo utilizou `demos/the-big-keybench.dem`, com VSync desativado e limite de 60 FPS.

| Métrica                            | 1280×720 |      1920×1080 |
| ---------------------------------- | -------: | -------------: |
| FPS médio geral do timedemo        |       14 | Não registrado |
| FPS mínimo em janelas de 1 segundo |       14 |              8 |
| FPS médio em janelas de 1 segundo  |       17 |             11 |
| FPS máximo em janelas de 1 segundo |       20 |             15 |
| Temperatura máxima da bateria      |  32,3 °C |        28,3 °C |
| CPU total típica do Android        |     ~16% |           ~16% |
| Travamentos observados             |        0 |              0 |

### Condições adicionais dos testes do Xonotic

| Métrica                        |                     1280×720 |                    1920×1080 |
| ------------------------------ | ---------------------------: | ---------------------------: |
| Duração                        |                     1 minuto |                     1 minuto |
| Bateria inicial                |                          84% |                          84% |
| Bateria final                  |                          84% |                          84% |
| Temperatura inicial da bateria |                      28,2 °C |                      27,9 °C |
| Pico da CPU total do Android   | ~33% (17% user + 15% kernel) | ~29% (15% user + 14% kernel) |
| Distribuição típica da CPU     |         ~7% user + 9% kernel |         ~7% user + 9% kernel |
| RAM disponível antes           |                 ~3,1–3,2 GiB |                     ~3,8 GiB |
| RAM disponível durante         |                 ~2,4–2,5 GiB |                     ~2,4 GiB |
| Problemas gráficos             |                            0 |                            0 |
| Problemas de áudio             |                            0 |                            0 |

A média das janelas de um segundo não deve ser confundida com a média geral do timedemo. Durante o teste em 720p, foram observados aproximadamente 2,4–2,5 GiB de RAM disponível. Não foram relatados problemas de gráficos ou áudio nessas execuções. As temperaturas registradas correspondem à bateria, não ao SoC.

### Jogos Windows x86-64 e Steam

| Teste                   | Resultado                                                  | Limitação                                                                                               |
| ----------------------- | ---------------------------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| Seraph's Last Stand     | Abriu e permitiu jogar sem manter a interface Steam aberta | Aproximadamente 10 FPS por observação visual, sem benchmark instrumentado                               |
| 9 Kings                 | Unity 6 iniciou e criou um dispositivo Direct3D 11         | Feature level 10_1, shaders sem suporte e comportamento de inicialização da Steam; sem chegar à partida |
| Terraria (Linux x86-64) | Box64 iniciou o executável                                 | O jogo exigiu inicialização pelo cliente Steam                                                          |
| Cliente Steam Windows   | Instalou, atualizou e autenticou                           | SteamWebHelper causou alto consumo de memória e inicialização muito lenta                               |

No Seraph, os parâmetros da Unity para reduzir resolução não permaneceram aplicados durante a partida. A tentativa de `GALLIUM_HUD=fps` provocou falha de compilação de shader e foi excluída das medições. O FPS aproximado observado visualmente não deve ser apresentado como média medida.

Em um teste sem Steam, a RAM disponível caiu de aproximadamente 3,7 GiB para 2,2 GiB durante a execução do Seraph com Firefox aberto. O cliente Steam apresentou impacto muito maior na memória e foi excluído dos testes seguintes.

### Interpretação

- Conseguir abrir um aplicativo e obter desempenho adequado são critérios diferentes.
- A principal limitação observada foi o caminho de tradução gráfica em várias camadas, e não um gargalo térmico confirmado.
- A compatibilidade permanece experimental; os testes não sustentam uma afirmação geral de jogos Windows fluidos.
- O gabinete físico, os coolers e os periféricos definitivos permanecem fora do escopo dos benchmarks da v0.3.0.

## Testes térmicos da refrigeração ativa

A montagem v0.4.0 utiliza dois fans de 80 mm como **exaustores** na parte inferior do gabinete. Foram relatados testes de aproximadamente **20 minutos por configuração** com a refrigeração ligada e desligada. Os valores abaixo são leituras pontuais informadas durante os testes; não representam médias temporais nem temperaturas do processador.

### Temperaturas registradas

| Condição           | Fans ligados | Fans desligados | Diferença observada |
| ------------------ | -----------: | --------------: | ------------------: |
| Estado inicial     |      32,1 °C |         33,6 °C |             −1,5 °C |
| Firefox aberto     |      32,4 °C |         34,2 °C |             −1,8 °C |
| Firefox com 8 abas |      32,9 °C |         36,7 °C |             -3,8 °C |
| YouTube 1080p      |      35,2 °C |         40,2 °C |         **−5,0 °C** |

### Interpretação e limites

- A maior diferença observada ocorreu durante a reprodução de YouTube 1080p: **5,0 °C menos com os fans ligados**.
- As temperaturas iniciais das duas configurações eram diferentes. Não foram registrados temperatura ambiente, séries temporais completas ou controle rigoroso da ordem dos ensaios; portanto, a diferença não pode ser atribuída exclusivamente aos fans.
- A duração foi de 20 minutos por teste. Os dados não permitem afirmar que cada configuração havia atingido equilíbrio térmico.
- Os dois fans estavam funcionando e sua orientação como exaustores foi confirmada por teste com papel.
- Não foram coletados FPS, frequência do SoC, temperatura interna do processador ou evidências instrumentadas de throttling nesta bateria de testes.

Os resultados são **evidência preliminar de melhora térmica na montagem**, não uma certificação da eficiência da refrigeração. A confirmação elétrica dos 12 V do cabo trigger e de sua polaridade permanece pendente de instrumento de medição.

![Fans operando](../images/build/fans-working.png)

## v0.5.0 — Validação prolongada de desktop e vídeo

A validação da interface v0.5.0 foi conduzida no Galaxy S10+ com Debian 13 ARM64, XFCE/Termux:X11 e Chromium `156.0.8078.79`. A sessão observada durou aproximadamente **1 hora**, incluindo reprodução de um filme inteiro na Netflix com Widevine instalado e identificação ChromeOS restrita ao WebApp.

| Medição / teste               | Resultado observado                                                         |
| ----------------------------- | --------------------------------------------------------------------------- |
| RAM disponível no dispositivo | 2,8–4,5 GB ao longo da observação                                           |
| CPU: processo `proot`         | 7,3% em uma amostra de `ps`                                                 |
| CPU: processo `main`          | 3,2% em uma amostra de `ps`                                                 |
| CPU: processo `ps`            | 66,6% transitórios durante a própria coleta; não representam uso sustentado |
| Outros processos na amostra   | 0,1% de CPU ou menos, conforme relato                                       |
| Netflix (Chromium)            | Um filme completo reproduzido; sem travamento relatado                      |
| Reprodução de vídeo           | Ocorreram recarregamentos breves do player; causa não diagnosticada         |
| Inicialização / persistência  | Validadas após reinicialização do Linudex                                   |

**Limites:** a faixa de RAM é **memória disponível**, não memória consumida pelo XFCE nem média de memória usada. Os percentuais de CPU são amostras instantâneas, não médias de uma hora, e `main` não foi identificado por caminho de executável. Não foram medidos FPS, temperatura do SoC, qualidade de Wi-Fi, frequência de CPU nem efeito isolado de aceleração gráfica.

## v0.6.0 — Medições gráficas, PRoot e recursos do Android

**Dispositivo:** Galaxy S10+ `SM-G975F`, Exynos 9820 / Mali-G76, Android 12, Debian 13 ARM64 no PRoot e Termux:X11 (`DISPLAY=:1`). São observações de um aparelho, não uma classificação universal de desempenho.

### OpenGL por software versus VirGL + ANGLE manual

| Medição | Mesa llvmpipe (CPU) | VirGL/ANGLE (Mali-G76) |
| --- | ---: | ---: |
| `glxgears`, faixa isolada observada | 59–92 FPS | 109–150 FPS |
| `glxgears`, valor típico observado | ~70 FPS | ~140 FPS |
| `glmark2`, mesmas três cenas | 58 pontos | 75 pontos |

Os valores típicos do `glxgears` sugerem aproximadamente **2× FPS**, enquanto o `glmark2` marcou **29,3% a mais** com VirGL. Nenhum valor demonstra ganho geral do sistema. Com as duas instâncias `glxgears` simultâneas, a Mali ficou aproximadamente 6–14 FPS à frente; a competição por recursos reduz a validade dessa comparação. Cerca de dez minutos de testes gráficos anteriores não mostraram artefatos, travamentos ou aquecimento perceptível. `glxinfo` com `virpipe` retornou `BadMatch (X_GetImage)`, mas `glxgears -info` identificou `virgl (ANGLE (ARM, Mali-G76, ...))`. A validação de desempenho em aplicativos reais permanece pendente.

### Microbenchmarks do PRoot

| Operação (média de três rodadas) | Termux nativo | Debian/PRoot |
| --- | ---: | ---: |
| Iniciar 100 processos `true` | 1.337 ms | 614 ms |
| Criar 250 arquivos pequenos + consultar 250 caminhos | 54,7 ms | 340,3 ms |

Os testes utilizam executáveis e ambientes diferentes; as diferenças não podem ser atribuídas exclusivamente ao PRoot. Um segundo teste no Debian separou criação e consulta:

| Local | 250 criações, média | 250 consultas, média | Soma |
| --- | ---: | ---: | ---: |
| `/tmp` compartilhado | 324,3 ms | 54,0 ms | 378,3 ms |
| `$HOME` Debian | 310,7 ms | 69,7 ms | 380,3 ms |

Os tempos totais semelhantes não justificam modificar o binding de `/tmp`. Cinco execuções de `proot-distro login linudex --user linudex --shared-tmp -- /usr/bin/true` levaram **382, 362, 367, 359 e 372 ms** (média **368,4 ms**), sem falhas.

### Memória, CPU e temperaturas do Android

Uma amostra de RAM com Chromium aberto mostrou **3,4 GiB disponíveis** e aproximadamente **978 MiB de swap ocupada**; em medição posterior com o ambiente quase em repouso, havia **3,8 GiB disponíveis** e **1,3 GiB de swap ocupada**. Ocupação de swap não comprova atividade de paginação. Estimativas PSS foram menores que o RSS individual por causa de páginas compartilhadas.

| Amostra | Inicial | Após dez minutos de vídeo/múltiplas abas |
| --- | ---: | ---: |
| CPU total Android (amostra) | 6,6% | 11% |
| CPU do processo PRoot (amostra) | 10% | 14% |
| CPU do processo Termux:X11 (amostra) | 2,4% | 6,5% |
| Sensor térmico AP | 33,2 °C | 35,6 °C |
| Sensor da bateria | 30,2 °C | 32,1 °C |
| Sensor da superfície | 30,1 °C | 32,0 °C |
| Estado térmico Android | 0 | 0 |

São duas amostras de CPU, **não médias de dez minutos**; estado térmico 0 não descarta todo gerenciamento de frequência. A proteção de carga de bateria em 85% estava ativada. Não foi necessária nova alteração de kernel, frequência da GPU ou limite térmico.

## v0.6.1 — Testes de jogabilidade no Android

**Plataforma testada:** Samsung Galaxy S10+ SM-G975F, Exynos 9820 / Mali-G76 MP12, Android 12 / Samsung DeX, com refrigeração externa ativa. São observações em sessões específicas, não comparações controladas entre dispositivos. As temperaturas foram obtidas de leituras do aparelho, sem padronização da temperatura ambiente.

| Jogo e método | Configuração / contexto | Resultado observado | Avaliação |
| --- | --- | --- | --- |
| **Stardew Valley** — versão de PC pelo Cinderbox | 1920×1080, VSync ligado, controle e cooperativo local testados | 60 FPS estáveis; até **31,3 °C** em ~10 min | **Jogável** |
| **Untitled Goose Game** — port Android de Dalmac | Gráficos no máximo, cooperativo local | 60 FPS estáveis na sessão observada; até **33,5 °C** | **Jogável** |
| **Lovers in a Dangerous Spacetime** — Winlator 11.2 | 1280×720; Vortek + WineD3D/VirGL; Box64 Performance; VSync desligado; limite de 30 FPS | ~26–30 FPS com efeitos; controle/cooperativo funcionais; sem travamentos perceptíveis | **Jogável** com alvo de 30 FPS |
| **The Legend of Zelda: Breath of the Wild** — BOTWRecompAndroid v0.5.3-beta | Resolução interna reduzida; carga Vulkan da recompilação | Mundo aberto ~8–13 FPS (~11 típico); santuários ~16 FPS; build anterior ~5–10 FPS no mundo | **Experimental; desempenho insuficiente** |

As alternativas para Lovers foram piores no aparelho: WineD3D + Gladio ficou próximo de 9 FPS, com texto corrompido; DXVK + VirGL chegou a aproximadamente 30–35 FPS, porém com corrupção gráfica severa. Nenhuma das duas foi mantida. A configuração selecionada abriu repetidamente, mas o desempenho depende da cena.

O BOTW apresentou pequena melhora em relação à build anterior, sem atingir jogabilidade confortável. Os logs indicaram driver Mali Vulkan 1.1.177, descompressão de texturas na CPU, trabalho de shaders durante o jogo e cópias no caminho de memória gráfica. Alterar a opção de alternância de threads produziu diferença irrelevante (~10 contra ~11 FPS); desativar a memória compartilhada por arquivo também não trouxe ganho. Temperaturas e amostras de memória não comprovaram superaquecimento nem falta de RAM como principal causa. O jogo permanece no XFCE como **experimental**, não como jogo otimizado.

**Excluído — Link's Awakening / LASRecomp oficial:** um teste anterior com a Beta 4 apresentou ~21–24 FPS em áreas externas e 30–33 em interiores, a 25% de resolução interna e usando soulexit PanVK. A Beta 6.1 oficial posterior não iniciou no Android 12 por indisponibilidade de `InputStream.readAllBytes()` (`NoSuchMethodError` em `LASRecompActivity.unpackBuilder`). **Não** integra o conjunto final de quatro jogos. O resultado da Beta 4 não valida a Beta 6.1.

**Conclusões gerais:** o Game Booster não pôde ser acessado para testes; nenhum ganho controlado de FPS por ajuste global do Android foi comprovado. Os benchmarks VirGL do Debian da v0.6.0 utilizam outro caminho gráfico e **não** representam o desempenho desses aplicativos Android. Marcas, binários e recursos dos jogos pertencem aos respectivos titulares.

## v0.8.0 — Inicialização, responsividade e ciclo de vida

| Espera programada após boot_completed | Tempo aproximado observado antes da splash |
| ---: | ---: |
| 20 s | 50 s |
| 10 s | 40 s |
| 5 s | 30 s |
| 3 s | Reprovado: comandos não carregaram corretamente |

Redução observada de aproximadamente 40% entre 20 e 5 segundos; a espera programada caiu 75%. Os valores são aproximados, sem protocolo instrumental. A splash posterior tem mínimo de 11 s e fade-out de 800 ms; o tempo total final de boot não foi medido. O XFCE carrega em paralelo.

- Importação GTK no QuickMenu anterior: 0,859 / 0,930 / 0,866 s; média 0,885 s. A abertura após otimização foi percebida como praticamente instantânea, sem medição de latência visual.
- Serviço QuickMenu: RSS 60.448 e 61.136 KiB (cerca de 59–60 MiB), CPU de 1,5% reportada por ps em uma amostra, não uma medida de idle sustentado.
- VirGL ocioso: RSS 3.492 KiB (~3,41 MiB), CPU 0,0% reportada por ps. O renderizador padrão permaneceu llvmpipe e virpipe foi validado por aplicativo.
- Inicialização duplicada, reinicialização, encerramento e ausência de processos/sockets residuais foram validados nos testes relatados. Transições Android/DeX, QuickMenu e splash foram aprovadas qualitativamente.

Não foram realizados novos benchmarks de jogos ou uma medição isolada de impacto do compositor.

## Tela de bloqueio — v0.8.1

Medições no Galaxy S10+ (Exynos 9820), Debian ARM64/PRoot e XFCE, em 29 de novembro de 2026. São observações específicas do dispositivo, não garantias gerais.

| Métrica | Resultado |
| --- | --- |
| Derivação Scrypt, cinco amostras | 295, 304, 300, 289, 289 ms |
| Média informada / mínimo / máximo Scrypt | 295 / 289 / 304 ms |
| Transição / raio de desfoque / escurecimento | 230 ms / 3 px / 35% |
| RSS inicial, wallpaper 4K antes da limitação | 388248 KiB (~379,15 MiB) |
| RSS inicial, mesma imagem limitada a 1920×1080 | 83,49 MiB |
| Redução observada de RSS | ~77,98% |
| Seis amostras de CPU em repouso de 5 segundos | 1,00%, 1,20%, 1,20%, 1,20%, 1,20%, 1,40% |
| CPU média em repouso (escala de um núcleo lógico) | 1,20% |
| RSS durante seis amostras | 83,49–83,63 MiB |
| Repetições consecutivas em 100 seleções | 0 (teste aprovado conforme relato) |

O primeiro benchmark de wallpaper exibiu 168204 KiB de RSS e CPU acumulada de 15,8% após dez segundos. O segundo exibiu 388248 KiB e 19,3% acumulados. Nenhuma execução do top forneceu amostras do processo; esses percentuais não são CPU em repouso. O teste final consultou diferenças de ticks de CPU em /proc/PID/stat a cada cinco segundos e VmRSS de /proc/PID/status após dez segundos de aquecimento. A mesma imagem JPEG de 3840×2160 foi utilizada antes/depois; o pixbuf otimizado ficou em 1920×1080, reduzindo os pixels em 75%. RSS inclui outras alocações e mapeamentos compartilhados; não demonstra economia global de RAM nem ausência de vazamentos a longo prazo.

Testes funcionais aprovados para credencial independente, alteração/redefinição de senha, penalidades, seleção/fallback, transições, captura de entrada, exclusividade, bloqueio manual e transição inicial. O usuário relatou inicialização normal e continuidade visual. A implementação consolidada no repositório com mensagens em inglês não foi reexecutada no dispositivo físico.

## v0.9.0 — Validação funcional dos logs de eventos

Dispositivo relatado: Galaxy S10+, Android 12, Termux, Debian PRoot e XFCE; 29/11/2026. O cartão SanDisk Ultra de 128 GB apresentou 117 GiB disponíveis antes do backup. As seis ferramentas verificadas (flock, stat, date, tee, gzip e mktemp) estavam disponíveis.

| Teste | Resultado relatado |
| --- | --- |
| Seleção de armazenamento e ausência simulada | Aprovado |
| Escritas INFO/WARN/ERROR com data/hora | Aprovado |
| Rotação com limiar temporário de 128 bytes e três históricos | Aprovado |
| Preparação de log bruto | Aprovado |
| Dez escritas simultâneas | Aprovado |
| Execução manual do boot com sessão ativa | Aprovado; duplicidade rejeitada |
| Inicialização normal, splash e Lock Screen | Aprovado |
| Reinício e desligamento pelo Power Menu, registros de cleanup | Aprovado |
| Cold boot completo após integração | Aprovado |

São observações funcionais, não medições de latência, vazão sustentada ou durabilidade durante remoção do cartão. O script de sessão no repositório mantém bind configurável em vez do caminho fixo testado localmente; a revisão consolidada do repositório não foi reexecutada no aparelho.

### Resultados de backup de configurações, diagnóstico e regressão

Relatados em 29/11/2026 no mesmo Galaxy S10+:

| Teste | Resultado |
| --- | --- |
| Amostra de criptografia/descriptografia GPG loopback | Aprovado |
| Backup independente de configurações Termux | Integridade aprovada |
| Backup independente de configurações Debian | Integridade aprovada |
| linudex-backup unificado e log recovery | Aprovado |
| Extração dos pares e comparação de dois arquivos representativos | Aprovado |
| Bloqueio de backup com desktop ativo | Aprovado |
| Sintaxe e execução do comando de diagnóstico | Aprovado |
| Serviços encerrados, cartão e componentes centrais | Aprovado |
| Ausência simulada do cartão | Aprovado |
| Detecção do processo experimental de backup integral PRoot | Aprovado |
| Relatórios RAM/swap e filesystem | Aprovado |
| Detecção de serviços com desktop ativo | Aprovado |
| Cold boot, inicialização automática, splash e bloqueio | Aprovado |

Leitura do diagnóstico durante o backup experimental: RAM total 7,2 GiB, 3,4 GiB usados e 3,8 GiB disponíveis; swap 1,1/3,0 GiB usado; filesystem interno 80/110 G usados e cartão 4,0/117 G usados conforme df. O último relatório de alocação mostrou inconsistência com o tamanho aparente posterior e não constitui teste de capacidade da mídia.

O backup integral Debian reprovou na integridade e não integra o conjunto suportado. Não houve restauração integral, sobrescrita real de configurações, reconstrução em instalação nova ou teste de saúde de serviços. Os resultados correspondem aos scripts testados localmente, não a uma instalação nova da revisão final do repositório.

## Reprodução de streaming — v1.0.0 (pré-lançamento)

Galaxy S10+, DeX e monitor externo Full HD, 04–05/12/2026. Observações relatadas pelo usuário, sem comparação padronizada entre aplicativos.

| Caminho | Resolução / FPS | Amostra | Quadros descartados |
| --- | --- | --- | --- |
| YouTube / Samsung Internet (intermediário) | 1080p30 | 5 min, tela cheia | 6, no início (~0,07% dos quadros nominais) |
| YouTube / Samsung Internet (intermediário) | 1080p60 | 5 min, tela cheia | 41 (~0,23% dos quadros nominais) |
| Netflix / Chromium | 540p / 23,976 | Captura do diagnóstico do player | 167 / 1.373 (~12,2%) |

Os testes de aceitação de YouTube e Netflix Android nativos passaram, mas não foram fornecidos contadores exatos dos quadros nativos. As medições do Samsung Internet não devem ser atribuídas ao aplicativo nativo final do YouTube. Conteúdos e durações diferentes impedem uma comparação controlada de desempenho. Consulte [Problemas](troubleshooting/troubleshooting-v1.0.0.pt.md).
