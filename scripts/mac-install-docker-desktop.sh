#!/usr/bin/env bash
set -euo pipefail

# install-docker-desktop.sh
# Instala Docker Desktop no macOS via Homebrew

log() { printf "\n==> %s\n" "$*"; }
warn() { printf "\n[!] %s\n" "$*"; }
ok() { printf "\n[OK] %s\n" "$*"; }

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Este script é para macOS (Darwin)."
  exit 1
fi

log "Verificando se Docker já está instalado"
if command -v docker >/dev/null 2>&1; then
  DOCKER_PATH=$(command -v docker)
  if [[ "$DOCKER_PATH" == *"Docker.app"* ]] || [[ -d "/Applications/Docker.app" ]]; then
    warn "Docker Desktop já está instalado em: $DOCKER_PATH"
    read -p "Deseja reinstalar? (s/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Ss]$ ]]; then
      log "Instalação cancelada"
      exit 0
    fi
  else
    warn "Docker encontrado em: $DOCKER_PATH (pode ser do Homebrew CLI)"
    warn "Este script instala o Docker Desktop completo"
  fi
fi

log "Verificando se Homebrew está instalado"
if ! command -v brew >/dev/null 2>&1; then
  warn "Homebrew não encontrado. Instalando Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  
  if [[ -f "/opt/homebrew/bin/brew" ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -f "/usr/local/bin/brew" ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
  
  ok "Homebrew instalado"
else
  ok "Homebrew já está instalado"
fi

log "Atualizando Homebrew"
brew update

log "Instalando Docker Desktop via Homebrew Cask"
brew install --cask docker

log "Aguardando instalação concluir..."
sleep 3

if [[ -d "/Applications/Docker.app" ]]; then
  ok "Docker Desktop instalado com sucesso"
else
  warn "Docker.app não encontrado após instalação"
  exit 1
fi

log "Abrindo Docker Desktop pela primeira vez"
open -a Docker

log "Aguardando Docker Desktop inicializar (isso pode levar alguns minutos)..."
warn "Aguarde até que o Docker Desktop esteja totalmente iniciado"
warn "Você verá o ícone da baleia na barra de menu quando estiver pronto"

log "Verificando se Docker está funcionando"
MAX_WAIT=120
WAIT_COUNT=0

while [ $WAIT_COUNT -lt $MAX_WAIT ]; do
  if docker info >/dev/null 2>&1; then
    ok "Docker está funcionando!"
    docker --version
    break
  fi
  sleep 2
  WAIT_COUNT=$((WAIT_COUNT + 2))
  if [ $((WAIT_COUNT % 10)) -eq 0 ]; then
    printf "."
  fi
done

if [ $WAIT_COUNT -ge $MAX_WAIT ]; then
  warn "Timeout aguardando Docker inicializar"
  warn "Por favor, verifique manualmente se o Docker Desktop está rodando"
  warn "Execute: open -a Docker"
else
  log "Testando Docker com 'docker run hello-world'"
  if docker run --rm hello-world >/dev/null 2>&1; then
    ok "Docker está funcionando corretamente!"
  else
    warn "Docker instalado, mas teste falhou. Verifique manualmente."
  fi
fi

log "Instalação concluída"
echo ""
echo "Para iniciar o Docker Desktop manualmente:"
echo "  open -a Docker"
echo ""
echo "Para verificar a versão:"
echo "  docker --version"
echo ""
