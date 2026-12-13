#!/bin/bash

# Grafiksel kullanıcı arayüzü (GUI)

# Zenity kurulumunu kontrol et
gui_check_dependencies() {
    if ! command -v zenity > /dev/null 2>&1; then
        show_error "Zenity bulunamadı."
        return 1
    fi

    if [[ -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" ]]; then
        show_error "Grafiksel masaüstü ortamı bulunamadı."
        return 1
    fi

    return 0
}

# Bilgilendirme penceresi
gui_message() {
    zenity --info \
        --title="$APP_NAME" \
        --text="$1" \
        --no-markup \
        --width=500
}

# Hata penceresi
gui_error() {
    zenity --error \
        --title="Hata" \
        --text="$1" \
        --no-markup \
        --width=500
}

# Onay penceresi
gui_confirm() {
    zenity --question \
        --title="İşlem Onayı" \
        --text="$1" \
        --no-markup \
        --ok-label="Evet" \
        --cancel-label="Hayır" \
        --default-cancel \
        --width=500
}

# İşlem sonucunu göster
gui_show_output() {
    local output
    local status

    output=$("$@" 2>&1)
    status=$?

    if [[ "$status" -eq 0 ]]; then
        if [[ -z "$output" ]]; then
            output="İşlem başarıyla tamamlandı."
        fi

        printf '%s\n' "$output" | zenity \
            --text-info \
            --title="İşlem Sonucu" \
            --width=750 \
            --height=450 \
            --ok-label="Kapat"
    else
        if [[ -z "$output" ]]; then
            output="İşlem tamamlanamadı."
        fi

        gui_error "$output"
    fi

    return "$status"
}

# Kullanıcı adı al
gui_input_username() {
    zenity --entry \
        --title="Kullanıcı Bilgisi" \
        --text="Kullanıcı adını giriniz:" \
        --width=500
}

# Kullanıcı açıklaması al
gui_input_fullname() {
    zenity --entry \
        --title="Kullanıcı Açıklaması" \
        --text="Yeni açıklamayı giriniz:" \
        --width=500
}

# Grup adı al
gui_input_groupname() {
    zenity --entry \
        --title="Grup Bilgisi" \
        --text="Grup adını giriniz:" \
        --width=500
}

# Girilen ismi doğrula
gui_validate_name() {
    local output

    if ! output=$(validate_name "$1" 2>&1); then
        gui_error "$output"
        return 1
    fi

    return 0
}

# Kullanıcı yönetimi alt menüsü
# Ortak islem yonlendirmesi
# Islem yonlendirme yardimcisi
# Islem yonlendirme yardimcisi
gui_run_action() {
    local action="${1:-}"

    if [[ $# -eq 0 ]]; then
        gui_error "Geçersiz işlem."
        return 1
    fi

    shift

    case "$action" in
        add_user|delete_user|add_group|delete_group|lock_user|unlock_user|add_users_from_csv)
            if [[ $# -ne 1 ]]; then
                gui_error "Geçersiz parametre sayısı."
                return 1
            fi
            ;;

        update_user|add_user_to_group|remove_user_from_group)
            if [[ $# -ne 2 ]]; then
                gui_error "Geçersiz parametre sayısı."
                return 1
            fi
            ;;

        cron_add_report)
            if [[ $# -ne 0 && $# -ne 2 ]]; then
                gui_error "Geçersiz parametre sayısı."
                return 1
            fi
            ;;

        cron_list_reports|cron_remove_report)
            if [[ $# -ne 0 ]]; then
                gui_error "Geçersiz parametre sayısı."
                return 1
            fi
            ;;

        *)
            gui_error "Geçersiz işlem."
            return 1
            ;;
    esac

    gui_show_output "$action" "$@"
}
gui_user_menu() {
    local choice
    local username
    local fullname
    local csv_file

    while true; do
        choice=$(zenity --list \
            --title="Kullanıcı Yönetimi" \
            --text="Yapmak istediğiniz işlemi seçiniz:" \
            --column="No" \
            --column="İşlem" \
            --hide-column=1 \
            --print-column=1 \
            --width=700 \
            --height=500 \
            --ok-label="Seç" \
            --cancel-label="Geri" \
            "1" "Tüm kullanıcıları listele" \
            "2" "Normal kullanıcıları listele" \
            "3" "Kullanıcı bilgilerini göster" \
            "4" "Kullanıcı ekle" \
            "5" "Kullanıcı bilgilerini güncelle" \
            "6" "Kullanıcı sil" \
            "7" "Kullanıcı parolasını kilitle" \
            "8" "Kullanıcı parola kilidini aç" \
            "9" "CSV ile toplu kullanıcı oluştur" \
            "0" "Ana menüye dön") || return 0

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

                if gui_confirm "$username kullanıcısı oluşturulsun mu?"; then
                    gui_run_action add_user "$username"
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

                if gui_confirm "$username kullanıcısı güncellensin mi?"; then
                    gui_run_action update_user "$username" "$fullname"
                fi
                ;;

            6)
                username=$(gui_input_username) || continue
                gui_validate_name "$username" || continue

                if gui_confirm "$username kullanıcısı silinsin mi?"; then
                    gui_run_action delete_user "$username"
                fi
                ;;

            7)
                username=$(gui_input_username) || continue
                gui_validate_name "$username" || continue

                if gui_confirm "$username kullanıcısının parolası kilitlensin mi?"; then
                    gui_run_action lock_user "$username"
                fi
                ;;

            8)
                username=$(gui_input_username) || continue
                gui_validate_name "$username" || continue

                if gui_confirm "$username kullanıcısının parola kilidi açılsın mı?"; then
                    gui_run_action unlock_user "$username"
                fi
                ;;

            9)
                csv_file=$(gui_input_csv) || continue

                if [[ ! -f "$csv_file" || ! -r "$csv_file" ]]; then
                    gui_error "CSV dosyası bulunamadı veya okunamıyor."
                    continue
                fi

                if gui_confirm "Seçilen CSV dosyasından kullanıcılar oluşturulsun mu?

$csv_file"; then
                    gui_run_action add_users_from_csv "$csv_file"
                fi
                ;;

            0)
                return 0
                ;;
        esac
    done
}

# Grup yönetimi alt menüsü
gui_group_menu() {
    local choice
    local groupname

    while true; do
        choice=$(zenity --list \
            --title="Grup Yönetimi" \
            --text="Yapmak istediğiniz işlemi seçiniz:" \
            --column="No" \
            --column="İşlem" \
            --hide-column=1 \
            --print-column=1 \
            --width=650 \
            --height=400 \
            --ok-label="Seç" \
            --cancel-label="Geri" \
            "1" "Tüm grupları listele" \
            "2" "Grup bilgilerini göster" \
            "3" "Grup ekle" \
            "4" "Grup sil" \
            "0" "Ana menüye dön") || return 0

        case "$choice" in
            1)
                gui_show_output list_groups
                ;;

            2)
                groupname=$(gui_input_groupname) || continue
                gui_validate_name "$groupname" || continue
                gui_show_output group_info "$groupname"
                ;;

            3)
                groupname=$(gui_input_groupname) || continue
                gui_validate_name "$groupname" || continue

                if gui_confirm "$groupname grubu oluşturulsun mu?"; then
                    gui_run_action add_group "$groupname"
                fi
                ;;

            4)
                groupname=$(gui_input_groupname) || continue
                gui_validate_name "$groupname" || continue

                if gui_confirm "$groupname grubu silinsin mi?"; then
                    gui_run_action delete_group "$groupname"
                fi
                ;;

            0)
                return 0
                ;;
        esac
    done
}

# Grup üyeliği yönetimi alt menüsü
gui_membership_menu() {
    local choice
    local username
    local groupname

    while true; do
        choice=$(zenity --list \
            --title="Grup Üyeliği Yönetimi" \
            --text="Yapmak istediğiniz işlemi seçiniz:" \
            --column="No" \
            --column="İşlem" \
            --hide-column=1 \
            --print-column=1 \
            --width=650 \
            --height=400 \
            --ok-label="Seç" \
            --cancel-label="Geri" \
            "1" "Kullanıcının gruplarını listele" \
            "2" "Kullanıcıyı gruba ekle" \
            "3" "Kullanıcıyı gruptan çıkar" \
            "0" "Ana menüye dön") || return 0

        case "$choice" in
            1)
                username=$(gui_input_username) || continue
                gui_validate_name "$username" || continue
                gui_show_output user_groups "$username"
                ;;

            2)
                username=$(gui_input_username) || continue
                gui_validate_name "$username" || continue

                groupname=$(gui_input_groupname) || continue
                gui_validate_name "$groupname" || continue

                if gui_confirm "$username kullanıcısı $groupname grubuna eklensin mi?"; then
                    gui_run_action add_user_to_group "$username" "$groupname"
                fi
                ;;

            3)
                username=$(gui_input_username) || continue
                gui_validate_name "$username" || continue

                groupname=$(gui_input_groupname) || continue
                gui_validate_name "$groupname" || continue

                if gui_confirm "$username kullanıcısı $groupname grubundan çıkarılsın mı?"; then
                    gui_run_action remove_user_from_group "$username" "$groupname"
                fi
                ;;

            0)
                return 0
                ;;
        esac
    done
}

# Grafiksel ana menü
# Log kayitlarini goruntule
gui_show_logs() {
    local log_file="${LOG_FILE:-logs/arac.log}"

    if [[ ! -f "$log_file" ]]; then
        gui_message "Henüz log dosyası oluşturulmamış."
        return 0
    fi

    if [[ ! -r "$log_file" ]]; then
        gui_error "Log dosyası okunamıyor."
        return 1
    fi

    if [[ ! -s "$log_file" ]]; then
        gui_message "Henüz log kaydı bulunmuyor."
        return 0
    fi

    tail -n 100 -- "$log_file" | zenity --text-info \
        --title="Log Kayıtları - Son 100 Kayıt" \
        --width=850 \
        --height=550 \
        --ok-label="Kapat"
}

# Program bilgilerini goruntule
gui_show_about() {
    local info

    info=$(printf '%s\n' \
        "$APP_NAME" \
        "" \
        "Sürüm: $APP_VERSION" \
        "Platform: Pardus Linux" \
        "Arayüz: Zenity (GUI)" \
        "" \
        "Linux Dersi Dönem Projesi" \
        "" \
        "Kullanıcı yönetimi" \
        "Grup yönetimi" \
        "Grup üyeliği yönetimi" \
        "Girdi doğrulama ve güvenlik kontrolleri" \
        "Log kayıt sistemi" \
        "CLI, TUI ve GUI arayüzleri")

    printf '%s\n' "$info" | zenity --text-info \
        --title="Program Bilgileri" \
        --width=600 \
        --height=450 \
        --ok-label="Kapat"
}

# Grafiksel ana menu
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
            --height=450 \
            --ok-label="Seç" \
            --cancel-label="Çıkış" \
            "1" "Kullanıcı Yönetimi" \
            "2" "Grup Yönetimi" \
            "3" "Grup Üyeliği Yönetimi" \
            "4" "Log Kayıtlarını Görüntüle" \
            "5" "Program Bilgileri" \
            "6" "Raporlama İşlemleri" \
            "7" "Zamanlanmış Raporlama (Cron)" \
            "0" "Çıkış") || return 0

        case "$choice" in
            1)
                gui_user_menu
                ;;

            2)
                gui_group_menu
                ;;

            3)
                gui_membership_menu
                ;;

            4)
                gui_show_logs
                ;;

            5)
                gui_show_about
                ;;

            6)
                gui_report_menu
                ;;

            7)
                gui_cron_menu
                ;;

            0)
                return 0
                ;;
        esac
    done
}
# Raporlama islemleri menusu
gui_report_menu() {
    local choice

    while true; do
        choice=$(zenity --list \
            --title="Raporlama İşlemleri" \
            --text="Rapor türünü seçiniz:" \
            --column="No" \
            --column="Rapor Türü" \
            --hide-column=1 \
            --print-column=1 \
            --width=700 \
            --height=450 \
            --ok-label="Seç" \
            --cancel-label="Geri" \
            "1" "Kullanıcı raporu" \
            "2" "Oturum açma uygunluğu raporu" \
            "3" "Hesap durumları raporu" \
            "4" "Kilitli hesaplar raporu" \
            "5" "Sudo grubu üyelik raporu" \
            "6" "Mevcut kullanıcı sudo yetki raporu" \
            "7" "Genel kullanıcı raporu" \
            "0" "Ana menüye dön") || return 0

        case "$choice" in
            1)
                gui_show_output report_users
                ;;

            2)
                gui_show_output report_login_users
                ;;

            3)
                gui_show_output report_account_status
                ;;

            4)
                gui_show_output report_locked_users
                ;;

            5)
                gui_show_output report_sudo_users
                ;;

            6)
                gui_show_output report_current_sudo
                ;;

            7)
                gui_show_output report_all
                ;;

            0)
                return 0
                ;;
        esac
    done
}
# CSV dosyasi secme penceresi
gui_input_csv() {
    zenity --file-selection \
        --title="CSV Dosyası Seçiniz" \
        --file-filter="CSV dosyaları | *.csv" \
        --file-filter="Tüm dosyalar | *" \
        --width=750 \
        --height=500
}
# Cron raporlama saatini al
gui_input_cron_hour() {
    zenity --entry \
        --title="Raporlama Saati" \
        --text="Saat giriniz (0-23):" \
        --entry-text="${CRON_REPORT_HOUR:-8}" \
        --width=500
}

# Cron raporlama dakikasini al
gui_input_cron_minute() {
    zenity --entry \
        --title="Raporlama Dakikası" \
        --text="Dakika giriniz (0-59):" \
        --entry-text="${CRON_REPORT_MINUTE:-0}" \
        --width=500
}

# Cron zaman bilgisini dogrula
gui_validate_cron_time() {
    local output

    if ! output=$(cron_validate_time "$1" "$2" 2>&1); then
        gui_error "$output"
        return 1
    fi

    return 0
}
# Zamanlanmis raporlama menusu
gui_cron_menu() {
    local choice
    local hour
    local minute

    while true; do
        choice=$(zenity --list \
            --title="Zamanlanmış Raporlama" \
            --text="Yapmak istediğiniz işlemi seçiniz:" \
            --column="No" \
            --column="İşlem" \
            --hide-column=1 \
            --print-column=1 \
            --width=650 \
            --height=400 \
            --ok-label="Seç" \
            --cancel-label="Geri" \
            "1" "Zamanlanmış görevleri listele" \
            "2" "Varsayılan saatte görev ekle" \
            "3" "Özel saatte görev ekle" \
            "4" "Raporlama görevini kaldır" \
            "0" "Ana menüye dön") || return 0

        case "$choice" in
            1)
                gui_run_action cron_list_reports
                ;;

            2)
                if gui_confirm "Her gün ${CRON_REPORT_HOUR:-8}:${CRON_REPORT_MINUTE:-0} saatinde rapor oluşturulsun mu?"; then
                    gui_run_action cron_add_report
                fi
                ;;

            3)
                hour=$(gui_input_cron_hour) || continue
                minute=$(gui_input_cron_minute) || continue

                gui_validate_cron_time "$hour" "$minute" || continue

                if gui_confirm "Her gün $hour:$minute saatinde rapor oluşturulsun mu?"; then
                    gui_run_action cron_add_report "$hour" "$minute"
                fi
                ;;

            4)
                if gui_confirm "Zamanlanmış raporlama görevi kaldırılsın mı?"; then
                    gui_run_action cron_remove_report
                fi
                ;;

            0)
                return 0
                ;;
        esac
    done
}
