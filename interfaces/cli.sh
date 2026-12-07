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

Genel komutlar:
  help, --help, -h       Yardim ekranini goster
  version, --version     Program surumunu goster

Kullanici islemleri:
  user                   Kullanici yonetimi

Grup islemleri:
  group                  Grup yonetimi

Grup uyeligi islemleri:
  membership             Grup uyeligi yonetimi

EOF
}

# Program surumunu goster
cli_version() {
    echo "$APP_NAME"
    echo "Surum: $APP_VERSION"
}

# Ana CLI komut yonlendirme fonksiyonu
cli_main() {
    local command="${1:-help}"

    case "$command" in
        help|--help|-h)
            cli_help
            ;;

        version|--version|-v)
            cli_version
            ;;

        user)
            echo "Kullanici yonetimi henuz CLI arayuzune baglanmadi."
            return 1
            ;;

        group)
            echo "Grup yonetimi henuz CLI arayuzune baglanmadi."
            return 1
            ;;

        membership)
            echo "Grup uyeligi henuz CLI arayuzune baglanmadi."
            return 1
            ;;

        *)
            show_error "Bilinmeyen komut: $command"
            echo "Yardim icin: ./arac.sh --help"
            return 1
            ;;
    esac
}

