#!/bin/bash

# Normal kullanicilarin temel bilgilerini raporla
report_users() {
    printf '%s\n' "KULLANICI RAPORU"
    printf '%s\n' "========================================"
    printf 'Rapor tarihi: %s\n' "$(date '+%Y-%m-%d %H:%M:%S')"
    echo

    getent passwd | awk -F: \
        -v min="${USER_UID_MIN:-1000}" \
        -v max="${USER_UID_MAX:-60000}" '
        $3 >= min && $3 <= max {
            printf "Kullanici: %s\n", $1
            printf "UID: %s\n", $3
            printf "GID: %s\n", $4
            printf "Ev dizini: %s\n", $6
            printf "Kabuk: %s\n", $7
            print "----------------------------------------"
            count++
        }
        END {
            printf "Toplam normal kullanici: %d\n", count
        }'
}

# Oturum acmaya uygun kabuga sahip kullanicilar
report_login_users() {
    echo "OTURUM ACMAYA UYGUN KABUGU OLAN KULLANICILAR"
    echo "========================================"

    getent passwd |
        awk -F: '$7 ~ /\/(bash|sh|dash|zsh|fish|ksh|csh|tcsh)$/ {
            print $1 " - " $7
        }' |
        sort
}

# Normal kullanicilarin parola durumlarini raporla
report_account_status() {
    local username
    local status
    local state

    echo "KULLANICI HESAP DURUMLARI"
    echo "========================================"

    while IFS= read -r username; do

        echo "Kullanici: $username"

        if status=$(passwd -S "$username" 2>/dev/null); then

            state=$(echo "$status" | awk '{print $2}')

            case "$state" in
                P)
                    echo "Parola durumu: Kullanilabilir"
                    ;;
                L)
                    echo "Parola durumu: Kilitli"
                    ;;
                NP)
                    echo "Parola durumu: Tanimlanmamis"
                    ;;
                *)
                    echo "Parola durumu: Bilinmiyor"
                    ;;
            esac

        else
            echo "Parola durumu: Okunamadi"
        fi

        echo "----------------------------------------"

    done < <(
        getent passwd | awk -F: \
            -v min="${USER_UID_MIN:-1000}" \
            -v max="${USER_UID_MAX:-60000}" \
            '$3 >= min && $3 <= max {print $1}'
    )
}
