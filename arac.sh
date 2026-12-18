#!/bin/bash

# Kullanici ve Grup Yonetim Paneli
# Pardus Linux Donem Projesi

# Projenin ana dizinini belirle
BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)" || exit 1

# Config dosyasini kontrol et
if [[ ! -r "$BASE_DIR/config.conf" ]]; then
    echo "HATA: Config dosyasi okunamadi." >&2
    exit 1
fi

# Yapilandirma ayarlarini yukle
# shellcheck source=config.conf
source "$BASE_DIR/config.conf" || exit 1

# Log dosyasinin tam yolunu belirle
if [[ "$LOG_FILE" != /* ]]; then
    LOG_FILE="$BASE_DIR/$LOG_FILE"
fi

# Ortak modulleri yukle
# shellcheck source=lib/logging.sh
source "$BASE_DIR/lib/logging.sh" || exit 1

# shellcheck source=lib/common.sh
source "$BASE_DIR/lib/common.sh" || exit 1

# shellcheck source=lib/users.sh
source "$BASE_DIR/lib/users.sh" || exit 1

# shellcheck source=lib/groups.sh
source "$BASE_DIR/lib/groups.sh" || exit 1

# Raporlama modulunu yukle
# shellcheck source=lib/reports.sh
source "$BASE_DIR/lib/reports.sh" || exit 1
# Cron modulunu yukle
# shellcheck source=lib/cron.sh
source "$BASE_DIR/lib/cron.sh" || exit 1
# CLI arayuzunu yukle
# shellcheck source=interfaces/cli.sh
source "$BASE_DIR/interfaces/cli.sh" || exit 1

# TUI arayuzunu yukle
# shellcheck source=interfaces/tui.sh
source "$BASE_DIR/interfaces/tui.sh" || exit 1

# GUI arayuzunu yukle
# shellcheck source=interfaces/gui.sh
source "$BASE_DIR/interfaces/gui.sh" || exit 1

# Log sistemini baslat
if ! init_log; then
    echo "HATA: Log sistemi baslatilamadi." >&2
    exit 1
fi

log_info "Program baslatildi. Surum: $APP_VERSION"
# Temel sistem bagimliliklarini kontrol et
check_dependencies || exit 1
# Arayuz secimi
case "${1-}" in
    --cli)
        shift
        log_info "CLI arayuzu baslatildi."
        cli_main "$@"
        ;;

    --gui)
        if [[ $# -ne 1 ]]; then
            show_error "Kullanim: ./arac.sh --gui"
            exit 1
        fi

        log_info "GUI arayuzu baslatildi."
        gui_main
        ;;

    --tui)
        if [[ $# -ne 1 ]]; then
            show_error "Kullanim: ./arac.sh --tui"
            exit 1
        fi

        log_info "TUI arayuzu baslatildi."
        tui_main
        ;;

    *)
        if [[ $# -eq 0 && "$DEFAULT_INTERFACE" == "tui" ]]; then
            log_info "Varsayilan TUI arayuzu baslatildi."
            tui_main

        elif [[ $# -eq 0 && "$DEFAULT_INTERFACE" == "gui" ]]; then
            log_info "Varsayilan GUI arayuzu baslatildi."
            gui_main

        else
            cli_main "$@"
        fi
        ;;
esac
