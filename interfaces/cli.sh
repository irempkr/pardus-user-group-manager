#!/bin/bash

# Komut satiri arayuzu (CLI)

# Yardim ekranini goster
cli_help() {
    cat << EOF
========================================
$APP_NAME
========================================

Kullanim:
  ./arac.sh [komut] [alt-komut] [parametreler]
  ./arac.sh --cli [komut] [alt-komut] [parametreler]

Genel komutlar:
  --cli                  Komut satiri arayuzunu baslat
  --tui                  Whiptail terminal arayuzunu baslat
  --gui                  Zenity grafiksel arayuzunu baslat
  help, --help, -h       Yardim ekranini goster
  version, --version     Program surumunu goster

Kullanici islemleri:
  user list                         Tum kullanicilari listele
  user list-normal                  Normal kullanicilari listele
  user info <kullanici>              Kullanici bilgilerini goster
  user add <kullanici>               Kullanici olustur
  user update <kullanici> <aciklama> Kullanici bilgilerini guncelle
  user delete <kullanici>            Kullanici sil
  user lock <kullanici>              Kullanici parolasini kilitle
  user unlock <kullanici>            Kullanici parola kilidini ac
  user import-csv <dosya>            CSV ile toplu kullanici olustur

Grup islemleri:
  group list                        Tum gruplari listele
  group info <grup>                  Grup bilgilerini goster
  group add <grup>                   Yeni grup olustur
  group delete <grup>                Grup sil

Grup uyeligi islemleri:
  membership list <kullanici>           Kullanicinin gruplarini listele
  membership add <kullanici> <grup>     Kullaniciyi gruba ekle
  membership remove <kullanici> <grup>  Kullaniciyi gruptan cikar

Raporlama islemleri:
  report users          Kullanici raporu
  report login          Oturum acma uygunlugu raporu
  report status         Hesap durumlari raporu
  report locked         Kilitli hesaplar raporu
  report sudo           Sudo grubu uyelik raporu
  report current-sudo   Mevcut kullanici sudo yetki raporu
  report all            Genel kullanici raporu

Zamanlanmis raporlama islemleri:
  cron add                 Varsayilan saatte raporlama gorevi ekle
  cron add <saat> <dakika> Belirtilen saatte raporlama gorevi ekle
  cron list                Zamanlanmis raporlama gorevlerini listele
  cron remove              Zamanlanmis raporlama gorevini kaldir
EOF
}

# Program surumunu goster
cli_version() {
    echo "$APP_NAME"
    echo "Surum: $APP_VERSION"
}

# Kullanici islemleri komut yonlendirmesi
cli_user() {
    local action="${1:-}"

    case "$action" in
        list)
            if [[ $# -ne 1 ]]; then
                show_error "Kullanim: ./arac.sh user list"
                return 1
            fi

            list_users
            ;;

        list-normal)
            if [[ $# -ne 1 ]]; then
                show_error "Kullanim: ./arac.sh user list-normal"
                return 1
            fi

            list_normal_users
            ;;

        info)
            if [[ $# -ne 2 ]]; then
                show_error "Kullanim: ./arac.sh user info <kullanici>"
                return 1
            fi

            user_info "$2"
            ;;

        add)
            if [[ $# -ne 2 ]]; then
                show_error "Kullanim: ./arac.sh user add <kullanici>"
                return 1
            fi

            add_user "$2"
            ;;

        update)
            if [[ $# -ne 3 ]]; then
                show_error "Kullanim: ./arac.sh user update <kullanici> <aciklama>"
                return 1
            fi

            update_user "$2" "$3"
            ;;

        delete)
            if [[ $# -ne 2 ]]; then
                show_error "Kullanim: ./arac.sh user delete <kullanici>"
                return 1
            fi

            delete_user "$2"
            ;;

        lock)
            if [[ $# -ne 2 ]]; then
                show_error "Kullanim: ./arac.sh user lock <kullanici>"
                return 1
            fi

            lock_user "$2"
            ;;

        unlock)
            if [[ $# -ne 2 ]]; then
                show_error "Kullanim: ./arac.sh user unlock <kullanici>"
                return 1
            fi

            unlock_user "$2"
            ;;

        import-csv)
            if [[ $# -ne 2 ]]; then
                show_error "Kullanim: ./arac.sh user import-csv <dosya>"
                return 1
            fi

            add_users_from_csv "$2"
            ;;

        *)
            show_error "Gecersiz veya eksik kullanici komutu."
            echo "Yardim icin: ./arac.sh --help"
            return 1
            ;;
    esac
}

# Grup islemleri komut yonlendirmesi
cli_group() {
    local action="${1:-}"

    case "$action" in
        list)
            if [[ $# -ne 1 ]]; then
                show_error "Kullanim: ./arac.sh group list"
                return 1
            fi

            list_groups
            ;;

        info)
            if [[ $# -ne 2 ]]; then
                show_error "Kullanim: ./arac.sh group info <grup>"
                return 1
            fi

            group_info "$2"
            ;;

        add)
            if [[ $# -ne 2 ]]; then
                show_error "Kullanim: ./arac.sh group add <grup>"
                return 1
            fi

            add_group "$2"
            ;;

        delete)
            if [[ $# -ne 2 ]]; then
                show_error "Kullanim: ./arac.sh group delete <grup>"
                return 1
            fi

            delete_group "$2"
            ;;

        *)
            show_error "Gecersiz veya eksik grup komutu."
            echo "Yardim icin: ./arac.sh --help"
            return 1
            ;;
    esac
}

# Grup uyeligi komut yonlendirmesi
cli_membership() {
    local action="${1:-}"

    case "$action" in
        list)
            if [[ $# -ne 2 ]]; then
                show_error "Kullanim: ./arac.sh membership list <kullanici>"
                return 1
            fi

            user_groups "$2"
            ;;

        add)
            if [[ $# -ne 3 ]]; then
                show_error "Kullanim: ./arac.sh membership add <kullanici> <grup>"
                return 1
            fi

            add_user_to_group "$2" "$3"
            ;;

        remove)
            if [[ $# -ne 3 ]]; then
                show_error "Kullanim: ./arac.sh membership remove <kullanici> <grup>"
                return 1
            fi

            remove_user_from_group "$2" "$3"
            ;;

        *)
            show_error "Gecersiz veya eksik grup uyeligi komutu."
            echo "Yardim icin: ./arac.sh --help"
            return 1
            ;;
    esac
}

# Raporlama komut yonlendirmesi
cli_report() {
    local action="${1:-}"
    local status

    if [[ $# -ne 1 ]]; then
        show_error "Kullanim: ./arac.sh report <rapor-turu>"
        return 1
    fi

    case "$action" in
        users)
            report_users
            ;;

        login)
            report_login_users
            ;;

        status)
            report_account_status
            ;;

        locked)
            report_locked_users
            ;;

        sudo)
            report_sudo_users
            ;;

        current-sudo)
            report_current_sudo
            ;;

        all)
            report_all
            ;;

        *)
            show_error "Gecersiz rapor turu: $action"
            echo "Yardim icin: ./arac.sh --help"
            return 1
            ;;
    esac

    status=$?

    if [[ "$status" -eq 0 ]]; then
        log_info "Rapor olusturuldu: $action"
    else
        log_error "Rapor tamamlanamadi: $action"
    fi

    return "$status"
}

# Ana CLI komut yonlendirme fonksiyonu
# Ana CLI komut yonlendirme fonksiyonu
cli_main() {
    local command="${1-help}"

    case "$command" in
        help|--help|-h)
            if [[ $# -gt 1 ]]; then
                show_error "Kullanim: ./arac.sh --help"
                return 1
            fi

            cli_help
            ;;

        version|--version|-v)
            if [[ $# -ne 1 ]]; then
                show_error "Kullanim: ./arac.sh --version"
                return 1
            fi

            cli_version
            ;;

        user)
            shift
            cli_user "$@"
            ;;

        group)
            shift
            cli_group "$@"
            ;;

        membership)
            shift
            cli_membership "$@"
            ;;

        report)
            shift
            cli_report "$@"
            ;;

        cron)
            shift
            cli_cron "$@"
            ;;

        *)
            show_error "Bilinmeyen komut: $command"
            echo "Yardim icin: ./arac.sh --help"
            return 1
            ;;
    esac
}
# Cron komut yonlendirmesi
cli_cron() {
    local action="${1:-}"

    case "$action" in
        add)
            if [[ $# -eq 1 ]]; then
                cron_add_report
            elif [[ $# -eq 3 ]]; then
                cron_add_report "$2" "$3"
            else
                show_error "Kullanim: ./arac.sh cron add [saat dakika]"
                return 1
            fi
            ;;

        list)
            if [[ $# -ne 1 ]]; then
                show_error "Kullanim: ./arac.sh cron list"
                return 1
            fi

            cron_list_reports
            ;;

        remove)
            if [[ $# -ne 1 ]]; then
                show_error "Kullanim: ./arac.sh cron remove"
                return 1
            fi

            cron_remove_report
            ;;

        *)
            show_error "Gecersiz veya eksik Cron komutu."
            echo "Yardim icin: ./arac.sh --help"
            return 1
            ;;
    esac
}
