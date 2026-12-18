#!/bin/bash

# Grup yonetimi fonksiyonlari

# Sistemdeki gruplari listele
list_groups() (
    set -o pipefail

    echo "Sistemdeki gruplar:"
    echo "--------------------------------"

    getent group | cut -d: -f1 | sort
)
# Grup bilgilerini goster
group_info() {
    local groupname="${1:-}"

    validate_name "$groupname" || return 1

    if getent group "$groupname"; then
        return 0
    else
        show_error "Grup bulunamadi."
        return 1
    fi
}

# Kullanicinin ait oldugu gruplari goster
user_groups() {
    local username="${1:-}"

    validate_name "$username" || return 1

    if id "$username" > /dev/null 2>&1; then
        id -nG "$username"
    else
        show_error "Kullanici bulunamadi."
        return 1
    fi
}


# Yeni grup olustur
add_group() {
    local groupname="${1:-}"

    validate_name "$groupname" || return 1

    if group_exists "$groupname"; then
        show_error "Grup zaten mevcut."
        return 1
    fi
     check_admin_permission || return 1
    if sudo groupadd "$groupname"; then
        show_success "Grup olusturuldu: $groupname"
    else
        show_error "Grup olusturulamadi."
        return 1
    fi
}

# Mevcut grubu sil
delete_group() {
    local groupname="${1:-}"
    local gid

    validate_name "$groupname" || return 1

    if ! group_exists "$groupname"; then
        show_error "Grup bulunamadi."
        return 1
    fi

    gid=$(getent group "$groupname" | cut -d: -f3)

    if is_protected_group "$groupname"; then
    show_error "Korunan grup silinemez."
    return 1
    fi

validate_group_id "$gid" || return 1

    if getent passwd | awk -F: -v gid="$gid" \
        '$4 == gid {found=1} END {exit !found}'; then
        show_error "Grup bir kullanicinin birincil grubudur."
        return 1
    fi
    check_admin_permission || return 1
    if sudo groupdel "$groupname"; then
        show_success "Grup silindi: $groupname"
    else
        show_error "Grup silinemedi."
        return 1
    fi
}


# Kullaniciyi gruba ekle
add_user_to_group() {
    local username="${1:-}"
    local groupname="${2:-}"
    local uid
    local gid

    validate_name "$username" || return 1
    validate_name "$groupname" || return 1

    if ! user_exists "$username"; then
        show_error "Kullanici bulunamadi."
        return 1
    fi

    if ! group_exists "$groupname"; then
        show_error "Grup bulunamadi."
        return 1
    fi

    uid=$(id -u "$username") || return 1
    gid=$(getent group "$groupname" | cut -d: -f3)

    if is_protected_user "$username"; then
    show_error "Korunan kullanici degistirilemez."
    return 1
    fi

    if is_protected_group "$groupname"; then
    show_error "Korunan grup degistirilemez."
    return 1
    fi

validate_user_id "$uid" || return 1
validate_group_id "$gid" || return 1

    if id -nG "$username" | tr ' ' '\n' | grep -Fxq "$groupname"; then
        show_error "Kullanici zaten bu grubun uyesi."
        return 1
    fi
    check_admin_permission || return 1
    if sudo usermod -aG "$groupname" "$username"; then
        show_success "Kullanici gruba eklendi: $username -> $groupname"
    else
        show_error "Kullanici gruba eklenemedi."
        return 1
    fi
}


# Kullaniciyi gruptan cikar
remove_user_from_group() {
    local username="${1:-}"
    local groupname="${2:-}"
    local uid
    local gid
    local primary_gid

    validate_name "$username" || return 1
    validate_name "$groupname" || return 1

    if ! user_exists "$username"; then
        show_error "Kullanici bulunamadi."
        return 1
    fi

    if ! group_exists "$groupname"; then
        show_error "Grup bulunamadi."
        return 1
    fi

    uid=$(id -u "$username") || return 1
    gid=$(getent group "$groupname" | cut -d: -f3)
    primary_gid=$(id -g "$username") || return 1

    if is_protected_user "$username"; then
    show_error "Korunan kullanici degistirilemez."
    return 1
fi

if is_protected_group "$groupname"; then
    show_error "Korunan grup degistirilemez."
    return 1
fi

validate_user_id "$uid" || return 1
validate_group_id "$gid" || return 1

    if [[ "$gid" == "$primary_gid" ]]; then
        show_error "Kullanici birincil grubundan cikarilamaz."
        return 1
    fi

    if ! id -nG "$username" | tr ' ' '\n' | grep -Fxq "$groupname"; then
        show_error "Kullanici bu grubun uyesi degil."
        return 1
    fi
    check_admin_permission || return 1
    if sudo gpasswd -d "$username" "$groupname"; then
        show_success "Kullanici gruptan cikarildi: $username -> $groupname"
    else
        show_error "Kullanici gruptan cikarilamadi."
        return 1
    fi
}
