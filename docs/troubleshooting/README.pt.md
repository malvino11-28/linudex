# Solução de problemas do Linudex

[English](README.md)

Este diretório reúne os registros de solução de problemas do Linudex, organizados por versão. Cada documento preserva o contexto da etapa de desenvolvimento, incluindo sintomas, diagnósticos, soluções alternativas e estado de validação.

## Solução de problemas por versão

| Versão                                           | Documento                                              | Principais assuntos                                                                                             |
| ------------------------------------------------ | ------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------- |
| v0.1.0 — Desktop Linux funcional                 | [Problemas da v0.1.0](troubleshooting-v0.1.0.pt.md)    | Rede e data/hora, pacotes Termux, sudo no PRoot, X11, Phantom Process Killer do Android e observações térmicas  |
| v0.2.0 — Ambiente Daily Driver                   | [Problemas da v0.2.0](troubleshooting-v0.2.0.pt.md)    | Teclas mortas do teclado brasileiro, Termux:Boot e abertura automática do Termux:X11                            |
| v0.2.1 — Correção da inicialização automática    | [Problemas da v0.2.1](troubleshooting-v0.2.1.pt.md)    | Estado residual do PulseAudio durante a inicialização a frio                                                    |
| v0.3.0 — Compatibilidade experimental x86/x86-64 | [Troubleshooting v0.3.0](troubleshooting-v0.3.0.pt.md) | .NET CoreCLR, SteamWebHelper, shaders WineD3D, exigências da Steam e encerramento seguro                        |
| v0.4.0 — Integração física de hardware           | [Troubleshooting v0.4.0](troubleshooting-v0.4.0.pt.md) | Botões laterais, portas USB-C, fixação do P2, conectores dos fans e ruído da alimentação                        |
| v0.5.0 — Interface inspirada no Windows 10       | [Problemas da v0.5.0](troubleshooting-v0.5.0.pt.md)    | ABNT2, teclado físico, navegadores ARM64, sandbox do Chromium, Cloudflare, Netflix, YouTube e monitor Android   |
| v0.5.1 — Refinamentos de usabilidade do desktop  | [Problemas da v0.5.1](troubleshooting-v0.5.1.pt.md)    | AndroidStorage, compilação e foco da pesquisa, resultados GTK, TermuxAm, QuickMenu e ícone Wi-Fi                |
| v0.5.2 — Navegação e integração Android          | [Problemas da v0.5.2](troubleshooting-v0.5.2.pt.md)    | Sandbox de navegadores Linux, Bubblewrap, LibreWolf, foco e F11 no Samsung Internet/DeX, CSS antigo da pesquisa |
| v0.6.0 — Desempenho e manutenção do sistema | [Problemas da v0.6.0](troubleshooting-v0.6.0.pt.md) | Tentativas e socket do Termux:X11, erro BadMatch do glxinfo, desempenho de arquivos no PRoot |
| v0.6.1 — Jogos Android e integração XFCE | [Problemas da v0.6.1](troubleshooting-v0.6.1.pt.md) | Intents Android, Winlator/Lovers (Gladio, DXVK, WineD3D), BOTW, LASRecomp e Game Booster |
| v0.7.0 — Storage Integration | [Problemas da v0.7.0](troubleshooting-v0.7.0.pt.md) | Bind do microSD, identificador incorreto, miniaturas e segurança da migração |
| v0.8.0 — Desktop Experience & Lifecycle Integration | [Problemas da v0.8.0](troubleshooting-v0.8.0.pt.md) | Termux:Boot, PulseAudio, ciclo de vida da sessão, integração DeX, menu de energia, Cairo, splash screen e autenticação PAM |
| v0.8.1 — Lock Screen & Authentication | [Problemas da v0.8.1](troubleshooting-v0.8.1.pt.md) | Scrypt, Esc, RAM, benchmarks, wallpapers e recuperação do bloqueio |
| v0.9.0 — System Reliability & Recovery | [Problemas da v0.9.0](troubleshooting-v0.9.0.pt.md) | Destino dos logs, fallback, rotação, falha de integridade do backup integral, backups criptografados, recuperação seletiva e diagnóstico |
| v1.0.0 — Validação de pré-lançamento | [Problemas da v1.0.0](troubleshooting-v1.0.0.pt.md) | Reprodução do YouTube e Netflix, lançadores Android nativos e limitações do DeX |

## Documentação relacionada

- [Configuração de software](../software.pt.md)
- [Arquitetura](../architecture.pt.md)
- [Hardware](../hardware.pt.md)
- [Benchmarks](../benchmarks.pt.md)
