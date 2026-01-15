#!/usr/bin/env bash
set -eo pipefail

# remove-and-install.sh
# Remove e/ou instala Docker Desktop no macOS via Homebrew

log() { printf "\n==> %s\n" "$*"; }
warn() { printf "\n[!] %s\n" "$*"; }
ok() { printf "\n[OK] %s\n" "$*"; }

show_help() {
  cat << EOF
Uso: $0 [OPÇÕES]

Script para remover e/ou instalar Docker Desktop no macOS.

OPÇÕES:
  -r, --remove-only    Apenas remove o Docker Desktop (não instala)
  -i, --install-only   Apenas instala o Docker Desktop (não remove)
  -h, --help          Mostra esta mensagem de ajuda

Por padrão (sem opções), o script remove e depois instala o Docker Desktop.

EXEMPLOS:
  $0                  # Remove e instala Docker Desktop
  $0 --remove-only    # Apenas remove Docker Desktop
  $0 -r               # Apenas remove Docker Desktop (forma curta)
  $0 --install-only   # Apenas instala Docker Desktop
  $0 -i               # Apenas instala Docker Desktop (forma curta)
EOF
}

REMOVE_ONLY=false
INSTALL_ONLY=false

while [[ $# -gt 0 ]]; do
  case $1 in
    -r|--remove-only)
      REMOVE_ONLY=true
      shift
      ;;
    -i|--install-only)
      INSTALL_ONLY=true
      shift
      ;;
    -h|--help)
      show_help
      exit 0
      ;;
    *)
      warn "Opção desconhecida: $1"
      show_help
      exit 1
      ;;
  esac
done

if [[ "$REMOVE_ONLY" == "true" && "$INSTALL_ONLY" == "true" ]]; then
  warn "Não é possível usar --remove-only e --install-only ao mesmo tempo"
  show_help
  exit 1
fi

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Este script é para macOS (Darwin)."
  exit 1
fi

ARCH=$(uname -m)
if [[ "$ARCH" == "arm64" ]]; then
  IS_APPLE_SILICON=true
  ARCH_NAME="Apple Silicon (M1/M2/M3)"
  HOMEBREW_PREFIX="/opt/homebrew"
elif [[ "$ARCH" == "x86_64" ]]; then
  IS_APPLE_SILICON=false
  ARCH_NAME="Intel"
  HOMEBREW_PREFIX="/usr/local"
else
  IS_APPLE_SILICON=false
  ARCH_NAME="Desconhecida ($ARCH)"
  HOMEBREW_PREFIX="/opt/homebrew"
fi

log "Detectando sistema: macOS $(sw_vers -productVersion) - $ARCH_NAME ($ARCH)"

if [[ $EUID -eq 0 ]]; then
  echo ""
  warn "❌ ERRO: Este script não deve ser executado como root (sudo)."
  warn ""
  warn "O Homebrew não funciona quando executado como root por questões de segurança."
  warn "O script solicitará senha de administrador automaticamente quando necessário."
  warn ""
  warn "Execute sem sudo:"
  warn "  ./scripts/remove-and-install.sh"
  warn ""
  exit 1
fi

remove_docker() {
  log "=== INICIANDO REMOÇÃO DO DOCKER DESKTOP ==="
  
  log "Fechando processos do Docker (se existirem)"
  osascript -e 'tell application "Docker" to quit' >/dev/null 2>&1 || true
  sleep 2

  pkill -f "Docker" >/dev/null 2>&1 || true
  pkill -f "com.docker" >/dev/null 2>&1 || true
  pkill -f "vpnkit" >/dev/null 2>&1 || true
  pkill -f "hyperkit" >/dev/null 2>&1 || true

  log "Verificando se Docker foi instalado via Homebrew"
  if command -v brew >/dev/null 2>&1; then
    if brew list --cask docker >/dev/null 2>&1; then
      log "Removendo Docker Desktop via Homebrew"
      brew uninstall --cask docker 2>&1 | grep -v "Error:" || {
        warn "Homebrew reportou erros durante desinstalação (pode ser normal)"
        warn "Continuando com remoção manual..."
      }
      sleep 1
    fi
  fi

  log "Removendo Docker.app"
  if [[ -d "/Applications/Docker.app" ]]; then
    sudo rm -rf "/Applications/Docker.app"
    ok "Docker.app removido"
  else
    warn "Docker.app não encontrado em /Applications"
  fi

  log "Criando pasta de backup de preferências (se existirem)"
  BACKUP_DIR="$HOME/docker-desktop-removal-backup-$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$BACKUP_DIR"

  USER_PATHS=(
    "$HOME/Library/Containers/com.docker.docker"
    "$HOME/Library/Application Support/Docker"
    "$HOME/Library/Group Containers/group.com.docker"
    "$HOME/Library/Logs/Docker"
    "$HOME/Library/Preferences/com.docker.docker.plist"
    "$HOME/Library/Saved Application State/com.docker.docker.savedState"
    "$HOME/.docker"
  )

  log "Removendo resíduos no seu usuário"
  for p in "${USER_PATHS[@]}"; do
    if [[ -e "$p" ]]; then
      if [[ "$p" == *".plist" ]]; then
        cp -a "$p" "$BACKUP_DIR/" >/dev/null 2>&1 || true
        warn "Backup: $(basename "$p") -> $BACKUP_DIR/"
      fi
      
      if rm -rf "$p" 2>/dev/null; then
        ok "Removido: $p"
      elif sudo rm -rf "$p" 2>/dev/null; then
        ok "Removido (com sudo): $p"
      elif [[ "$p" == *"Library/Containers"* ]] && [[ -d "$p" ]]; then
        warn "Tentando remover conteúdo interno de: $p"
        if sudo find "$p" -mindepth 1 -delete 2>/dev/null; then
          if sudo rmdir "$p" 2>/dev/null; then
            ok "Removido (conteúdo interno primeiro): $p"
          else
            warn "Conteúdo removido, mas diretório ainda existe: $p"
            warn "Este diretório pode estar protegido pelo sistema macOS."
            warn "Tente remover manualmente após reiniciar o Mac."
          fi
        else
          warn "Não foi possível remover: $p"
          warn "Este arquivo está protegido pelo sistema macOS (SIP/Container Manager)."
          warn "Soluções:"
          warn "  1. Reiniciar o Mac e tentar novamente"
          warn "  2. Remover manualmente após reiniciar: sudo rm -rf '$p'"
          warn "  3. Se persistir, pode ser necessário desabilitar temporariamente o SIP"
        fi
      else
        warn "Não foi possível remover: $p (pode estar em uso ou protegido)"
      fi
    else
      warn "Não encontrado: $p"
    fi
  done

  log "Removendo componentes privilegiados (pode pedir senha)"
  SYS_PATHS=(
    "/Library/PrivilegedHelperTools/com.docker.vmnetd"
    "/Library/PrivilegedHelperTools/com.docker.socket"
    "/Library/LaunchDaemons/com.docker.vmnetd.plist"
    "/Library/LaunchDaemons/com.docker.socket.plist"
  )

  for p in "${SYS_PATHS[@]}"; do
    if [[ -e "$p" ]]; then
      sudo rm -rf "$p"
      ok "Removido: $p"
    else
      warn "Não encontrado: $p"
    fi
  done

  log "Removendo socket antigo (se existir)"
  if [[ -S "/var/run/docker.sock" || -e "/var/run/docker.sock" ]]; then
    sudo rm -rf "/var/run/docker.sock"
    ok "Removido: /var/run/docker.sock"
  else
    warn "Não encontrado: /var/run/docker.sock"
  fi

  log "Tentando descarregar LaunchDaemons (se ainda estiverem carregados)"
  sudo launchctl bootout system "/Library/LaunchDaemons/com.docker.vmnetd.plist" >/dev/null 2>&1 || true
  sudo launchctl bootout system "/Library/LaunchDaemons/com.docker.socket.plist" >/dev/null 2>&1 || true

  log "Verificando se ainda existe algum processo do Docker"
  if pgrep -fl "Docker|com.docker|vpnkit|hyperkit" >/dev/null 2>&1; then
    warn "Ainda há processos relacionados ao Docker:"
    pgrep -fl "Docker|com.docker|vpnkit|hyperkit" || true
    warn "Talvez seja necessário reiniciar o Mac para limpar tudo."
  else
    ok "Nenhum processo relevante encontrado"
  fi

  log "Checando binários docker no PATH"
  if command -v docker >/dev/null 2>&1; then
    warn "O comando 'docker' ainda existe em: $(command -v docker)"
    warn "Isso pode ser do Homebrew ou de outra instalação (não é o Docker Desktop)."
  else
    ok "'docker' não encontrado no PATH"
  fi

  log "Verificando conflitos com hub-tool (se instalado via Homebrew)"
  HUB_TOOL_FOUND=false
  if [[ -f "/opt/homebrew/bin/hub-tool" ]]; then
    HUB_TOOL_FOUND=true
    warn "hub-tool encontrado em /opt/homebrew/bin/hub-tool (Apple Silicon)"
  elif [[ -f "/usr/local/bin/hub-tool" ]]; then
    HUB_TOOL_FOUND=true
    warn "hub-tool encontrado em /usr/local/bin/hub-tool (Intel)"
  fi
  
  if [[ "$HUB_TOOL_FOUND" == "true" ]]; then
    warn "Se houve erro do Homebrew relacionado a hub-tool, isso é normal"
    warn "e não afeta a remoção do Docker Desktop."
    warn "O hub-tool pode ser de outra instalação (ex: GitHub CLI)."
  fi

  log "Verificando arquivos restantes que podem precisar de atenção"
  REMAINING_FILES=0
  for p in "${USER_PATHS[@]}"; do
    if [[ -e "$p" ]]; then
      if [[ $REMAINING_FILES -eq 0 ]]; then
        warn "Alguns arquivos ainda existem e podem precisar de remoção manual:"
      fi
      echo "  - $p"
      REMAINING_FILES=$((REMAINING_FILES + 1))
    fi
  done

  if [[ $REMAINING_FILES -gt 0 ]]; then
    warn "Total de arquivos restantes: $REMAINING_FILES"
    warn "Esses arquivos podem estar protegidos pelo sistema macOS."
    warn "Soluções:"
    warn "  1. Reiniciar o Mac e tentar novamente"
    warn "  2. Remover manualmente após reiniciar"
    warn "  3. Se persistir, pode ser necessário desabilitar temporariamente o SIP (System Integrity Protection)"
  fi

  log "Remoção finalizada"
  echo "Backup (se houve): $BACKUP_DIR"
  if [[ $REMAINING_FILES -gt 0 ]]; then
    echo "⚠️  ATENÇÃO: Alguns arquivos não puderam ser removidos. Reinicie o Mac e tente novamente se necessário."
  else
    echo "✅ Recomendado: reiniciar o Mac para finalizar a limpeza."
  fi
}

install_docker() {
  log "=== INICIANDO INSTALAÇÃO DO DOCKER DESKTOP ==="
  
  log "Verificando se Docker já está instalado"
  DOCKER_INSTALLED=false
  DOCKER_VIA_HOMEBREW=false

  if [[ -d "/Applications/Docker.app" ]]; then
    DOCKER_INSTALLED=true
    ok "Docker Desktop encontrado em /Applications/Docker.app"
    
    if command -v brew >/dev/null 2>&1; then
      if brew list --cask docker >/dev/null 2>&1; then
        DOCKER_VIA_HOMEBREW=true
        ok "Docker Desktop foi instalado via Homebrew"
      fi
    fi
  fi

  if command -v docker >/dev/null 2>&1; then
    DOCKER_PATH=$(command -v docker)
    if [[ "$DOCKER_INSTALLED" == "false" ]]; then
      warn "Comando 'docker' encontrado em: $DOCKER_PATH"
      warn "Isso pode ser do Homebrew CLI (não Docker Desktop)"
      warn "Este script instala o Docker Desktop completo"
    fi
  fi

  if [[ "$DOCKER_INSTALLED" == "true" ]]; then
    if [[ "$DOCKER_VIA_HOMEBREW" == "true" ]]; then
      warn "Docker Desktop já está instalado via Homebrew"
      read -p "Deseja reinstalar/atualizar? (s/N): " -n 1 -r
      echo
      if [[ ! $REPLY =~ ^[Ss]$ ]]; then
        log "Instalação cancelada"
        log "Para atualizar manualmente: brew upgrade --cask docker"
        return 0
      fi
    else
      warn "Docker Desktop encontrado, mas não foi instalado via Homebrew"
      read -p "Deseja reinstalar via Homebrew? (s/N): " -n 1 -r
      echo
      if [[ ! $REPLY =~ ^[Ss]$ ]]; then
        log "Instalação cancelada"
        return 0
      fi
    fi
  fi

  log "Verificando se Homebrew está instalado"
  if ! command -v brew >/dev/null 2>&1; then
    warn "Homebrew não encontrado. Instalando Homebrew..."
    
    if [[ "$IS_APPLE_SILICON" == "true" ]]; then
      ok "Detectado Apple Silicon - Homebrew será instalado em $HOMEBREW_PREFIX"
    else
      ok "Detectado Intel - Homebrew será instalado em $HOMEBREW_PREFIX"
    fi
    
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    
    if [[ -f "/opt/homebrew/bin/brew" ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
      ok "Homebrew instalado em /opt/homebrew (Apple Silicon)"
    elif [[ -f "/usr/local/bin/brew" ]]; then
      eval "$(/usr/local/bin/brew shellenv)"
      ok "Homebrew instalado em /usr/local (Intel)"
    else
      warn "Homebrew instalado, mas não foi possível configurar o ambiente"
      warn "Execute manualmente: eval \"\$($HOMEBREW_PREFIX/bin/brew shellenv)\""
    fi
  else
    BREW_PATH=$(command -v brew)
    BREW_PREFIX=$(brew --prefix 2>/dev/null || echo "desconhecido")
    ok "Homebrew já está instalado em: $BREW_PREFIX"
    
    if [[ "$IS_APPLE_SILICON" == "true" ]] && [[ "$BREW_PREFIX" != "/opt/homebrew" ]]; then
      warn "Apple Silicon detectado, mas Homebrew está em $BREW_PREFIX"
      warn "Recomendado usar Homebrew em /opt/homebrew para melhor compatibilidade"
    fi
  fi

  log "Atualizando Homebrew"
  brew update

  log "Instalando Docker Desktop via Homebrew Cask"
  if [[ "$IS_APPLE_SILICON" == "true" ]]; then
    ok "Instalando versão ARM64 (Apple Silicon) do Docker Desktop"
  else
    ok "Instalando versão Intel do Docker Desktop"
  fi
  warn "Nota: Se Docker já estiver instalado, Homebrew irá reinstalá-lo (isso é normal)"
  warn "Pode aparecer um erro sobre 'hub-tool' - isso é inofensivo e não afeta a instalação"

  INSTALL_LOG="/tmp/docker-install-$$.log"
  brew install --cask docker 2>&1 | tee "$INSTALL_LOG"
  INSTALL_EXIT_CODE=${PIPESTATUS[0]}

  HUB_TOOL_ERROR=false
  if grep -qi "hub-tool" "$INSTALL_LOG" 2>/dev/null; then
    HUB_TOOL_ERROR=true
    warn "Erro relacionado a hub-tool detectado (isso é inofensivo e não afeta a instalação)"
  fi

  if [[ $INSTALL_EXIT_CODE -eq 0 ]]; then
    ok "Instalação via Homebrew concluída"
  elif [[ "$HUB_TOOL_ERROR" == "true" ]]; then
    warn "Homebrew reportou erro, mas foi apenas relacionado a hub-tool"
    warn "Verificando se Docker Desktop foi instalado mesmo assim..."
  else
    warn "Erro durante instalação (código: $INSTALL_EXIT_CODE). Verificando status..."
  fi

  rm -f "$INSTALL_LOG"

  log "Aguardando instalação concluir..."
  sleep 3

  if [[ -d "/Applications/Docker.app" ]]; then
    ok "Docker Desktop instalado com sucesso em /Applications/Docker.app"
    
    if [[ "$IS_APPLE_SILICON" == "true" ]]; then
      ok "Versão ARM64 (Apple Silicon) instalada e otimizada para M1/M2/M3"
    fi
    
    if command -v brew >/dev/null 2>&1; then
      if brew list --cask docker >/dev/null 2>&1; then
        DOCKER_VERSION=$(brew info --cask docker 2>/dev/null | grep -i "version" | head -1 || echo "versão não disponível")
        ok "Versão instalada via Homebrew: $DOCKER_VERSION"
      fi
    fi
    
    if [[ "$HUB_TOOL_ERROR" == "true" ]]; then
      ok "Instalação concluída com sucesso (erro do hub-tool foi ignorado)"
    fi
  else
    warn "Docker.app não encontrado após instalação"
    if [[ "$HUB_TOOL_ERROR" == "true" ]]; then
      warn "Nota: O erro do hub-tool não deveria impedir a instalação"
    fi
    warn "Verifique se houve erros durante a instalação do Homebrew"
    warn "Tente executar manualmente: brew install --cask docker"
    return 1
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
}

if [[ "$REMOVE_ONLY" == "true" ]]; then
  remove_docker
elif [[ "$INSTALL_ONLY" == "true" ]]; then
  install_docker
else
  remove_docker
  echo ""
  log "Aguardando 2 segundos antes de iniciar instalação..."
  sleep 2
  install_docker
fi

log "Processo finalizado"
