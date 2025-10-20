#!/bin/bash

# Système de logging pour SysMonitor Pro

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m'

# Fonction de log principale
log_with_level() {
    local level="$1"
    local message="$2"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local log_file="${LOG_DIR}/sysmonitor.log"
    
    # Format du message
    local log_entry="[$timestamp] [$level] $message"
    
    # Écriture dans le fichier de log
    echo "$log_entry" >> "$log_file"
    
    # Affichage coloré dans le terminal
    case "$level" in
        "INFO") echo -e "${GREEN}[INFO]${NC} $message" >&2 ;;
        "WARNING") echo -e "${YELLOW}[WARNING]${NC} $message" >&2 ;;
        "ERROR") echo -e "${RED}[ERROR]${NC} $message" >&2 ;;
        "CRITICAL") echo -e "${PURPLE}[CRITICAL]${NC} $message" >&2 ;;
        *) echo "[$level] $message" >&2 ;;
    esac
}

# Fonctions de log simplifiées
log_info() { log_with_level "INFO" "$1"; }
log_warning() { log_with_level "WARNING" "$1"; }
log_error() { log_with_level "ERROR" "$1"; }
log_critical() { log_with_level "CRITICAL" "$1"; }
log_success() { log_with_level "INFO" "✅ $1"; }

# Log de section
log_section() {
    local section="$1"
    log_info " "
    log_info "=== $section ==="
}

# Initialisation des logs
init_logging() {
    mkdir -p "$LOG_DIR"
    log_info "Système de logging initialisé"
}
