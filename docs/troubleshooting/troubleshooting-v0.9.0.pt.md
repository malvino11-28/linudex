# Solução de problemas — v0.9.0

[English](troubleshooting-v0.9.0.md)

Este registro cobre a etapa de logs. Os testes de ausência simulada do cartão e rotação foram aprovados; os demais itens são orientações de diagnóstico, não novas falhas observadas.

## Índice de problemas

- [Logs são armazenados internamente](#logs-são-armazenados-internamente)
- [Rotação não ocorre imediatamente](#rotação-não-ocorre-imediatamente)
- [Logs legados ou de serviços permanecem](#logs-legados-ou-de-serviços-permanecem)
- [Falha de logs no boot ou sessão](#falha-de-logs-no-boot-ou-sessão)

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
