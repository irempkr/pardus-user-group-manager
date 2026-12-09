#!/bin/bash

# Grafiksel kullanici arayuzu (GUI)

# Zenity kurulumunu kontrol et
gui_check_dependencies() {
    if ! command -v zenity > /dev/null 2>&1; then
        show_error "Zenity bulunamadi."
        return 1
    fi

    if [[ -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" ]]; then
        show_error "Grafiksel masaustu ortami bulunamadi."
        return 1
    fi

    return 0
}

# Bilgilendirme penceresi
gui_message() {
    zenity --info \
        --title="$APP_NAME" \
        --text="$1" \
        --width=400
}

# Hata penceresi
gui_error() {
    zenity --error \
        --title="Hata" \
        --text="$1" \
        --width=400
}

# Onay penceresi
gui_confirm() {
    zenity --question \
        --title="Islem Onayi" \
        --text="$1" \
        --ok-label="Evet" \
        --cancel-label="Hayir" \
        --width=400
}

# Grafiksel ana menu
gui_main() {
    gui_check_dependencies || return 1

    local choice

    while true; do
        choice=$(zenity --list \
            --title="$APP_NAME" \
            --text="Yapmak istediginiz islemi seciniz:" \
            --column="No" \
            --column="Islem" \
            --hide-column=1 \
            --print-column=1 \
            --width=550 \
            --height=400 \
            --ok-label="Sec" \
            --cancel-label="Cikis" \
            "1" "Kullanici Yonetimi" \
            "2" "Grup Yonetimi" \
            "3" "Grup Uyeligi Yonetimi" \
            "4" "Log Kayitlarini Goruntule" \
            "5" "Program Bilgileri" \
            "0" "Cikis") || return 0

        case "$choice" in
            1)
                gui_message "Kullanici Yonetimi"
                ;;
            2)
                gui_message "Grup Yonetimi"
                ;;
            3)
                gui_message "Grup Uyeligi Yonetimi"
                ;;
            4)
                gui_message "Log Kayitlari"
                ;;
            5)
                gui_message "$APP_NAME - Surum $APP_VERSION"
                ;;
            0)
                return 0
                ;;
        esac
    done
}
