#!/bin/bash

# Kullanici yonetimi fonksiyonlari

# Sistemdeki kullanicilari listele
list_users() {
    echo "Sistemdeki kullanicilar:"
    echo "--------------------------------"

    getent passwd | cut -d: -f1
}

# Normal kullanicilari listele
list_normal_users() {
    echo "Normal kullanicilar:"
    echo "--------------------------------"

    getent passwd | awk -F: '$3 >= 1000 && $3 < 65534 {print $1}'
}

# Kullanici bilgilerini goster
user_info() {
    local username="$1"

    if [ -z "$username" ]; then
        echo "Hata: Kullanici adi bos olamaz." >&2
        return 1
    fi

    if id "$username" > /dev/null 2>&1; then
        echo "Kullanici bilgileri:"
        id "$username"
        getent passwd "$username"
    else
        echo "Hata: Kullanici bulunamadi." >&2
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

    if [[ "$uid" -lt 1000 || "$uid" -ge 65534 ||
          "$username" == "$(id -un)" ||
          "$username" == "${SUDO_USER:-}" ]]; then
        show_error "Bu kullanici silinemez."
        return 1
    fi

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

    if [[ "$uid" -lt 1000 || "$uid" -ge 65534 ]]; then
        show_error "Sistem kullanicisi duzenlenemez."
        return 1
    fi

    if [[ -z "$fullname" ]]; then
        show_error "Aciklama bilgisi bos olamaz."
        return 1
    fi

    if sudo usermod -c "$fullname" "$username"; then
        show_success "Kullanici bilgileri guncellendi."
    else
        show_error "Kullanici guncellenemedi."
        return 1
    fi
}
