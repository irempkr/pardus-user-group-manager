#!/bin/bash

# Normal kullanicilarin temel bilgilerini raporla
report_users() (
    set -o pipefail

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
)

# Kullanicinin parola durumunu sorgula
get_password_status() {
    local username="$1"
    local status

    if status=$(LC_ALL=C passwd -S "$username" 2>/dev/null); then
        printf '%s\n' "$status"
        return 0
    fi

    if status=$(sudo -n env LC_ALL=C passwd -S "$username" 2>/dev/null); then
        printf '%s\n' "$status"
        return 0
    fi

    return 1
}

# Parola ile oturum acmaya uygun adaylari raporla
report_login_users() (
    set -o pipefail

    local users
    local candidates
    local username
    local shell
    local status
    local state
    local eligible=0
    local excluded=0
    local unknown=0

    echo "PAROLA ILE OTURUM ACMA UYGUNLUGU"
    echo "========================================"

    if ! users=$(getent passwd); then
        echo "Kullanici listesi okunamadi." >&2
        return 1
    fi

    if ! candidates=$(printf '%s\n' "$users" |
        awk -F: \
            -v min="${USER_UID_MIN:-1000}" \
            -v max="${USER_UID_MAX:-60000}" '
            $3 >= min && $3 <= max {
                print $1 ":" $7
            }' |
        sort); then

        echo "Kullanici bilgileri islenemedi." >&2
        return 1
    fi

    while IFS=: read -r username shell; do
        [[ -z "$username" ]] && continue

        if [[ ! -x "$shell" ]] ||
           ! grep -Fxq -- "$shell" /etc/shells ||
           [[ "$shell" == */nologin || "$shell" == */false ]]; then

            excluded=$((excluded + 1))
            continue
        fi

        if ! status=$(get_password_status "$username"); then
            echo "$username - Parola durumu okunamadi."
            unknown=$((unknown + 1))
            continue
        fi

        state=$(printf '%s\n' "$status" | awk '{print $2}')

        case "$state" in
            P)
                echo "$username - $shell"
                eligible=$((eligible + 1))
                ;;
            L|NP)
                excluded=$((excluded + 1))
                ;;
            *)
                unknown=$((unknown + 1))
                ;;
        esac

    done <<< "$candidates"

    echo "----------------------------------------"
    echo "Uygun aday sayisi: $eligible"
    echo "Uygun olmayan: $excluded"
    echo "Durumu bilinmeyen: $unknown"

    echo
    echo "Not: Kabuk ve parola durumu esas alinmistir."
    echo "Diger oturum acma politikalari kapsam disidir."

    if [[ "$unknown" -gt 0 ]]; then
        echo "UYARI: Rapor eksik bilgi iceriyor." >&2
        return 1
    fi

    return 0
)

# Normal kullanicilarin parola durumlarini raporla
report_account_status() {
    local username
    local status
    local state
    local users
    local total=0
    local active=0
    local locked=0
    local no_password=0
    local unknown=0

    echo "KULLANICI HESAP DURUMLARI"
    echo "========================================"

    if ! users=$(getent passwd); then
        echo "Kullanici listesi okunamadi." >&2
        return 1
    fi

    while IFS= read -r username; do
        [[ -z "$username" ]] && continue

        total=$((total + 1))

        echo "Kullanici: $username"

        if status=$(get_password_status "$username"); then

            state=$(printf '%s\n' "$status" | awk '{print $2}')

            case "$state" in
                P)
                    echo "Parola durumu: Kullanilabilir"
                    active=$((active + 1))
                    ;;
                L)
                    echo "Parola durumu: Kilitli"
                    locked=$((locked + 1))
                    ;;
                NP)
                    echo "Parola durumu: Tanimlanmamis"
                    no_password=$((no_password + 1))
                    ;;
                *)
                    echo "Parola durumu: Bilinmiyor"
                    unknown=$((unknown + 1))
                    ;;
            esac

        else
            echo "Parola durumu: Okunamadi (yetki veya sorgulama hatasi)"
            unknown=$((unknown + 1))
        fi

        echo "----------------------------------------"

    done < <(
        printf '%s\n' "$users" | awk -F: \
            -v min="${USER_UID_MIN:-1000}" \
            -v max="${USER_UID_MAX:-60000}" \
            '$3 >= min && $3 <= max {print $1}'
    )

    echo "HESAP DURUMU OZETI"
    echo "========================================"
    echo "Toplam kullanici: $total"
    echo "Kullanilabilir parola: $active"
    echo "Kilitli parola: $locked"
    echo "Parolasi tanimlanmamis: $no_password"
    echo "Durumu bilinmeyen: $unknown"

    if [[ "$unknown" -gt 0 ]]; then
        echo "UYARI: Rapor eksik bilgi iceriyor." >&2
        return 1
    fi

    return 0
}

# Sudo grubu uyelerini raporla
report_sudo_users() (
    set -o pipefail

    local group_data
    local members

    echo "SUDO GRUBU UYELERI"
    echo "========================================"

    if ! group_data=$(getent group sudo); then
        echo "Sudo grubu bulunamadi." >&2
        return 1
    fi

    members=$(printf '%s\n' "$group_data" | cut -d: -f4)

    if [[ -z "$members" ]]; then
        echo "Kayitli ek grup uyesi bulunamadi."
        return 0
    fi

    if ! printf '%s\n' "$members" |
        tr ',' '\n' |
        sort; then

        echo "Sudo grup uyeleri islenemedi." >&2
        return 1
    fi

    echo "========================================"
)

# Tum kullanici raporlarini birlestir
report_all() {
    local result=0

    echo "GENEL KULLANICI YONETIM RAPORU"
    echo "========================================"
    echo

    report_users || result=1

    echo
    report_login_users || result=1

    echo
    report_account_status || result=1

    echo
    report_sudo_users || result=1

    echo
    echo "========================================"

    if [[ "$result" -eq 0 ]]; then
        echo "Rapor basariyla tamamlandi."
    else
        echo "UYARI: Rapor eksik bilgiler iceriyor."
    fi

    return "$result"
}
