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
