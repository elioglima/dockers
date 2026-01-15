# Script de Remoção do Docker Desktop

Script bash para remover completamente o Docker Desktop e todos os seus resíduos no macOS.

## 📋 Descrição

Este script realiza uma remoção completa do Docker Desktop no macOS, incluindo:

- Encerramento de processos relacionados ao Docker
- Remoção do aplicativo Docker Desktop
- Limpeza de arquivos e pastas do usuário
- Remoção de componentes privilegiados do sistema
- Descarregamento de LaunchDaemons
- Backup automático de preferências (arquivos `.plist`)

## 🚀 Requisitos

- macOS (Darwin)
- Permissões de administrador (será solicitada durante a execução)
- Bash

## 📦 Instalação

1. Clone ou baixe este repositório
2. Torne o script executável:

```bash
chmod +x remove-docker-desktop.sh
```

## 💻 Uso

Execute o script com:

```bash
./remove-docker-desktop.sh
```

O script irá:
1. Verificar se está rodando no macOS
2. Fechar todos os processos do Docker
3. Remover o Docker Desktop e seus componentes
4. Criar um backup das preferências (se existirem)
5. Exibir um resumo do que foi removido

## 📁 O que é removido

### Aplicativo
- `/Applications/Docker.app`

### Arquivos do usuário
- `~/Library/Containers/com.docker.docker`
- `~/Library/Application Support/Docker`
- `~/Library/Group Containers/group.com.docker`
- `~/Library/Logs/Docker`
- `~/Library/Preferences/com.docker.docker.plist`
- `~/Library/Saved Application State/com.docker.docker.savedState`
- `~/.docker`

### Componentes do sistema (requer sudo)
- `/Library/PrivilegedHelperTools/com.docker.vmnetd`
- `/Library/PrivilegedHelperTools/com.docker.socket`
- `/Library/LaunchDaemons/com.docker.vmnetd.plist`
- `/Library/LaunchDaemons/com.docker.socket.plist`
- `/var/run/docker.sock`

## 💾 Backup

O script cria automaticamente um backup das preferências (arquivos `.plist`) em:

```
~/docker-desktop-removal-backup-YYYYMMDD-HHMMSS
```

## ⚠️ Avisos

- **Este script é destrutivo**: Ele remove permanentemente o Docker Desktop e seus dados
- **Reinicialização recomendada**: Após a execução, é recomendado reiniciar o Mac para garantir que todos os processos sejam finalizados
- **Backup de dados**: Se você tiver containers, imagens ou volumes importantes, faça backup antes de executar o script
- **Comando docker no PATH**: Se o comando `docker` ainda existir após a remoção, pode ser de uma instalação via Homebrew ou outra fonte (não do Docker Desktop)

## 🔍 Verificação

Após a execução, o script verifica:
- Se ainda existem processos do Docker em execução
- Se o comando `docker` ainda está disponível no PATH

## 📝 Notas

- O script usa `set -euo pipefail` para garantir execução segura
- Processos são encerrados de forma limpa antes da remoção
- Mensagens de log indicam o progresso de cada etapa

## 🐛 Troubleshooting

Se após a execução ainda houver processos do Docker:
1. Reinicie o Mac
2. Verifique manualmente com `ps aux | grep -i docker`
3. Se necessário, force o encerramento com `killall Docker`

## 📄 Licença

Este projeto é fornecido como está, sem garantias.
