#!/bin/bash

# Terminal tabanli kullanici arayuzu (TUI)

# Whiptail kurulumunu kontrol et
tui_check_dependencies() {
    if ! command -v whiptail > /dev/null 2>&1; then
        show_error "Whiptail bulunamadi."
        return 1
    fi

    if [[ ! -t 0 || ! -t 1 ]]; then
        show_error "TUI icin etkilesimli terminal gereklidir."
        return 1
    fi

    return 0
}

# Bilgilendirme penceresi
tui_message() {
    local message="$1"

    whiptail \
        --title "$APP_NAME" \
        --ok-button "Tamam" \
        --msgbox "$message" 12 65
}

# Ana menu
tui_main() {
    tui_check_dependencies || return 1

    local choice
    local status

    while true; do
        choice=$(whiptail \
            --title "$APP_NAME" \
            --backtitle "Pardus Linux - Surum $APP_VERSION" \
            --ok-button "Sec" \
            --cancel-button "Cikis" \
            --menu "Yapmak istediginiz islemi seciniz:" \
            20 75 8 \
            "1" "Kullanici Yonetimi" \
            "2" "Grup Yonetimi" \
            "3" "Grup Uyeligi Yonetimi" \
            "4" "Log Kayitlarini Goruntule" \
            "5" "Program Bilgileri" \
            "0" "Cikis" \
            3>&1 1>&2 2>&3)

        status=$?

        if [[ "$status" -ne 0 ]]; then
            return 0
        fi

        case "$choice" in
            1)
                tui_message "Kullanici yonetimi menusu hazirlaniyor."
                ;;

            2)
                tui_message "Grup yonetimi menusu hazirlaniyor."
                ;;

            3)
                tui_message "Grup uyeligi menusu hazirlaniyor."
                ;;

            4)
                tui_message "Log goruntuleme menusu hazirlaniyor."
                ;;

            5)
                tui_message "Program surumu: $APP_VERSION"
                ;;

            0)
                return 0
                ;;
        esac
    done
}

