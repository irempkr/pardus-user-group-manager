#!/bin/bash

# Log kayit fonksiyonlari

# Log dosyasini hazirla
init_log() {
    local log_file="${LOG_FILE:-logs/arac.log}"

    (
        umask 077
        mkdir -p -- "$(dirname -- "$log_file")" || return 1
        touch -- "$log_file" || return 1
    )
}

# Log dosyasina kayit ekle
write_log() {
    local level="${1:-INFO}"
    local message="${2:-}"
    local log_file="${LOG_FILE:-logs/arac.log}"
    local timestamp

    timestamp=$(date '+%Y-%m-%d %H:%M:%S') || return 1

    message="${message//$'\n'/ }"
    message="${message//$'\r'/ }"

    init_log || return 1

    printf '[%s] [%s] %s\n' \
        "$timestamp" "$level" "$message" >> "$log_file"
}

# Bilgi kaydi
log_info() {
    write_log "INFO" "$*"
}

# Hata kaydi
log_error() {
    write_log "ERROR" "$*"
}

# Uyari kaydi
log_warning() {
    write_log "WARNING" "$*"
}
