#!/bin/bash

# Grup yonetimi fonksiyonlari

# Sistemdeki gruplari listele
list_groups() {
    echo "Sistemdeki gruplar:"
    echo "--------------------------------"

    getent group | cut -d: -f1 | sort
}

# Grup bilgilerini goster
group_info() {
    local groupname="$1"

    if [ -z "$groupname" ]; then
        echo "Hata: Grup adi bos olamaz." >&2
        return 1
    fi

    if getent group "$groupname"; then
        return 0
    else
        echo "Hata: Grup bulunamadi." >&2
        return 1
    fi
}

# Kullanicinin ait oldugu gruplari goster
user_groups() {
    local username="$1"

    if [ -z "$username" ]; then
        echo "Hata: Kullanici adi bos olamaz." >&2
        return 1
    fi

    if id "$username" > /dev/null 2>&1; then
        id -nG "$username"
    else
        echo "Hata: Kullanici bulunamadi." >&2
        return 1
    fi
}
