# Solução de problemas — v0.7.0

[English](troubleshooting-v0.7.0.md)

Este documento registra os problemas de integração de armazenamento e orientações preventivas da v0.7.0 do LinuDex no Galaxy S10+ testado, com Android 12, Termux/PRoot, Debian e XFCE.

## Índice de problemas

- [Termux lista o microSD, mas Debian não](#termux-lista-o-microsd-mas-debian-não)
- [SDStorage existe, mas retorna Permissão negada](#sdstorage-existe-mas-retorna-permissão-negada)
- [Ícones personalizados de armazenamento](#ícones-personalizados-de-armazenamento)
- [Conflitos na migração de pastas compartilhadas](#conflitos-na-migração-de-pastas-compartilhadas)

---

## Termux lista o microSD, mas Debian não

**Observado:** Android disponibilizou o cartão em `/storage/F0E9-334E`; Termux listou, criou e excluiu arquivos, enquanto Debian retornou Arquivo ou diretório inexistente. A listagem do diretório pai /storage retornou Permissão negada.

**Solução:** teste o caminho exato do volume no host e utilize o bind opcional `--bind /storage/F0E9-334E:/mnt/linudex-sd` no login do PRoot. Preserve a permissão Android de acesso a todos os arquivos; não foram necessários root, diretório privado do aplicativo ou chmod do armazenamento compartilhado no aparelho testado. Adapte o identificador ao seu cartão.

---

## SDStorage existe, mas retorna Permissão negada

**Observado:** o link apontava para /mnt/linudex-sd, cujo diretório sem bind tinha modo 000; df indicava o volume interno de 110 GiB, não o cartão. O bind manual funcionava. Havia um erro de digitação no script: F0E09-334E em vez de F0E9-334E.

**Solução:** corrija o caminho configurado no host e reinicie o desktop. A variante do repositório aceita LINUDEX_SDCARD_PATH; a versão local testada utilizava caminho fixo. Confira a mensagem de bind opcional no log e execute `ls -la ~/SDStorage/` e `df -h ~/SDStorage`. Não use chmod no diretório subjacente para contornar a falta de bind: isso poderia gravar silenciosamente na memória interna. A ausência do cartão foi simulada com caminho inexistente, sem ejeção física durante sessão ativa.

---

## Ícones personalizados de armazenamento

**Observado:** os dois armazenamentos eram links simbólicos comuns; ImageMagick inicialmente não estava instalado.

**Solução:** instale ImageMagick e registre o thumbnailer do Tumbler com caminho absoluto correto do helper e PNGs fornecidos pelo usuário. Habilite miniaturas no Thunar, reinicie Thunar/Tumbler após encerrar operações de arquivos e adicione atalhos laterais. Os dois ícones persistiram na barra lateral do Thunar 4.20.2 no ambiente testado. A técnica personaliza miniaturas, não os ícones nativos dos diretórios; outros temas ou versões podem comportar-se de maneira diferente.

---

## Conflitos na migração de pastas compartilhadas

**Orientação preventiva (não foi uma falha observada):** copie sem sobrescrever, compare os arquivos byte a byte e preserve os diretórios originais em backup privado antes de criar links simbólicos. Interrompa em caso de conflito, sem substituir nenhuma cópia. Preserve arquivos compartilhados novos antes de reverter; remova apenas links verificados e restaure os originais. Mantenha executáveis privados e prefixos Wine no Debian.

Todas as verificações finais foram reportadas como aprovadas em 28/11/2026. Veja [Software](../software.pt.md) e [Arquitetura](../architecture.pt.md).
