# LinuDex v0.9.0 — Solução de problemas

[English](troubleshooting-v0.9.0.md)

Este registro cobre logs, backup de configurações, recuperação seletiva e diagnóstico. Falhas observadas são distinguidas de comportamentos esperados e orientações preventivas.

## Índice de problemas

- [Logs são armazenados internamente](#logs-são-armazenados-internamente)
- [Rotação não ocorre imediatamente](#rotação-não-ocorre-imediatamente)
- [Logs legados ou de serviços permanecem](#logs-legados-ou-de-serviços-permanecem)
- [Falha de logs no boot ou sessão](#falha-de-logs-no-boot-ou-sessão)
- [Falha de integridade do backup integral Debian](#falha-de-integridade-do-backup-integral-debian)
- [Solicitações repetidas de senha GPG](#solicitações-repetidas-de-senha-gpg)
- [Backup recusado com desktop ativo](#backup-recusado-com-desktop-ativo)
- [Par de backups incompleto ou verificação reprovada](#par-de-backups-incompleto-ou-verificação-reprovada)
- [Limitações dos estados do diagnóstico](#limitações-dos-estados-do-diagnóstico)

---

## Logs são armazenados internamente

**Observado:** a substituição do caminho do cartão por /storage/0000-0000 selecionou corretamente o armazenamento interno.

**Resolução:** confira o caminho real do volume, acesso a todos os arquivos Android e espaço livre. Consulte `~/.linudex/sdcard.path` e a variável de ambiente. Execute `~/.linudex/bin/linudex-storage.sh logs` para testar escrita. Os históricos não são movidos automaticamente. Não remova o cartão durante escritas.

---

## Rotação não ocorre imediatamente

**Observado:** a rotação com limiar de 128 bytes preservou o arquivo atual e três gerações.

**Resolução:** a rotação ocorre antes da próxima escrita estruturada (padrão 2 MiB), não em segundo plano. Confira os dois destinos e use `LINUDEX_LOG_MAX_BYTES` apenas para testes controlados. Nunca use prepare com um escritor bruto ativo.

---

## Logs legados ou de serviços permanecem

**Esperado:** o log legado de boot e as saídas individuais dos serviços permanecem nos destinos anteriores. A etapa integra apenas eventos estruturados de boot e sessão. Consulte ambos os locais ao diagnosticar. A saída legada não possui rotação.

---

## Falha de logs no boot ou sessão

**Orientação:** confirme que os utilitários são executáveis e que a sintaxe passa com bash -n. Confira o fallback interno e espaço livre. Os logs estruturados são de melhor esforço; o boot ainda redireciona saída bruta para ~/linudex-boot.log e pode falhar se esse arquivo não puder ser aberto. Preserve os scripts originais fora do diretório ativo de boot e restaure-os se necessário. Nunca execute dois scripts de boot ativos.

---

## Falha de integridade do backup integral Debian

**Observado:** o backup experimental integral PRoot-Distro de 29/11/2026 informou 19,2 GiB de origem e gerou um arquivo criptografado de tamanho aparente 10.485.137.892 bytes (~9,76 GiB) no microSD após aproximadamente 83 minutos. O checksum estava vazio enquanto sha256sum executava; posteriormente falhou com erro de I/O. stat informou 8.388.608 blocos de 512 bytes alocados (4 GiB), divergentes do tamanho lógico. Uma cópia dd para armazenamento interno leu todo o tamanho lógico em 430,537 segundos (24,4 MB/s), mas Gzip informou dados inválidos, TAR informou EOF inesperado e GPG apresentou falha MDC. A descriptografia GPG isolada para /dev/null também apresentou pacotes inválidos e falha MDC, encerrando com código 2.

**Resolução:** rejeitar o arquivo recuperado, nunca desabilitar as verificações de integridade GPG e não restaurá-lo. O usuário decidiu descartar o backup reprovado e a cópia de recuperação. A origem exata da corrupção não foi comprovada; não se estabeleceu falsificação de capacidade, defeito físico nem limite rígido de 4 GiB por arquivo. Backup e restauração integral foram adiados. O utilitário final usa armazenamento interno e arquivos criptografados de configurações selecionadas; ambos passaram nos testes de integridade e extração. Mantenha cópias externas em mídia verificada independentemente.

---

## Solicitações repetidas de senha GPG

**Observado:** o pinentry interativo solicitou a senha repetidamente durante o experimento inicial de criptografia.

**Resolução:** usar o modo loopback testado com --batch, --pinentry-mode loopback e --passphrase-fd 3; ler a senha silenciosamente e confirmá-la. Não colocar senha em argumentos de comandos, logs ou arquivos do repositório. O utilitário unificado usa esse método e desativa o cache de chave simétrica.

---

## Backup recusado com desktop ativo

**Esperado:** linudex-backup rejeita uma sessão ativa por meio do mesmo session.lock exclusivo do controlador de sessão. O comportamento foi validado. Encerre pelo Power Menu e feche as demais sessões Debian antes de tentar novamente. Não exclua um lock ativo para contornar a exclusão.

---

## Par de backups incompleto ou verificação reprovada

**Orientação:** mantenha cada arquivo criptografado junto ao SHA-256 correspondente; confira os timestamps Termux e Debian. Checksum ausente, checksum reprovado ou falha na descriptografia/Gzip/TAR não constituem backup válido. Interrupção durante a movimentação final pode deixar um par incompleto; preserve pares válidos anteriores. Não sobrescreva o ambiente instalado com dados não verificados. Consulte a recuperação seletiva em [Software](../software.pt.md).

---

## Limitações dos estados do diagnóstico

**Esperado:** STOPPED é normal com desktop inativo; a detecção verifica presença, não saúde. O indicador Debian Backup reconhece apenas o processo experimental proot-distro backup, não linudex-backup. AVAILABLE para microSD indica acessibilidade do diretório, não integridade da mídia. Ausência simulada, detecção do desktop ativo e cold boot completo foram aprovados. Não há monitoramento contínuo nem recuperação automática.

[Voltar ao índice de versões](README.pt.md)
