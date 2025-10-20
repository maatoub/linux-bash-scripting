#!/bin/bash

# Module de gestion des processus

# Liste des top processus
list_top_processes() {
    log_info "Top 5 processus par utilisation CPU:"
    ps aux --sort=-%cpu | head -6 | while read line; do
        log_info "  $line"
    done
    
    log_info "Top 5 processus par utilisation Mémoire:"
    ps aux --sort=-%mem | head -6 | while read line; do
        log_info "  $line"
    done
}

# Détection des processus zombies
find_zombie_processes() {
    local zombie_count=$(ps aux | awk '{if ($8=="Z") print $0}' | wc -l)
    
    if [[ $zombie_count -gt 0 ]]; then
        log_warning "Processus zombies détectés: $zombie_count"
        ps aux | awk '{if ($8=="Z") print "  PID: "$2" - "$11}'
        return 1
    else
        log_info "Aucun processus zombie détecté"
        return 0
    fi
}

# Fonction principale de monitoring des processus
run_process_monitoring() {
    log_info "Début du monitoring des processus..."
    
    list_top_processes
    find_zombie_processes
    
    log_success "Monitoring des processus terminé"
}
