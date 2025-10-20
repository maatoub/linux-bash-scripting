#!/bin/bash

# Module de monitoring système

declare -gA SYSTEM_METRICS=()

# Surveillance CPU
monitor_cpu_usage() {
    echo "🔍 Monitoring CPU..." >&2
    local cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk -F'id,' '{split($1, parts, ","); print parts[4]}' | awk '{print $1}')
    cpu_usage=${cpu_usage%.*}
    local cpu_usage_percent=$((100 - cpu_usage))
    
    SYSTEM_METRICS["cpu_usage"]=$cpu_usage_percent
    
    if [[ $cpu_usage_percent -gt $CPU_CRITICAL ]]; then
        log_critical "Utilisation CPU CRITIQUE: ${cpu_usage_percent}%"
        return 2
    elif [[ $cpu_usage_percent -gt $CPU_WARNING ]]; then
        log_warning "Utilisation CPU ÉLEVÉE: ${cpu_usage_percent}%"
        return 1
    else
        log_info "Utilisation CPU: ${cpu_usage_percent}%"
        return 0
    fi
}

# Surveillance mémoire
monitor_memory_usage() {
    echo "🔍 Monitoring Mémoire..." >&2
    local mem_info=$(free | grep Mem)
    local total_mem=$(echo $mem_info | awk '{print $2}')
    local used_mem=$(echo $mem_info | awk '{print $3}')
    local memory_usage=$((used_mem * 100 / total_mem))
    
    SYSTEM_METRICS["memory_usage"]=$memory_usage
    SYSTEM_METRICS["memory_total"]=$total_mem
    SYSTEM_METRICS["memory_used"]=$used_mem
    
    log_info "Utilisation Mémoire: ${memory_usage}%"
    
    if [[ $memory_usage -gt $MEMORY_CRITICAL ]]; then
        log_critical "Utilisation Mémoire CRITIQUE: ${memory_usage}%"
        return 2
    elif [[ $memory_usage -gt $MEMORY_WARNING ]]; then
        log_warning "Utilisation Mémoire ÉLEVÉE: ${memory_usage}%"
        return 1
    fi
    
    return 0
}

# Surveillance espace disque
monitor_disk_space() {
    echo "🔍 Monitoring Disque..." >&2
    local critical_partitions=()
    local warning_partitions=()
    
    while IFS= read -r line; do
        if [[ $line == /dev/* ]]; then
            local partition=$(echo $line | awk '{print $1}')
            local usage=$(echo $line | awk '{print $5}' | sed 's/%//')
            local mount_point=$(echo $line | awk '{print $6}')
            
            SYSTEM_METRICS["disk_${mount_point//\//_}"]=$usage
            
            if [[ $usage -gt $DISK_CRITICAL ]]; then
                critical_partitions+=("$partition ($usage%)")
            elif [[ $usage -gt $DISK_WARNING ]]; then
                warning_partitions+=("$partition ($usage%)")
            else
                log_info "Partition $partition: $usage%"
            fi
        fi
    done < <(df -h | tail -n +2)
    
    if [[ ${#critical_partitions[@]} -gt 0 ]]; then
        log_critical "Espace disque CRITIQUE: ${critical_partitions[*]}"
        return 2
    fi
    
    if [[ ${#warning_partitions[@]} -gt 0 ]]; then
        log_warning "Espace disque ÉLEVÉ: ${warning_partitions[*]}"
        return 1
    fi
    
    log_success "Espace disque: Normal"
    return 0
}

# Surveillance load average
monitor_system_load() {
    echo "🔍 Monitoring Load Average..." >&2
    local load_avg=$(uptime | awk -F'load average:' '{print $2}')
    local load_1=$(echo $load_avg | awk -F, '{print $1}' | sed 's/ //g')
    
    SYSTEM_METRICS["load_1"]=$load_1
    
    local cpu_cores=$(nproc)
    local load_critical=$cpu_cores
    
    if (( $(echo "$load_1 > $load_critical" | bc -l 2>/dev/null || echo "0") )); then
        log_critical "Load Average CRITIQUE: $load_1"
        return 2
    elif (( $(echo "$load_1 > $cpu_cores * 0.7" | bc -l 2>/dev/null || echo "0") )); then
        log_warning "Load Average ÉLEVÉ: $load_1"
        return 1
    else
        log_info "Load Average: $load_1"
        return 0
    fi
}

# Fonction principale de monitoring système
run_system_monitoring() {
    log_info "Début du monitoring système..."
    
    monitor_cpu_usage
    local cpu_status=$?
    
    monitor_memory_usage
    local memory_status=$?
    
    monitor_disk_space
    local disk_status=$?
    
    monitor_system_load
    local load_status=$?
    
    # Statut global
    local global_status=$((cpu_status + memory_status + disk_status + load_status))
    
    if [[ $global_status -ge 6 ]]; then
        log_critical "État du système: CRITIQUE"
    elif [[ $global_status -ge 3 ]]; then
        log_warning "État du système: DÉGRADÉ"
    else
        log_success "État du système: NORMAL"
    fi
    
    return $global_status
}
