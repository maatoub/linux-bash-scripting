#!/bin/bash

# Module de vérification des services système

# Vérification des services critiques
check_critical_services() {
    local failed_services=()
    
    for service in "${CRITICAL_SERVICES[@]}"; do
        if systemctl is-active --quiet "$service"; then
            log_info "Service $service: ACTIF"
        else
            log_error "Service $service: INACTIF"
            failed_services+=("$service")
        fi
    done
    
    if [[ ${#failed_services[@]} -gt 0 ]]; then
        log_critical "Services critiques en échec: ${failed_services[*]}"
        return 1
    fi
    
    log_success "Tous les services critiques sont opérationnels"
    return 0
}

# Fonction principale de monitoring des services
run_service_monitoring() {
    log_info "Début du monitoring des services..."
    
    check_critical_services
    local service_status=$?
    
    if [[ $service_status -eq 0 ]]; then
        log_success "Monitoring des services terminé"
    else
        log_error "Problèmes détectés dans les services"
    fi
    
    return $service_status
}
