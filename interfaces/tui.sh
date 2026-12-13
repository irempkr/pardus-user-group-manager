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

# Metin sonucunu pencerede goster
tui_show_output() {
    local output
    local status

    output=$("$@" 2>&1)
    status=$?

    if [[ "$status" -eq 0 ]]; then
        whiptail \
            --title "Islem Sonucu" \
            --ok-button "Tamam" \
            --scrolltext \
            --msgbox "$output" 22 78
    else
        tui_message "$output"
    fi

    return "$status"
}
# Islem yonlendirme yardimcisi
tui_run_action() {
    local action="${1:-}"

    if [[ $# -eq 0 ]]; then
        tui_message "Gecersiz islem."
        return 1
    fi

    shift

    case "$action" in
        add_user|delete_user|add_group|delete_group|lock_user|unlock_user|add_users_from_csv)
            if [[ $# -ne 1 ]]; then
                tui_message "Gecersiz parametre sayisi."
                return 1
            fi
            ;;

        update_user|add_user_to_group|remove_user_from_group)
            if [[ $# -ne 2 ]]; then
                tui_message "Gecersiz parametre sayisi."
                return 1
            fi
            ;;

        cron_add_report)
            if [[ $# -ne 0 && $# -ne 2 ]]; then
                tui_message "Gecersiz parametre sayisi."
                return 1
            fi
            ;;

        cron_list_reports|cron_remove_report)
            if [[ $# -ne 0 ]]; then
                tui_message "Gecersiz parametre sayisi."
                return 1
            fi
            ;;

        *)
            tui_message "Gecersiz islem."
            return 1
            ;;
    esac

    tui_show_output "$action" "$@"
}
# Kullanici adi al
tui_input_username() {
    whiptail \
        --title "Kullanici Bilgisi" \
        --ok-button "Tamam" \
        --cancel-button "Iptal" \
        --inputbox "Kullanici adini giriniz:" \
        10 60 \
        3>&1 1>&2 2>&3
}

# Kullanici adini arayuzde dogrula
tui_validate_username() {
    local output

    if ! output=$(validate_name "$1" 2>&1); then
        tui_message "$output"
        return 1
    fi

    return 0
}

# Kullanici aciklamasi al
tui_input_fullname() {
    whiptail \
        --title "Kullanici Aciklamasi" \
        --ok-button "Tamam" \
        --cancel-button "Iptal" \
        --inputbox "Yeni aciklamayi giriniz:" \
        10 65 \
        3>&1 1>&2 2>&3
}

# Grup adi al
tui_input_groupname() {
    whiptail \
        --title "Grup Bilgisi" \
        --ok-button "Tamam" \
        --cancel-button "Iptal" \
        --inputbox "Grup adini giriniz:" \
        10 60 \
        3>&1 1>&2 2>&3
}

# Grup adini arayuzde dogrula
tui_validate_groupname() {
    local output

    if ! output=$(validate_name "$1" 2>&1); then
        tui_message "$output"
        return 1
    fi

    return 0
}

# Islem onayi al
tui_confirm() {
    local message="$1"

    whiptail \
        --title "Islem Onayi" \
        --yes-button "Evet" \
        --no-button "Hayir" \
        --defaultno \
        --yesno "$message" 12 65
}

# Kullanici yonetimi menusu
tui_user_menu() {
    local choice
    local username
    local fullname
    local csv_file

    while true; do
        choice=$(whiptail \
            --title "Kullanici Yonetimi" \
            --ok-button "Sec" \
            --cancel-button "Geri" \
            --menu "Yapmak istediginiz islemi seciniz:" \
            23 75 10 \
            "1" "Tum kullanicilari listele" \
            "2" "Normal kullanicilari listele" \
            "3" "Kullanici bilgilerini goster" \
            "4" "Kullanici ekle" \
            "5" "Kullanici bilgilerini guncelle" \
            "6" "Kullanici sil" \
            "7" "Kullanici parolasini kilitle" \
            "8" "Kullanici parola kilidini ac" \
            "9" "CSV ile toplu kullanici olustur" \
            "0" "Ana menuye don" \
            3>&1 1>&2 2>&3) || return 0

        case "$choice" in
            1)
                tui_show_output list_users
                ;;

            2)
                tui_show_output list_normal_users
                ;;

            3)
                username=$(tui_input_username) || continue
                tui_show_output user_info "$username"
                ;;

            4)
                username=$(tui_input_username) || continue
                tui_validate_username "$username" || continue

                if tui_confirm "$username kullanicisi olusturulsun mu?"; then
                    tui_run_action add_user "$username"
                fi
                ;;

            5)
                username=$(tui_input_username) || continue
                tui_validate_username "$username" || continue
                fullname=$(tui_input_fullname) || continue

                if [[ -z "$fullname" ]]; then
                    tui_message "Aciklama bilgisi bos olamaz."
                    continue
                fi

                if tui_confirm "$username kullanicisi guncellensin mi?"; then
                    tui_run_action update_user "$username" "$fullname"
                fi
                ;;

            6)
                username=$(tui_input_username) || continue
                tui_validate_username "$username" || continue

                if tui_confirm "$username kullanicisi silinsin mi?"; then
                    tui_run_action delete_user "$username"
                fi
                ;;

            7)
                username=$(tui_input_username) || continue
                tui_validate_username "$username" || continue

                if tui_confirm "$username kullanicisinin parolasi kilitlensin mi?"; then
                    tui_run_action lock_user "$username"
                fi
                ;;

            8)
                username=$(tui_input_username) || continue
                tui_validate_username "$username" || continue

                if tui_confirm "$username kullanicisinin parola kilidi acilsin mi?"; then
                    tui_run_action unlock_user "$username"
                fi
                ;;

            9)
                csv_file=$(tui_input_csv_file) || continue

                if [[ -z "$csv_file" ]]; then
                    tui_message "CSV dosya yolu bos olamaz."
                    continue
                fi

                if [[ ! -f "$csv_file" || ! -r "$csv_file" ]]; then
                    tui_message "CSV dosyasi bulunamadi veya okunamiyor."
                    continue
                fi

                if tui_confirm "$csv_file dosyasindan kullanicilar olusturulsun mu?"; then
                    tui_run_action add_users_from_csv "$csv_file"
                fi
                ;;

            0)
                return 0
                ;;
        esac
    done
}
# Grup yonetimi menusu
tui_group_menu() {
    local choice
    local groupname

    while true; do
        choice=$(whiptail \
            --title "Grup Yonetimi" \
            --ok-button "Sec" \
            --cancel-button "Geri" \
            --menu "Yapmak istediginiz islemi seciniz:" \
            20 75 8 \
            "1" "Tum gruplari listele" \
            "2" "Grup bilgilerini goster" \
            "3" "Grup ekle" \
            "4" "Grup sil" \
            "0" "Ana menuye don" \
            3>&1 1>&2 2>&3) || return 0

        case "$choice" in
            1)
                tui_show_output list_groups
                ;;

            2)
                groupname=$(tui_input_groupname) || continue
                tui_validate_groupname "$groupname" || continue
                tui_show_output group_info "$groupname"
                ;;

            3)
                groupname=$(tui_input_groupname) || continue
                tui_validate_groupname "$groupname" || continue

                if tui_confirm "$groupname grubu olusturulsun mu?"; then
                    tui_run_action add_group "$groupname"
                fi
                ;;

            4)
                groupname=$(tui_input_groupname) || continue
                tui_validate_groupname "$groupname" || continue

                if tui_confirm "$groupname grubu silinsin mi?"; then
                    tui_run_action delete_group "$groupname"
                fi
                ;;

            0)
                return 0
                ;;
        esac
    done
}

# Grup uyeligi yonetimi menusu
tui_membership_menu() {
    local choice
    local username
    local groupname

    while true; do
        choice=$(whiptail \
            --title "Grup Uyeligi Yonetimi" \
            --ok-button "Sec" \
            --cancel-button "Geri" \
            --menu "Yapmak istediginiz islemi seciniz:" \
            20 75 8 \
            "1" "Kullanicinin gruplarini listele" \
            "2" "Kullaniciyi gruba ekle" \
            "3" "Kullaniciyi gruptan cikar" \
            "0" "Ana menuye don" \
            3>&1 1>&2 2>&3) || return 0

        case "$choice" in
            1)
                username=$(tui_input_username) || continue
                tui_validate_username "$username" || continue
                tui_show_output user_groups "$username"
                ;;

            2)
                username=$(tui_input_username) || continue
                tui_validate_username "$username" || continue

                groupname=$(tui_input_groupname) || continue
                tui_validate_groupname "$groupname" || continue

                if tui_confirm "$username kullanicisi $groupname grubuna eklensin mi?"; then
                    tui_run_action add_user_to_group "$username" "$groupname"
                fi
                ;;

            3)
                username=$(tui_input_username) || continue
                tui_validate_username "$username" || continue

                groupname=$(tui_input_groupname) || continue
                tui_validate_groupname "$groupname" || continue

                if tui_confirm "$username kullanicisi $groupname grubundan cikarilsin mi?"; then
                    tui_run_action remove_user_from_group "$username" "$groupname"
                fi
                ;;

            0)
                return 0
                ;;
        esac
    done
}

# Log kayitlarini goruntule
tui_show_logs() {
    local log_file="${LOG_FILE:-logs/arac.log}"
    local output

    if [[ ! -f "$log_file" ]]; then
        tui_message "Log dosyasi bulunamadi."
        return 1
    fi

    if [[ ! -r "$log_file" ]]; then
        tui_message "Log dosyasi okunamiyor."
        return 1
    fi

    if [[ ! -s "$log_file" ]]; then
        tui_message "Henuz log kaydi bulunmuyor."
        return 0
    fi

    if ! output=$(tail -n 100 -- "$log_file" 2>&1); then
        tui_message "Log kayitlari okunamadi: $output"
        return 1
    fi

    whiptail \
        --title "Log Kayitlari - Son 100 Satir" \
        --ok-button "Tamam" \
        --scrolltext \
        --msgbox "$output" 24 80
}

# Program bilgilerini goruntule
tui_show_about() {
    local info

    printf -v info '%s\n\nSurum: %s\nPlatform: Pardus Linux\nArayuz: Whiptail (TUI)\n\nLinux Dersi Donem Projesi\n\nKullanici, grup ve uyelik yonetimi\nLog kayit sistemi\nCLI ve TUI arayuzleri' \
        "$APP_NAME" "$APP_VERSION"

    whiptail \
        --title "Program Bilgileri" \
        --ok-button "Tamam" \
        --msgbox "$info" 20 75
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
            22 75 9 \
            "1" "Kullanici Yonetimi" \
            "2" "Grup Yonetimi" \
            "3" "Grup Uyeligi Yonetimi" \
            "4" "Log Kayitlarini Goruntule" \
            "5" "Program Bilgileri" \
            "6" "Raporlama Islemleri" \
            "7" "Zamanlanmis Raporlama (Cron)" \
            "0" "Cikis" \
            3>&1 1>&2 2>&3)

        status=$?

        if [[ "$status" -ne 0 ]]; then
            return 0
        fi

        case "$choice" in
            1)
                tui_user_menu
                ;;

            2)
                tui_group_menu
                ;;

            3)
                tui_membership_menu
                ;;

            4)
                tui_show_logs
                ;;

            5)
                tui_show_about
                ;;

            6)
                tui_report_menu
                ;;

            7)
                tui_cron_menu
                ;;

            0)
                return 0
                ;;
        esac
    done
}
# Raporlama menusu
tui_report_menu() {
    local choice

    while true; do
        choice=$(whiptail \
            --title "Raporlama Islemleri" \
            --ok-button "Sec" \
            --cancel-button "Geri" \
            --menu "Rapor turunu seciniz:" \
            22 75 9 \
            "1" "Kullanici raporu" \
            "2" "Oturum acma uygunlugu raporu" \
            "3" "Hesap durumlari raporu" \
            "4" "Kilitli hesaplar raporu" \
            "5" "Sudo grubu uyelik raporu" \
            "6" "Mevcut kullanici sudo yetki raporu" \
            "7" "Genel kullanici raporu" \
            "0" "Ana menuye don" \
            3>&1 1>&2 2>&3) || return 0

        case "$choice" in
            1)
                tui_show_output report_users
                ;;

            2)
                tui_show_output report_login_users
                ;;

            3)
                tui_show_output report_account_status
                ;;

            4)
                tui_show_output report_locked_users
                ;;

            5)
                tui_show_output report_sudo_users
                ;;

            6)
                tui_show_output report_current_sudo
                ;;

            7)
                tui_show_output report_all
                ;;

            0)
                return 0
                ;;
        esac
    done
}
# CSV dosya yolunu al
tui_input_csv_file() {
    whiptail \
        --title "CSV Dosyasi" \
        --ok-button "Tamam" \
        --cancel-button "Iptal" \
        --inputbox "CSV dosyasinin yolunu giriniz:" \
        12 75 \
        3>&1 1>&2 2>&3
}
# Cron raporlama saatini al
tui_input_cron_hour() {
    whiptail \
        --title "Raporlama Saati" \
        --ok-button "Tamam" \
        --cancel-button "Iptal" \
        --inputbox "Saat giriniz (0-23):" \
        10 60 "${CRON_REPORT_HOUR:-8}" \
        3>&1 1>&2 2>&3
}

# Cron raporlama dakikasini al
tui_input_cron_minute() {
    whiptail \
        --title "Raporlama Dakikasi" \
        --ok-button "Tamam" \
        --cancel-button "Iptal" \
        --inputbox "Dakika giriniz (0-59):" \
        10 60 "${CRON_REPORT_MINUTE:-0}" \
        3>&1 1>&2 2>&3
}

# Cron zaman bilgisini dogrula
tui_validate_cron_time() {
    local output

    if ! output=$(cron_validate_time "$1" "$2" 2>&1); then
        tui_message "$output"
        return 1
    fi

    return 0
}
# Zamanlanmis raporlama menusu
tui_cron_menu() {
    local choice
    local hour
    local minute

    while true; do
        choice=$(whiptail \
            --title "Zamanlanmis Raporlama" \
            --ok-button "Sec" \
            --cancel-button "Geri" \
            --menu "Yapmak istediginiz islemi seciniz:" \
            20 75 8 \
            "1" "Zamanlanmis gorevleri listele" \
            "2" "Varsayilan saatte gorev ekle" \
            "3" "Ozel saatte gorev ekle" \
            "4" "Raporlama gorevini kaldir" \
            "0" "Ana menuye don" \
            3>&1 1>&2 2>&3) || return 0

        case "$choice" in
            1)
                tui_run_action cron_list_reports
                ;;

            2)
                if tui_confirm "Her gun ${CRON_REPORT_HOUR:-8}:${CRON_REPORT_MINUTE:-0} saatinde rapor olusturulsun mu?"; then
                    tui_run_action cron_add_report
                fi
                ;;

            3)
                hour=$(tui_input_cron_hour) || continue
                minute=$(tui_input_cron_minute) || continue

                tui_validate_cron_time "$hour" "$minute" || continue

                if tui_confirm "Her gun $hour:$minute saatinde rapor olusturulsun mu?"; then
                    tui_run_action cron_add_report "$hour" "$minute"
                fi
                ;;

            4)
                if tui_confirm "Zamanlanmis raporlama gorevi kaldirilsin mi?"; then
                    tui_run_action cron_remove_report
                fi
                ;;

            0)
                return 0
                ;;
        esac
    done
}
