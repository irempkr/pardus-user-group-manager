#!/bin/bash

# Grafiksel kullanıcı arayuzu (GUI)

# Zenity kurulumunu kontrol et
gui_check_dependencies() {
    if ! command -v zenity > /dev/null 2>&1; then
        show_error "Zenity bulunamadı."
        return 1
    fi

    if [[ -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" ]]; then
        show_error "Grafiksel masaustu ortami bulunamadı."
        return 1
    fi

    return 0
}

# Bilgilendirme penceresi
gui_message() {
    zenity --info \
        --title="$APP_NAME" \
        --text="$1" \
        --width=500
}

# Hata penceresi
gui_error() {
    zenity --error \
        --title="Hata" \
        --text="$1" \
        --width=500
}

# Onay penceresi
gui_confirm() {
    zenity --question \
        --title="İşlem Onayi" \
        --text="$1" \
        --ok-label="Evet" \
        --cancel-label="Hayır" \
        --width=500
}

# İşlem sonucunu grafiksel pencerede göster
gui_show_output() {
    local output
    local status

    output=$("$@" 2>&1)
    status=$?

    if [[ "$status" -eq 0 ]]; then
        printf '%s\n' "$output" | zenity --text-info \
            --title="İşlem Sonucu" \
            --width=650 \
            --height=450
    else
        gui_error "$output"
    fi

    return "$status"
}

# Kullanıcı adi al
gui_input_username() {
    zenity --entry \
        --title="Kullanıcı Bilgisi" \
        --text="Kullanıcı adini giriniz:" \
        --width=500
}

# Kullanıcı açıklamasi al
gui_input_fullname() {
    zenity --entry \
        --title="Kullanıcı Açıklamasi" \
        --text="Yeni açıklamayi giriniz:" \
        --width=500
}

# Girilen ismi dogrula
gui_validate_name() {
    local output

    if ! output=$(validate_name "$1" 2>&1); then
        gui_error "$output"
        return 1
    fi

    return 0
}

# Kullanıcı yonetimi alt menusu
gui_user_menu() {
    local choice
    local username
    local fullname

    while true; do
        choice=$(zenity --list \
            --title="Kullanıcı Yönetimi" \
            --text="Yapmak istediğiniz işlemi seçiniz:" \
            --column="No" \
            --column="İşlem" \
            --hide-column=1 \
            --print-column=1 \
            --width=650 \
            --height=400 \
            --ok-label="Seç" \
            --cancel-label="Geri" \
            "1" "Tüm kullanıcılari listele" \
            "2" "Normal kullanıcılari listele" \
            "3" "Kullanıcı bilgilerini göster" \
            "4" "Kullanıcı ekle" \
            "5" "Kullanıcı bilgilerini güncelle" \
            "6" "Kullanıcı sil" \
            "0" "Ana menuye dön") || return 0

        case "$choice" in
            1)
                gui_show_output list_users
                ;;

            2)
                gui_show_output list_normal_users
                ;;

            3)
                username=$(gui_input_username) || continue
                gui_validate_name "$username" || continue
                gui_show_output user_info "$username"
                ;;

            4)
                username=$(gui_input_username) || continue
                gui_validate_name "$username" || continue

                if gui_confirm "$username kullanıcısi oluşturulsun mu?"; then
                    gui_message "Deneme işlemi: Kullanıcı ekleme - $username"
                fi
                ;;

            5)
                username=$(gui_input_username) || continue
                gui_validate_name "$username" || continue
                fullname=$(gui_input_fullname) || continue

                if [[ -z "$fullname" ]]; then
                    gui_error "Açıklama bilgisi boş olamaz."
                    continue
                fi

                if gui_confirm "$username kullanıcısi güncellensin mi?"; then
                    gui_message "Deneme işlemi: $username - $fullname"
                fi
                ;;

            6)
                username=$(gui_input_username) || continue
                gui_validate_name "$username" || continue

                if gui_confirm "$username kullanıcısi silinsin mi?"; then
                    gui_message "Deneme işlemi: Kullanıcı silme - $username"
                fi
                ;;

            0)
                return 0
                ;;
        esac
    done
}

# Grafiksel ana menu
gui_main() {
    gui_check_dependencies || return 1

    local choice

    while true; do
        choice=$(zenity --list \
            --title="$APP_NAME" \
            --text="Yapmak istediğiniz işlemi seçiniz:" \
            --column="No" \
            --column="İşlem" \
            --hide-column=1 \
            --print-column=1 \
            --width=650 \
            --height=400 \
            --ok-label="Seç" \
            --cancel-label="Çıkış" \
            "1" "Kullanıcı Yönetimi" \
            "2" "Grup Yönetimi" \
            "3" "Grup Üyeliği Yönetimi" \
            "4" "Log Kayıtlarını Görüntüle" \
            "5" "Program Bilgileri" \
            "0" "Çıkış") || return 0

        case "$choice" in
            1)
                gui_user_menu
                ;;
            2)
                gui_message "Grup Yönetimi"
                ;;
            3)
                gui_message "Grup Üyeliği Yönetimi"
                ;;
            4)
                gui_message "Log Kayitlari"
                ;;
            5)
                gui_message "$APP_NAME - Sürüm $APP_VERSION"
                ;;
            0)
                return 0
                ;;
        esac
    done
}
