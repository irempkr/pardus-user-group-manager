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
