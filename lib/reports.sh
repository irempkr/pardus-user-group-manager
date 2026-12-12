#!/bin/bash

# Normal kullanicilarin temel bilgilerini raporla
report_users() (
    set -o pipefail

    echo "KULLANICI RAPORU"
    echo "========================================"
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

# Normal kullanicilari getir
get_normal_accounts() (
    set -o pipefail

    getent passwd | awk -F: \
        -v min="${USER_UID_MIN:-1000}" \
        -v max="${USER_UID_MAX:-60000}" \
        '$3 >= min && $3 <= max'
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

# Hesap ve parola gecerlilik bilgilerini sorgula
get_account_dates() {
    local username="$1"
    local result

    if result=$(LC_ALL=C chage -l -i "$username" 2>/dev/null); then
        printf '%s\n' "$result"
        return 0
    fi

    if result=$(sudo -n env LC_ALL=C chage -l -i "$username" 2>/dev/null); then
        printf '%s\n' "$result"
        return 0
    fi

    return 1
}

# Tarihin gecerlilik durumunu kontrol et
check_expiry_date() {
    local value="$1"
    local today
    local expiry

    if [[ "$value" == "never" ]]; then
        return 0
    fi

    if [[ "$value" == "password must be changed" ]]; then
        return 1
    fi

    if [[ ! "$value" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
        return 2
    fi

    if ! expiry=$(date -d "$value" +%F 2>/dev/null); then
        return 2
    fi

    if ! today=$(date +%F); then
        return 2
    fi

    if [[ "$expiry" < "$today" || "$expiry" == "$today" ]]; then
        return 1
    fi

    return 0
}

# Oturum acma uygunlugunu kontrol et
check_login_eligibility() (
    set -o pipefail

    local username="$1"
    local shell="$2"
    local status
    local state
    local dates
    local field
    local value
    local result

    local fields=(
        "Password expires"
        "Password inactive"
        "Account expires"
    )

    if [[ ! -r /etc/shells ]]; then
        echo "Kabuk listesi okunamadi."
        return 2
    fi

    if [[ ! -x "$shell" ||
          "$shell" == */nologin ||
          "$shell" == */false ]]; then
        echo "Uygun olmayan oturum kabugu."
        return 1
    fi

    if ! grep -Fxq -- "$shell" /etc/shells; then
        echo "Gecersiz oturum kabugu."
        return 1
    fi

    if ! status=$(get_password_status "$username"); then
        echo "Parola durumu okunamadi."
        return 2
    fi

    state=$(printf '%s\n' "$status" | awk '{print $2}')

    case "$state" in
        L)
            echo "Parola kilitli."
            return 1
            ;;
        NP)
            echo "Parola tanimlanmamis."
            return 1
            ;;
        P)
            ;;
        *)
            echo "Parola durumu bilinmiyor."
            return 2
            ;;
    esac

    if ! dates=$(get_account_dates "$username"); then
        echo "Hesap tarihleri okunamadi."
        return 2
    fi

    for field in "${fields[@]}"; do

        if ! value=$(printf '%s\n' "$dates" |
            awk -F: -v key="$field" '
            {
                name=$1
                gsub(/^[ \t]+|[ \t]+$/, "", name)

                if (name == key) {
                    value=$2
                    gsub(/^[ \t]+|[ \t]+$/, "", value)
                    print value
                }
            }'); then

            echo "Tarih bilgisi islenemedi."
            return 2
        fi

        check_expiry_date "$value"
        result=$?

        case "$result" in
            0)
                ;;
            1)
                echo "Gecerlilik suresi dolmus: $field"
                return 1
                ;;
            *)
                echo "Tarih bilgisi gecersiz: $field"
                return 2
                ;;
        esac
    done

    echo "Oturum acmaya uygun aday."
    return 0
)

# Oturum acabilen kullanicilari raporla
report_login_users() {
    local users
    local username
    local shell
    local result
    local status
    local eligible=0
    local excluded=0
    local unknown=0

    echo "OTURUM ACMA UYGUNLUGU RAPORU"
    echo "========================================"

    if ! users=$(get_normal_accounts); then
        echo "Kullanici listesi okunamadi." >&2
        return 1
    fi

    while IFS=: read -r username _ _ _ _ _ shell; do

        [[ -z "$username" ]] && continue

        result=$(check_login_eligibility "$username" "$shell")
        status=$?

        case "$status" in
            0)
                echo "$username - $shell - Uygun"
                eligible=$((eligible + 1))
                ;;
            1)
                echo "$username - Uygun degil: $result"
                excluded=$((excluded + 1))
                ;;
            *)
                echo "$username - Bilinmiyor: $result"
                unknown=$((unknown + 1))
                ;;
        esac

    done <<< "$users"

    echo "----------------------------------------"
    echo "Uygun aday sayisi: $eligible"
    echo "Uygun olmayan: $excluded"
    echo "Durumu bilinmeyen: $unknown"
    echo "Not: Parola, kabuk ve hesap tarihleri esas alinmistir."

    if [[ "$unknown" -gt 0 ]]; then
        echo "UYARI: Rapor eksik bilgi iceriyor." >&2
        return 1
    fi

    return 0
}

# Normal kullanicilarin parola durumlarini raporla
report_account_status() {
    local users
    local username
    local status
    local state
    local total=0
    local active=0
    local locked=0
    local no_password=0
    local unknown=0

    echo "KULLANICI HESAP DURUMLARI"
    echo "========================================"

    if ! users=$(get_normal_accounts); then
        echo "Kullanici listesi okunamadi." >&2
        return 1
    fi

    while IFS=: read -r username _; do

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
            echo "Parola durumu okunamadi."
            unknown=$((unknown + 1))
        fi

        echo "----------------------------------------"

    done <<< "$users"

    echo "HESAP DURUMU OZETI"
    echo "========================================"
    echo "Toplam kullanici: $total"
    echo "Kullanilabilir parola: $active"
    echo "Kilitli parola: $locked"
    echo "Parolasi tanimlanmamis: $no_password"
    echo "Durumu bilinmeyen: $unknown"

    if [[ "$unknown" -gt 0 ]]; then
        return 1
    fi

    return 0
}

# Kilitli hesaplari ayri olarak raporla
report_locked_users() {
    local users
    local username
    local status
    local state
    local locked=0
    local unknown=0

    echo "KILITLI HESAPLAR RAPORU"
    echo "========================================"

    if ! users=$(get_normal_accounts); then
        echo "Kullanici listesi okunamadi." >&2
        return 1
    fi

    while IFS=: read -r username _; do

        [[ -z "$username" ]] && continue

        if ! status=$(get_password_status "$username"); then
            echo "$username - Durum okunamadi."
            unknown=$((unknown + 1))
            continue
        fi

        state=$(printf '%s\n' "$status" | awk '{print $2}')

        case "$state" in
            L)
                echo "$username - Parola kilitli"
                locked=$((locked + 1))
                ;;
            P|NP)
                ;;
            *)
                unknown=$((unknown + 1))
                ;;
        esac

    done <<< "$users"

    echo "----------------------------------------"
    echo "Toplam kilitli parola: $locked"
    echo "Durumu bilinmeyen: $unknown"

    if [[ "$unknown" -gt 0 ]]; then
        return 1
    fi

    return 0
}

# Sudo grubu uyelerini raporla
report_sudo_users() (
    set -o pipefail

    local users
    local username
    local groups
    local count=0
    local unknown=0

    echo "SUDO GRUBU UYELERI RAPORU"
    echo "========================================"

    if ! getent group sudo > /dev/null; then
        echo "Sudo grubu bulunamadi." >&2
        return 1
    fi

    if ! users=$(getent passwd | cut -d: -f1 | sort -u); then
        echo "Kullanici listesi okunamadi." >&2
        return 1
    fi

    while IFS= read -r username; do

        [[ -z "$username" ]] && continue

        if ! groups=$(id -nG -- "$username" 2>/dev/null); then
            echo "$username - Grup bilgisi okunamadi."
            unknown=$((unknown + 1))
            continue
        fi

        if [[ " $groups " == *" sudo "* ]]; then
            echo "$username - sudo grubu uyesi"
            count=$((count + 1))
        fi

    done <<< "$users"

    echo "----------------------------------------"
    echo "Toplam sudo grubu uyesi: $count"
    echo "Durumu bilinmeyen: $unknown"
    echo "Not: Birincil ve ek grup uyelikleri kontrol edilmistir."
    echo "Ozel sudoers kurallari kapsam disidir."

    if [[ "$unknown" -gt 0 ]]; then
        return 1
    fi

    return 0
)

# Tum kullanici raporlarini birlestir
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
    report_locked_users || result=1

    echo
    report_sudo_users || result=1

    echo
    report_current_sudo || result=1

    echo
    echo "========================================"

    if [[ "$result" -eq 0 ]]; then
        echo "Rapor basariyla tamamlandi."
    else
        echo "UYARI: Rapor eksik bilgiler iceriyor."
    fi

    return "$result"
}

# Mevcut kullanicinin sudo yetkisini raporla
report_current_sudo() {
    local username
    local permissions

    echo "MEVCUT KULLANICI SUDO YETKI RAPORU"
    echo "========================================"

    if ! command -v sudo > /dev/null 2>&1; then
        echo "HATA: Sudo komutu bulunamadi." >&2
        return 1
    fi

    if ! username=$(id -un); then
        echo "HATA: Kullanici bilgisi okunamadi." >&2
        return 1
    fi

    echo "Kullanici: $username"

    if permissions=$(LC_ALL=C sudo -n -l 2>&1); then
        echo "Sudo yetki sorgusu basarili."
        printf '%s\n' "$permissions"
        return 0
    else
        echo "Sudo yetkisi dogrulanamadi." >&2
        echo "Yetki veya kimlik dogrulama kontrolu gerekli." >&2
        return 1
    fi
}
