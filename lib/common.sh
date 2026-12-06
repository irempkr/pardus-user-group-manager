#!/bin/bash

# Ortak yardimci ve dogrulama fonksiyonlari

# Hata mesaji goster
show_error() {
    echo "HATA: $*" >&2
}

# Basari mesaji goster
show_success() {
    echo "BASARILI: $*"
}

# Kullanici veya grup adinin bicimini kontrol et
validate_name() {
    local name="$1"
    local LC_ALL=C

    if [[ -z "$name" ]]; then
        show_error "Isim bos olamaz."
        return 1
    fi

    if [[ ! "$name" =~ ^[a-z_][a-z0-9_-]{0,31}$ ]]; then
        show_error "Gecersiz isim."
        return 1
    fi

    return 0
}

# Kullanici sistemde var mi?
user_exists() {
    local username="$1"

    id -- "$username" > /dev/null 2>&1
}

# Grup sistemde var mi?
group_exists() {
    local groupname="$1"

    getent group "$groupname" > /dev/null 2>&1
}
