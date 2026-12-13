#!/bin/bash

# Zamanlanmis raporlama fonksiyonlari

cron_check_dependencies() {
    if ! command -v crontab > /dev/null 2>&1; then
        show_error "Crontab komutu bulunamadi."
        return 1
    fi

    return 0
}

cron_validate_time() {
    local hour="${1:-}"
    local minute="${2:-}"

    if [[ ! "$hour" =~ ^[0-9]{1,2}$ ||
          ! "$minute" =~ ^[0-9]{1,2}$ ]]; then
        show_error "Saat ve dakika sayisal olmalidir."
        return 1
    fi

    if (( 10#$hour > 23 || 10#$minute > 59 )); then
        show_error "Gecersiz saat veya dakika."
        return 1
    fi

    return 0
}

cron_read_tasks() {
    local output

    cron_check_dependencies || return 1

    if output=$(LC_ALL=C crontab -l 2>&1); then
        printf '%s\n' "$output"
    elif [[ "$output" == "no crontab for $(id -un)" ]]; then
        return 0
    else
        show_error "Crontab okunamadi: $output"
        return 1
    fi
}
# Projeye ait zamanlanmis raporlari listele
cron_list_reports() {
    local tasks
    local marker="# pardus-user-group-manager-report"

    tasks=$(cron_read_tasks) || return 1

    echo "ZAMANLANMIS RAPORLAMA GOREVLERI"
    echo "========================================"

    if [[ "$tasks" != *"$marker"* ]]; then
        echo "Zamanlanmis raporlama gorevi bulunamadi."
        return 0
    fi

    printf '%s\n' "$tasks" | grep -F -- "$marker"
}

# Zamanlanmis raporlama gorevi ekle
# Zamanlanmis raporlama gorevi ekle
cron_add_report() {
    local LC_ALL=C
    local hour
    local minute
    local tasks
    local entry
    local marker="# pardus-user-group-manager-report"
    local report_file
    local error_file

    case "$#" in
        0)
            hour="${CRON_REPORT_HOUR:-8}"
            minute="${CRON_REPORT_MINUTE:-0}"
            ;;

        2)
            hour="$1"
            minute="$2"
            ;;

        *)
            show_error "Gecersiz Cron parametre sayisi."
            return 1
            ;;
    esac

    cron_validate_time "$hour" "$minute" || return 1

    tasks=$(cron_read_tasks) || return 1

    if [[ "$tasks" == *"$marker"* ]]; then
        show_error "Zamanlanmis raporlama gorevi zaten mevcut."
        return 1
    fi

    report_file="${CRON_REPORT_FILE:-logs/cron_report.log}"
    error_file="${CRON_ERROR_FILE:-logs/cron_error.log}"

    [[ "$report_file" == /* ]] || report_file="$BASE_DIR/$report_file"
    [[ "$error_file" == /* ]] || error_file="$BASE_DIR/$error_file"

    if [[ ! "$BASE_DIR" =~ ^/[a-zA-Z0-9_./-]+$ ||
          ! "$report_file" =~ ^/[a-zA-Z0-9_./-]+$ ||
          ! "$error_file" =~ ^/[a-zA-Z0-9_./-]+$ ]]; then
        show_error "Cron icin desteklenmeyen dosya yolu."
        return 1
    fi

    if ! (
        umask 077
        mkdir -p -- "$(dirname -- "$report_file")" \
                    "$(dirname -- "$error_file")" &&
        touch -- "$report_file" "$error_file"
    ); then
        show_error "Cron log dosyalari hazirlanamadi."
        return 1
    fi

    hour=$((10#$hour))
    minute=$((10#$minute))

    entry="$minute $hour * * * /bin/bash \"$BASE_DIR/arac.sh\" --cli report users >> \"$report_file\" 2>> \"$error_file\" $marker"

    if (
        set -o pipefail

        {
            if [[ -n "$tasks" ]]; then
                printf '%s\n' "$tasks"
            fi

            printf '%s\n' "$entry"
        } | crontab -
    ); then
        show_success "Zamanlanmis raporlama gorevi eklendi."
        printf 'Rapor saati: %02d:%02d\n' "$hour" "$minute"
    else
        show_error "Cron gorevi eklenemedi."
        return 1
    fi
}
# Zamanlanmis raporlama gorevini kaldir
cron_remove_report() {
    local tasks
    local marker="# pardus-user-group-manager-report"

    tasks=$(cron_read_tasks) || return 1

    if [[ "$tasks" != *"$marker"* ]]; then
        show_error "Kaldirilacak raporlama gorevi bulunamadi."
        return 1
    fi

    if (
        set -o pipefail

        printf '%s\n' "$tasks" |
            awk -v marker="$marker" 'index($0, marker) == 0' |
            crontab -
    ); then
        show_success "Zamanlanmis raporlama gorevi kaldirildi."
    else
        show_error "Cron gorevi kaldirilamadi."
        return 1
    fi
}
