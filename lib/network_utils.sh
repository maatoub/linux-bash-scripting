#!/bin/bash

# Module d'utilitaires réseau

# Test de connectivité internet
check_network_connectivity() {
    local test_hosts=("8.8.8.8" "google.com")
    local failed_hosts=()
    
    for host in "${test_hosts[@]}"; do
        if ping -c 2 -W 2 "$host" &> /dev/null; then
            log_info "Connectivité vers $host: OK"
        else
            log_error "Connectivité vers $host: ÉCHEC"
            failed_hosts+=("$host")
        fi
    done
    
    if [[ ${#failed_hosts[@]} -gt 0 ]]; then
        log_critical "Problèmes de connectivité vers: ${failed_hosts[*]}"
        return 1
    fi
    
    log_success "Connectivité internet: OK"
    return 0
}

# Surveillance des interfaces réseau
monitor_network_interfaces() {
    log_info "État des interfaces réseau:"
    
    local active_interfaces=()
    
    while IFS= read -r line; do
        if [[ $line =~ ^[0-9]+:\ [a-zA-Z0-9]+: ]]; then
            local interface=$(echo "$line" | awk '{print $2}' | sed 's/://')
            local state=$(echo "$line" | grep -o "state [A-Z]*" | awk '{print $2}')
            
            if [[ "$state" == "UP" ]]; then
                log_info "  $interface: ACTIVE ($state)"
                active_interfaces+=("$interface")
            else
                log_warning "  $interface: INACTIVE ($state)"
            fi
        fi
    done < <(ip link show)
    
    log_info "Interfaces actives: ${active_interfaces[*]}"
    return 0
}

# Scan des ports ouverts
check_open_ports() {
    log_info "Ports en écoute:"
    ss -tuln | grep LISTEN | head -10 | while read line; do
        log_info "  $line"
    done
}

# Fonction principale de monitoring réseau
run_network_monitoring() {
    log_info "Début du monitoring réseau..."
    
    check_network_connectivity
    local connectivity_status=$?
    
    monitor_network_interfaces
    check_open_ports
    
    if [[ $connectivity_status -gt 0 ]]; then
        log_warning "Problèmes réseau détectés"
        return 1
    else
        log_success "État réseau: NORMAL"
        return 0
    fi
}
