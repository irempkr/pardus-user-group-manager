#!/bin/bash

# Ortak yardimci ve dogrulama fonksiyonlari

# Hata mesaji goster
show_error() {
    echo "HATA: $*" >&2

    if declare -F log_error > /dev/null; then
        log_error "$*" || printf 'UYARI: Log yazilamadi.\n' >&2
    fi
}
# Basari mesaji goster
show_success() {
    echo "BASARILI: $*"

    if declare -F log_info > /dev/null; then
        log_info "$*" || printf 'UYARI: Log yazilamadi.\n' >&2
    fi
}

# Kullanici veya grup adinin bicimini kontrol et
validate_name() {
    local name="${1:-}"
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
    local username="${1:-}"

    id -- "$username" > /dev/null 2>&1
}

# Grup sistemde var mi?
group_exists() {
    local groupname="${1:-}"

    getent group "$groupname" > /dev/null 2>&1
}


# Kullanici veya grup numarasinin araligini kontrol et
validate_id_range() {
    local number="${1:-}"
    local minimum="${2:-}"
    local maximum="${3:-}"

    if [[ ! "$number" =~ ^[0-9]{1,9}$ ||
          ! "$minimum" =~ ^[0-9]{1,9}$ ||
          ! "$maximum" =~ ^[0-9]{1,9}$ ]]; then
        show_error "Gecersiz kimlik numarasi."
        return 1
    fi

    if (( 10#$minimum > 10#$maximum )); then
        show_error "Gecersiz kimlik araligi."
        return 1
    fi

    if (( 10#$number < 10#$minimum ||
          10#$number > 10#$maximum )); then
        show_error "Kimlik numarasi izin verilen aralikta degil."
        return 1
    fi

    return 0
}


# Normal kullanici numarasini kontrol et
validate_user_id() {
    validate_id_range "${1:-}" \
        "${USER_UID_MIN:-1000}" \
        "${USER_UID_MAX:-60000}"
}

# Normal grup numarasini kontrol et
validate_group_id() {
    validate_id_range "${1:-}" \
        "${GROUP_GID_MIN:-1000}" \
        "${GROUP_GID_MAX:-60000}"
}

# Korunan kullanici adlarini kontrol et
is_protected_user() {
    local username="${1:-}"

    [[ "$username" == "root" ||
       "$username" == "$(id -un)" ||
       "$username" == "${SUDO_USER:-}" ]]
}

# Korunan grup adlarini kontrol et
is_protected_group() {
    local groupname="${1:-}"

    case "$groupname" in
        root|sudo|adm|wheel|disk|shadow|docker|lxd)
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}
# Temel sistem komutlarini kontrol et
check_dependencies() {
    local command_name
    local missing=0

    local required_commands=(
        getent id awk grep cut sort tr
        date dirname mkdir touch cat tail
        sudo env passwd chage
        useradd userdel usermod
        groupadd groupdel gpasswd
    )

    for command_name in "${required_commands[@]}"; do
        if ! command -v "$command_name" > /dev/null 2>&1 &&
           [[ ! -x "/usr/sbin/$command_name" ]] &&
           [[ ! -x "/sbin/$command_name" ]]; then

            show_error "Eksik bagimlilik: $command_name"
            missing=1
        fi
    done

    return "$missing"
}
# Yonetim islemleri icin sudo yetkisini kontrol et
check_admin_permission() {
    if ! sudo -n -v 2>/dev/null; then
        show_error "Yonetim yetkisi veya sudo oturumu gerekli."
        return 1
    fi

    return 0
}
