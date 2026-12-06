#!/bin/bash

# Kullanici ve Grup Yonetim Paneli
# Pardus Linux Donem Projesi

# Projenin ana dizinini belirle
BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)" || exit 1

# Config dosyasini kontrol et
if [[ ! -r "$BASE_DIR/config.conf" ]]; then
    echo "HATA: Config dosyasi okunamadi." >&2
    exit 1
fi

# Yapilandirma ayarlarini yukle
# shellcheck source=config.conf
source "$BASE_DIR/config.conf" || exit 1

# Log dosyasinin tam yolunu belirle
if [[ "$LOG_FILE" != /* ]]; then
    LOG_FILE="$BASE_DIR/$LOG_FILE"
fi

# Modulleri yukle
# shellcheck source=lib/logging.sh
source "$BASE_DIR/lib/logging.sh" || exit 1

# shellcheck source=lib/common.sh
source "$BASE_DIR/lib/common.sh" || exit 1

# shellcheck source=lib/users.sh
source "$BASE_DIR/lib/users.sh" || exit 1

# shellcheck source=lib/groups.sh
source "$BASE_DIR/lib/groups.sh" || exit 1

# Log sistemini baslat
if ! init_log; then
    echo "HATA: Log sistemi baslatilamadi." >&2
    exit 1
fi

log_info "Program baslatildi. Surum: $APP_VERSION"

# Program basligini goster
echo "========================================"
echo "    $APP_NAME"
echo "========================================"
echo "Pardus Linux Yönetim Aracına Hoş Geldiniz."
echo "Program sürümü: $APP_VERSION"
echo "Varsayılan arayüz: $DEFAULT_INTERFACE"
