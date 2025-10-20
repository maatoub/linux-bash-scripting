#!/bin/bash

# Configuration stricte
set -euo pipefail

# Chemins absolus
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

CONFIG_DIR="$SCRIPT_DIR/config"
LIB_DIR="$SCRIPT_DIR/lib"
LOG_DIR="$SCRIPT_DIR/logs"
REPORT_DIR="$SCRIPT_DIR/reports"

# Création des répertoires
mkdir -p "$LOG_DIR" "$REPORT_DIR"

# Chargement des configurations
source "$CONFIG_DIR/settings.conf"
source "$CONFIG_DIR/thresholds.conf"

# Chargement des modules
source "$LIB_DIR/logger.sh"
source "$LIB_DIR/system_monitor.sh"
source "$LIB_DIR/process_manager.sh"
source "$LIB_DIR/service_checker.sh"
source "$LIB_DIR/network_utils.sh"

# Variables globales
TEMP_DIR=""
CURRENT_REPORT=""

# Fonction de nettoyage
cleanup() {
    log_info "Nettoyage en cours..."
    if [[ -n "$TEMP_DIR" && -d "$TEMP_DIR" ]]; then
        rm -rf "$TEMP_DIR"
    fi
}

# Gestion des signaux
trap cleanup EXIT INT TERM

# Validation des prérequis
validate_prerequisites() {
    local missing_tools=()
    local required_tools=("bc" "awk" "grep" "systemctl")
    
    for tool in "${required_tools[@]}"; do
        if ! command -v "$tool" &> /dev/null; then
            missing_tools+=("$tool")
        fi
    done
    
    if [[ ${#missing_tools[@]} -gt 0 ]]; then
        log_error "Outils manquants: ${missing_tools[*]}"
        return 1
    fi
    
    log_success "Prérequis validés"
    return 0
}

# Fonction principale
main() {
    local start_time=$(date +%s)
    
    log_info "=== Démarrage de SysMonitor Pro ==="
    log_info "Serveur: $(hostname)"
    log_info "Utilisateur: $(whoami)"
    log_info "Date: $(date)"
    
    # Validation
    if ! validate_prerequisites; then
        log_critical "Échec de validation des prérequis"
        exit 1
    fi
    
    # Création répertoire temporaire
    TEMP_DIR=$(mktemp -d)
    log_info "Répertoire temporaire créé: $TEMP_DIR"
    
    # Génération du nom de rapport
    CURRENT_REPORT="$REPORT_DIR/system_report_$(date +%Y%m%d_%H%M%S).html"
    
    # Exécution des modules
    log_section "Monitoring Système"
    run_system_monitoring
    
    log_section "Monitoring des Processus"
    run_process_monitoring
    
    log_section "Monitoring des Services"
    run_service_monitoring
    
    log_section "Monitoring Réseau"
    run_network_monitoring
    
    # Génération du rapport
    log_section "Génération du Rapport"
    generate_system_report
    
    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    
    log_success "Monitoring terminé avec succès en ${duration}s"
    log_info "Rapport disponible: $CURRENT_REPORT"
}

# Point d'entrée
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
