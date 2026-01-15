# Scripts Docker Desktop para macOS

Scripts bash para instalar e remover o Docker Desktop no macOS, além de referência de comandos úteis do Docker via terminal.

## 📑 Índice

- [Descrição](#-descrição)
- [Estrutura do Projeto](#-estrutura-do-projeto)
- [Requisitos](#-requisitos)
- [Instalação](#-instalação)
- [Uso](#-uso)
- [O que é instalado](#-o-que-é-instalado)
- [O que é removido](#-o-que-é-removido)
- [Backup](#-backup)
- [Avisos](#️-avisos-importantes)
- [Verificação](#-verificação)
- [Comandos Docker via Terminal](#-comandos-docker-via-terminal)
- [Notas](#-notas)
- [Troubleshooting](#-troubleshooting)
- [Exemplos Práticos](#-exemplos-práticos)
- [Recursos Adicionais](#-recursos-adicionais)
- [Licença](#-licença)

## 📋 Descrição

Este repositório contém scripts utilitários para gerenciar o Docker Desktop no macOS de forma automatizada, além de uma referência completa de comandos Docker via terminal.

## 📁 Estrutura do Projeto

```
scripts-docker-remove/
├── README.md                    # Documentação completa do projeto
├── .gitignore                   # Arquivos ignorados pelo Git
└── scripts/
    └── remove-and-install.sh    # Script único para remover e/ou instalar Docker Desktop
```

### `scripts/remove-and-install.sh`
Script único que combina remoção e instalação do Docker Desktop no macOS via Homebrew.

**Funcionalidades de Remoção:**
- 🔄 Encerra processos relacionados ao Docker de forma limpa
- 🗑️ Remove o aplicativo Docker Desktop (`/Applications/Docker.app`)
- 🧹 Limpa arquivos e pastas do usuário relacionados ao Docker
- 🔒 Remove componentes privilegiados do sistema (requer sudo)
- 📦 Descarrega LaunchDaemons do sistema
- 💾 Cria backup automático de preferências (arquivos `.plist`)
- ⚠️ **Atenção**: Remove permanentemente todas as imagens, containers, volumes e networks

**Funcionalidades de Instalação:**
- ✅ Verifica se Docker já está instalado antes de prosseguir
- ✅ Instala Homebrew automaticamente se não estiver presente
- ✅ Instala Docker Desktop via Homebrew Cask (versão mais recente)
- ✅ Inicia o Docker Desktop automaticamente após instalação
- ✅ Verifica se a instalação foi bem-sucedida
- ✅ Testa o funcionamento com container de exemplo

## 🚀 Requisitos

- macOS (Darwin) - Compatível com Intel e Apple Silicon (M1/M2/M3)
- Permissões de administrador (será solicitada durante a execução quando necessário)
- Bash

**⚠️ Importante:** Não execute o script com `sudo`. O script solicitará senha de administrador apenas quando necessário. O Homebrew não funciona quando executado como root.

**🍎 Apple Silicon (M1/M2/M3):** O script detecta automaticamente se você está usando um Mac com Apple Silicon e instala a versão ARM64 otimizada do Docker Desktop. O Homebrew será instalado em `/opt/homebrew` (padrão para Apple Silicon).

## 📦 Instalação

1. Clone ou baixe este repositório
2. Torne o script executável:

```bash
chmod +x scripts/remove-and-install.sh
```

## 💻 Uso

### Remover e Instalar (Padrão)

Por padrão, o script remove o Docker Desktop e depois instala uma versão limpa:

```bash
./scripts/remove-and-install.sh
```

Ou navegue até a pasta scripts:

```bash
cd scripts
./remove-and-install.sh
```

**O que acontece:**
1. 🔄 Remove completamente o Docker Desktop existente
2. 🧹 Limpa todos os resíduos e arquivos
3. 📦 Instala Docker Desktop via Homebrew Cask (versão mais recente)
4. 🚀 Abre o Docker Desktop automaticamente
5. ⏳ Aguarda inicialização (pode levar alguns minutos na primeira vez)
6. ✅ Verifica se está funcionando corretamente
7. 🧪 Testa com `docker run hello-world`

**Tempo estimado:** 5-10 minutos (dependendo da conexão de internet)

### Apenas Remover

Para remover o Docker Desktop sem instalar:

```bash
./scripts/remove-and-install.sh --remove-only
# ou forma curta:
./scripts/remove-and-install.sh -r
```

**O que acontece:**
1. ✅ Verifica se está rodando no macOS
2. 🛑 Fecha todos os processos do Docker
3. 🗑️ Remove o aplicativo Docker Desktop
4. 🧹 Remove arquivos e pastas do usuário
5. 🔒 Remove componentes do sistema (solicita senha de admin)
6. 💾 Cria backup das preferências (se existirem)
7. 📊 Exibe resumo completo do que foi removido

**⚠️ Importante:** Este processo é irreversível. Todas as imagens, containers, volumes e networks serão perdidos permanentemente.

**Tempo estimado:** 1-2 minutos

### Apenas Instalar

Para instalar o Docker Desktop sem remover (se já não estiver instalado):

```bash
./scripts/remove-and-install.sh --install-only
# ou forma curta:
./scripts/remove-and-install.sh -i
```

**O que acontece:**
1. ✅ Verifica se Docker já está instalado (pergunta se deseja reinstalar)
2. 🔧 Instala Homebrew automaticamente se não estiver presente
3. 📦 Instala Docker Desktop via Homebrew Cask (versão mais recente)
4. 🚀 Abre o Docker Desktop automaticamente
5. ⏳ Aguarda inicialização
6. ✅ Verifica se está funcionando corretamente

**Tempo estimado:** 5-10 minutos

### Ajuda

Para ver todas as opções disponíveis:

```bash
./scripts/remove-and-install.sh --help
# ou forma curta:
./scripts/remove-and-install.sh -h
```

## 📁 O que é instalado

O script `scripts/remove-and-install.sh` instala:
- Docker Desktop completo via Homebrew Cask
- Todos os componentes necessários (Docker Engine, Docker CLI, Docker Compose)
- Aplicativo em `/Applications/Docker.app`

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

## ⚠️ Avisos Importantes

### ⬇️ Instalação

| Aviso | Descrição |
|-------|-----------|
| **Homebrew** | O script instala Homebrew automaticamente se não estiver presente. Isso pode levar alguns minutos. |
| **Primeira inicialização** | A primeira vez que o Docker Desktop é aberto pode levar 2-5 minutos para inicializar completamente. |
| **Permissões do sistema** | O Docker Desktop pode solicitar permissões de acessibilidade e rede durante a primeira execução. |
| **Reinstalação** | Se Docker já estiver instalado, o script perguntará antes de reinstalar. |
| **Espaço em disco** | Docker Desktop requer aproximadamente 2-3 GB de espaço livre. |
| **Requisitos do sistema** | Requer macOS 10.15 (Catalina) ou superior. |
| **Apple Silicon** | Totalmente compatível com Mac M1, M2 e M3. Instala automaticamente a versão ARM64 otimizada. |
| **Intel** | Compatível com Macs Intel. Instala a versão x86_64. |

### 🗑️ Remoção

| Aviso | Descrição |
|-------|-----------|
| **⚠️ DESTRUTIVO** | Este script remove **permanentemente** o Docker Desktop e **TODOS** os seus dados. |
| **💾 Dados perdidos** | Todas as imagens, containers, volumes, networks e configurações serão **perdidos permanentemente**. |
| **🔄 Reinicialização** | Após a remoção, é **altamente recomendado** reiniciar o Mac para garantir limpeza completa. |
| **📦 Backup manual** | Se você tiver dados importantes, faça backup antes de executar o script usando `docker save` ou exportando volumes. |
| **🔍 Comando docker** | Se o comando `docker` ainda existir após a remoção, pode ser de uma instalação via Homebrew CLI (não Docker Desktop). |
| **🔐 Permissões admin** | O script solicitará senha de administrador para remover componentes do sistema. |

## 🔍 Verificação

Após a execução, o script verifica:
- Se ainda existem processos do Docker em execução
- Se o comando `docker` ainda está disponível no PATH

## 🐳 Comandos Docker via Terminal

### Informações e Status

```bash
# Verificar versão do Docker
docker --version

# Informações detalhadas do sistema Docker
docker info

# Ver uso de recursos (CPU, memória, disco)
docker stats

# Ver uso de recursos de um container específico
docker stats <container_id>

# Ver logs do Docker Desktop
docker system events
```

### Imagens

```bash
# Listar todas as imagens
docker images
# ou
docker image ls

# Baixar uma imagem do Docker Hub
docker pull <nome_imagem>:<tag>
# Exemplo: docker pull nginx:latest

# Remover uma imagem
docker rmi <image_id>
# ou
docker image rm <image_id>

# Remover todas as imagens não utilizadas
docker image prune

# Remover todas as imagens (incluindo as utilizadas)
docker rmi $(docker images -q)

# Inspecionar uma imagem
docker inspect <image_id>

# Ver histórico de uma imagem
docker history <image_id>

# Criar uma tag para uma imagem
docker tag <image_id> <novo_nome>:<tag>
```

### Containers

```bash
# Listar containers em execução
docker ps

# Listar todos os containers (incluindo parados)
docker ps -a

# Criar e iniciar um container
docker run <image_name>
# Exemplo: docker run hello-world

# Criar um container em modo interativo
docker run -it <image_name> /bin/bash

# Criar um container em background (detached)
docker run -d <image_name>

# Criar um container com nome personalizado
docker run --name <nome_container> <image_name>

# Criar um container mapeando portas
docker run -p <porta_host>:<porta_container> <image_name>
# Exemplo: docker run -p 8080:80 nginx

# Criar um container mapeando volumes
docker run -v <diretorio_host>:<diretorio_container> <image_name>
# Exemplo: docker run -v /Users/usuario/data:/app/data <image_name>

# Iniciar um container parado
docker start <container_id>

# Parar um container em execução
docker stop <container_id>

# Reiniciar um container
docker restart <container_id>

# Pausar um container
docker pause <container_id>

# Despausar um container
docker unpause <container_id>

# Remover um container parado
docker rm <container_id>

# Remover um container em execução (força parada)
docker rm -f <container_id>

# Remover todos os containers parados
docker container prune

# Remover todos os containers
docker rm $(docker ps -aq)

# Executar comando em um container em execução
docker exec <container_id> <comando>
# Exemplo: docker exec <container_id> ls -la

# Entrar em um container em execução (modo interativo)
docker exec -it <container_id> /bin/bash
# ou
docker exec -it <container_id> /bin/sh

# Ver logs de um container
docker logs <container_id>

# Ver logs em tempo real (follow)
docker logs -f <container_id>

# Ver últimas N linhas dos logs
docker logs --tail 100 <container_id>

# Inspecionar um container
docker inspect <container_id>

# Ver processos em execução dentro de um container
docker top <container_id>

# Copiar arquivo do container para o host
docker cp <container_id>:<caminho_container> <caminho_host>

# Copiar arquivo do host para o container
docker cp <caminho_host> <container_id>:<caminho_container>
```

### Volumes

```bash
# Listar volumes
docker volume ls

# Criar um volume
docker volume create <nome_volume>

# Inspecionar um volume
docker volume inspect <nome_volume>

# Remover um volume
docker volume rm <nome_volume>

# Remover volumes não utilizados
docker volume prune

# Remover todos os volumes
docker volume rm $(docker volume ls -q)
```

### Networks

```bash
# Listar networks
docker network ls

# Criar uma network
docker network create <nome_network>

# Criar uma network com driver específico
docker network create --driver bridge <nome_network>

# Inspecionar uma network
docker network inspect <nome_network>

# Conectar um container a uma network
docker network connect <network_name> <container_id>

# Desconectar um container de uma network
docker network disconnect <network_name> <container_id>

# Remover uma network
docker network rm <network_name>

# Remover networks não utilizadas
docker network prune
```

### Docker Compose

```bash
# Iniciar serviços definidos no docker-compose.yml
docker compose up
# ou (versão antiga)
docker-compose up

# Iniciar em background
docker compose up -d

# Parar serviços
docker compose down

# Parar e remover volumes
docker compose down -v

# Ver logs dos serviços
docker compose logs

# Ver logs de um serviço específico
docker compose logs <service_name>

# Ver logs em tempo real
docker compose logs -f

# Listar containers dos serviços
docker compose ps

# Executar comando em um serviço
docker compose exec <service_name> <comando>

# Reconstruir imagens
docker compose build

# Reconstruir e iniciar
docker compose up --build

# Escalar um serviço
docker compose up --scale <service_name>=<numero>
```

### Limpeza e Manutenção

```bash
# Ver uso de disco do Docker
docker system df

# Ver uso detalhado de disco
docker system df -v

# Limpar tudo não utilizado (imagens, containers, networks, volumes)
docker system prune

# Limpar tudo incluindo volumes não utilizados
docker system prune -a --volumes

# Remover imagens não utilizadas
docker image prune -a

# Remover containers parados
docker container prune

# Remover volumes não utilizados
docker volume prune

# Remover networks não utilizadas
docker network prune
```

### Build de Imagens

```bash
# Construir uma imagem a partir de um Dockerfile
docker build -t <nome_imagem>:<tag> <diretorio>
# Exemplo: docker build -t minha-app:1.0 .

# Construir sem cache
docker build --no-cache -t <nome_imagem>:<tag> <diretorio>

# Construir especificando Dockerfile
docker build -f <caminho_dockerfile> -t <nome_imagem>:<tag> <diretorio>

# Construir com argumentos de build
docker build --build-arg <variavel>=<valor> -t <nome_imagem>:<tag> <diretorio>
```

### Utilitários

```bash
# Ver eventos do Docker em tempo real
docker events

# Exportar uma imagem para arquivo tar
docker save -o <arquivo.tar> <image_name>

# Importar uma imagem de arquivo tar
docker load -i <arquivo.tar>

# Exportar um container para arquivo tar
docker export -o <arquivo.tar> <container_id>

# Importar um container de arquivo tar
docker import <arquivo.tar> <nome_imagem>:<tag>

# Ver diferenças em um container
docker diff <container_id>

# Ver portas mapeadas de um container
docker port <container_id>

# Renomear um container
docker rename <container_antigo> <container_novo>
```

### Docker Hub

```bash
# Fazer login no Docker Hub
docker login

# Fazer logout do Docker Hub
docker logout

# Fazer push de uma imagem para o Docker Hub
docker push <usuario>/<nome_imagem>:<tag>
# Exemplo: docker push meuusuario/minha-app:1.0

# Buscar imagens no Docker Hub
docker search <termo>
# Exemplo: docker search nginx
```

## 📝 Notas

- O script usa `set -euo pipefail` para garantir execução segura
- Processos são encerrados de forma limpa antes da remoção
- Mensagens de log indicam o progresso de cada etapa
- Todos os comandos Docker funcionam após a instalação do Docker Desktop

## 🐛 Troubleshooting

### ⬇️ Problemas na Instalação

#### Docker não inicia após instalação
```bash
# Abrir Docker Desktop manualmente
open -a Docker

# Aguardar alguns minutos e verificar
docker --version
docker info
```

#### Erro do Homebrew
```bash
# Atualizar Homebrew
brew update

# Verificar instalação do Homebrew
brew doctor

# Reinstalar Docker Desktop via Homebrew
brew uninstall --cask docker
brew install --cask docker
```

#### Homebrew desinstala antes de instalar
Quando o Docker Desktop já está instalado via Homebrew e você executa o script novamente, o Homebrew primeiro desinstala a versão atual e depois instala a nova. Isso é comportamento normal e esperado do Homebrew. Você verá mensagens como:
- `==> Unlinking Binary`
- `==> Removing App '/Applications/Docker.app'`
- `==> Installing Cask docker-desktop`

Isso é normal e faz parte do processo de atualização/reinstalação.

#### Timeout na verificação
O Docker pode demorar para inicializar na primeira vez. Verifique manualmente:
```bash
# Verificar se Docker está rodando
docker ps

# Ver logs do Docker Desktop
tail -f ~/Library/Containers/com.docker.docker/Data/log/host/*.log
```

#### Problemas de permissão
```bash
# Verificar permissões do socket Docker
ls -la /var/run/docker.sock

# Se necessário, ajustar grupo do usuário
sudo dscl . -append /Groups/docker GroupMembership $(whoami)
```

### 🗑️ Problemas na Remoção

#### Processos do Docker ainda em execução
```bash
# Verificar processos
ps aux | grep -i docker

# Forçar encerramento
killall Docker
killall com.docker.backend
killall com.docker.hyperkit

# Se persistir, reiniciar o Mac
sudo reboot
```

#### Arquivos não removidos - "Operation not permitted"
Alguns arquivos em `~/Library/Containers/` podem estar protegidos pelo sistema macOS e não podem ser removidos imediatamente. O script agora tenta com `sudo` automaticamente, mas se ainda falhar:

```bash
# Verificar manualmente quais arquivos restaram
ls -la ~/Library/Containers/ | grep docker
ls -la ~/Library/Application\ Support/ | grep -i docker

# Tentar remover com sudo (pode pedir senha)
sudo rm -rf ~/Library/Containers/com.docker.docker
sudo rm -rf ~/Library/Application\ Support/Docker

# Se ainda falhar, reiniciar o Mac e tentar novamente
sudo reboot

# Após reiniciar, tentar novamente
sudo rm -rf ~/Library/Containers/com.docker.docker
```

**Nota:** Arquivos protegidos pelo sistema macOS geralmente podem ser removidos após reiniciar o Mac, pois o sistema libera as proteções quando o Docker não está mais em execução.

#### LaunchDaemons ainda carregados
```bash
# Verificar LaunchDaemons
sudo launchctl list | grep docker

# Descarregar manualmente
sudo launchctl bootout system /Library/LaunchDaemons/com.docker.vmnetd.plist
sudo launchctl bootout system /Library/LaunchDaemons/com.docker.socket.plist
```

#### Erro do Homebrew: "It seems there is already a Binary at '/usr/local/bin/hub-tool'"
Este erro aparece frequentemente durante instalação/remoção do Docker Desktop via Homebrew. É um conflito com o binário `hub-tool` (geralmente do GitHub CLI). **Este erro é inofensivo** e não afeta a instalação ou remoção do Docker Desktop. O script agora detecta e informa sobre isso automaticamente.

Se quiser resolver manualmente:

```bash
# Verificar se hub-tool existe
ls -la /usr/local/bin/hub-tool
ls -la /opt/homebrew/bin/hub-tool

# Se for do GitHub CLI, não remova. O erro é apenas informativo.
# O Docker Desktop será removido mesmo com esse aviso.

# Se quiser forçar remoção via Homebrew (cuidado!)
brew uninstall --cask docker --ignore-dependencies

# Ou remover manualmente o hub-tool se não for necessário
# (não recomendado se você usa GitHub CLI)
```

**Nota:** Este erro não impede a remoção do Docker Desktop. O script continua e remove todos os componentes necessários.

### 🔧 Problemas Gerais

#### Docker não responde
```bash
# Reiniciar Docker Desktop
osascript -e 'quit app "Docker"'
sleep 2
open -a Docker
```

#### Limpar cache do Docker
```bash
# Ver uso de disco
docker system df

# Limpar tudo não utilizado
docker system prune -a --volumes
```

#### Verificar saúde do Docker
```bash
# Informações do sistema
docker info

# Testar com container simples
docker run --rm hello-world
```

## 💡 Exemplos Práticos

### Exemplo 1: Executar um servidor web Nginx
```bash
# Baixar e executar Nginx na porta 8080
docker run -d -p 8080:80 --name meu-nginx nginx

# Acessar em: http://localhost:8080

# Ver logs
docker logs meu-nginx

# Parar e remover
docker stop meu-nginx
docker rm meu-nginx
```

### Exemplo 2: Executar um banco de dados MySQL
```bash
# Executar MySQL com senha root
docker run -d \
  --name meu-mysql \
  -e MYSQL_ROOT_PASSWORD=minhasenha \
  -p 3306:3306 \
  mysql:latest

# Conectar ao MySQL
docker exec -it meu-mysql mysql -uroot -p
```

### Exemplo 3: Desenvolver uma aplicação Node.js
```bash
# Criar Dockerfile
cat > Dockerfile << EOF
FROM node:18
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
EXPOSE 3000
CMD ["node", "index.js"]
EOF

# Construir imagem
docker build -t minha-app:1.0 .

# Executar container
docker run -d -p 3000:3000 --name minha-app minha-app:1.0
```

### Exemplo 4: Usar volumes para persistência
```bash
# Criar volume
docker volume create meus-dados

# Executar container com volume
docker run -d \
  --name meu-container \
  -v meus-dados:/data \
  nginx

# Verificar volume
docker volume inspect meus-dados
```

### Exemplo 5: Docker Compose para múltiplos serviços
```bash
# Criar docker-compose.yml
cat > docker-compose.yml << EOF
version: '3.8'
services:
  web:
    image: nginx
    ports:
      - "8080:80"
  db:
    image: mysql
    environment:
      MYSQL_ROOT_PASSWORD: senha123
    volumes:
      - db-data:/var/lib/mysql
volumes:
  db-data:
EOF

# Iniciar serviços
docker compose up -d

# Ver logs
docker compose logs

# Parar serviços
docker compose down
```

## 📚 Recursos Adicionais

- [Documentação oficial do Docker](https://docs.docker.com/)
- [Docker Hub](https://hub.docker.com/) - Repositório de imagens
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Best Practices do Docker](https://docs.docker.com/develop/dev-best-practices/)

## 📄 Licença

Este projeto é fornecido como está, sem garantias.
