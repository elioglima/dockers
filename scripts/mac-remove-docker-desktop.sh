#!/usr/bin/env bash
set -euo pipefail

# remove-docker-desktop.sh
# Remove Docker Desktop + resíduos comuns no macOS

log() { printf "\n==> %s\n" "$*"; }
warn() { printf "\n[!] %s\n" "$*"; }
ok() { printf "\n[OK] %s\n" "$*"; }

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Este script é para macOS (Darwin)."
  exit 1
fi

log "Fechando processos do Docker (se existirem)"
# Tenta sair de forma mais "limpa" primeiro
osascript -e 'tell application "Docker" to quit' >/dev/null 2>&1 || true
sleep 2

# Mata processos remanescentes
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

# Lista de arquivos/pastas do usuário (sem sudo)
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
    # Faz backup apenas de plist (pequeno e útil)
    if [[ "$p" == *".plist" ]]; then
      cp -a "$p" "$BACKUP_DIR/" >/dev/null 2>&1 || true
      warn "Backup: $(basename "$p") -> $BACKUP_DIR/"
    fi
    rm -rf "$p"
    ok "Removido: $p"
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
if [[ -f "/usr/local/bin/hub-tool" ]] || [[ -f "/opt/homebrew/bin/hub-tool" ]]; then
  warn "hub-tool encontrado. Se houve erro do Homebrew relacionado a hub-tool,"
  warn "isso é normal e não afeta a remoção do Docker Desktop."
  warn "O hub-tool pode ser de outra instalação (ex: GitHub CLI)."
fi

log "Finalizado"
echo "Backup (se houve): $BACKUP_DIR"
echo "Recomendado: reiniciar o Mac para finalizar a limpeza."
