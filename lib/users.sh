#!/bin/bash

# Kullanici yonetimi fonksiyonlari


# Sistemdeki kullanicilari listele
list_users() (
    set -o pipefail

    echo "Sistemdeki kullanicilar:"
    echo "--------------------------------"

    getent passwd | cut -d: -f1
)

# Normal kullanicilari listele
list_normal_users() (
    set -o pipefail

    echo "Normal kullanicilar:"
    echo "--------------------------------"

    getent passwd | awk -F: \
        -v min="${USER_UID_MIN:-1000}" \
        -v max="${USER_UID_MAX:-60000}" \
        '$3 >= min && $3 <= max {print $1}'
)
# Kullanici bilgilerini goster
user_info() {
    local username="${1:-}"

    validate_name "$username" || return 1

    if id "$username" > /dev/null 2>&1; then
        echo "Kullanici bilgileri:"
        id "$username"
        getent passwd "$username"
    else
        show_error "Kullanici bulunamadi."
        return 1
    fi
}
# Yeni kullanici olustur
add_user() {
    local username="${1:-}"

    validate_name "$username" || return 1

    if user_exists "$username"; then
        show_error "Kullanici zaten mevcut."
        return 1
    fi
    check_admin_permission || return 1
    if sudo useradd -m -s /bin/bash "$username"; then
        show_success "Kullanici olusturuldu: $username"
    else
        show_error "Kullanici olusturulamadi."
        return 1
    fi
}

# Kullanici sil
delete_user() {
    local username="${1:-}"
    local uid

    validate_name "$username" || return 1

    if ! user_exists "$username"; then
        show_error "Kullanici bulunamadi."
        return 1
    fi

    uid=$(id -u "$username") || return 1

    if is_protected_user "$username"; then
    show_error "Korunan kullanici silinemez."
    return 1
    fi

validate_user_id "$uid" || return 1
    check_admin_permission || return 1
    if sudo userdel "$username"; then
        show_success "Kullanici silindi: $username"
    else
        show_error "Kullanici silinemedi."
        return 1
    fi
}

# Kullanici aciklama bilgisini guncelle
update_user() {
    local username="${1:-}"
    local fullname="${2:-}"
    local uid

    validate_name "$username" || return 1

    if ! user_exists "$username"; then
        show_error "Kullanici bulunamadi."
        return 1
    fi

    uid=$(id -u "$username") || return 1

    if is_protected_user "$username"; then
    show_error "Korunan kullanici duzenlenemez."
    return 1
    fi

validate_user_id "$uid" || return 1

    if [[ -z "$fullname" ]]; then
        show_error "Aciklama bilgisi bos olamaz."
        return 1
    fi
    check_admin_permission || return 1
    if sudo usermod -c "$fullname" "$username"; then
        show_success "Kullanici bilgileri guncellendi."
    else
        show_error "Kullanici guncellenemedi."
        return 1
    fi
}

# Hesap islemleri icin kullaniciyi dogrula
validate_account_target() {
    local username="${1:-}"
    local uid

    validate_name "$username" || return 1

    if ! user_exists "$username"; then
        show_error "Kullanici bulunamadi."
        return 1
    fi

    if is_protected_user "$username"; then
        show_error "Korunan hesap degistirilemez."
        return 1
    fi

    uid=$(id -u "$username") || return 1

    validate_user_id "$uid" || return 1

    return 0
}

# Kullanici parolasini kilitle
lock_user() {
    local username="${1:-}"
    local status
    local state

    validate_account_target "$username" || return 1
    check_admin_permission || return 1
    if ! status=$(sudo env LC_ALL=C passwd -S "$username"); then
        show_error "Parola durumu sorgulanamadi."
        return 1
    fi

    state=$(printf '%s\n' "$status" | awk '{print $2}')

    case "$state" in
        L)
            show_error "Kullanici zaten kilitli."
            return 1
            ;;
        P|NP)
            ;;
        *)
            show_error "Parola durumu bilinmiyor."
            return 1
            ;;
    esac

    if sudo passwd -l "$username"; then
        show_success "Kullanici parolasi kilitlendi: $username"
    else
        show_error "Kullanici kilitlenemedi."
        return 1
    fi
}

# Kullanici parola kilidini ac
unlock_user() {
    local username="${1:-}"
    local status
    local state

    validate_account_target "$username" || return 1
    check_admin_permission || return 1
    if ! status=$(sudo env LC_ALL=C passwd -S "$username"); then
        show_error "Parola durumu sorgulanamadi."
        return 1
    fi

    state=$(printf '%s\n' "$status" | awk '{print $2}')

    if [[ "$state" != "L" ]]; then
        show_error "Kullanici kilitli durumda degil."
        return 1
    fi

    if sudo passwd -u "$username"; then
        show_success "Kullanici parola kilidi acildi: $username"
    else
        show_error "Kilit acilamadi. Parola tanimlanmasi gerekebilir."
        return 1
    fi
}
# CSV dosyasindan toplu kullanici olustur
add_users_from_csv() {
    local csv_file="${1:-}"
    local username
    local line
    local line_number=0
    local total=0
    local success=0
    local failed=0

    if [[ -z "$csv_file" ]]; then
        show_error "CSV dosyasi belirtilmedi."
        return 1
    fi

    if [[ ! -f "$csv_file" || ! -r "$csv_file" ]]; then
        show_error "CSV dosyasi bulunamadi veya okunamiyor."
        return 1
    fi

    echo "TOPLU KULLANICI OLUSTURMA"
    echo "========================================"

    while IFS= read -r line || [[ -n "$line" ]]; do

        line_number=$((line_number + 1))

        # Windows satir sonlarini temizle
        line="${line%$'\r'}"

        # Bos satirlari atla
        [[ -z "$line" ]] && continue

        # CSV basligini atla
        if [[ "$line_number" -eq 1 &&
              "$line" == "username" ]]; then
            continue
        fi

        total=$((total + 1))

        username="$line"

        echo "Islenen kullanici: $username"

        if add_user "$username"; then
            success=$((success + 1))
        else
            failed=$((failed + 1))
        fi

        echo "----------------------------------------"

    done < "$csv_file"

    echo "TOPLU ISLEM OZETI"
    echo "========================================"
    echo "Toplam kullanici: $total"
    echo "Basarili: $success"
    echo "Basarisiz: $failed"

    if [[ "$total" -eq 0 ]]; then
        show_error "CSV dosyasinda kullanici bulunamadi."
        return 1
    fi

    if [[ "$failed" -gt 0 ]]; then
        show_error "Bazi kullanicilar olusturulamadi."
        return 1
    fi

    show_success "Toplu kullanici olusturma tamamlandi."
    return 0
}
