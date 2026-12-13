#!/bin/bash
# shellcheck disable=SC2317

# TUI otomatik testleri

BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)" || exit 1

# shellcheck source=interfaces/tui.sh
source "$BASE_DIR/interfaces/tui.sh" || exit 1


# Sistem hesaplarini degistirmeyen test fonksiyonlari

add_user() {
    echo "Deneme islemi: add_user $*"
}

update_user() {
    echo "Deneme islemi: update_user $*"
}

delete_user() {
    echo "Deneme islemi: delete_user $*"
}

add_group() {
    echo "Deneme islemi: add_group $*"
}

delete_group() {
    echo "Deneme islemi: delete_group $*"
}

add_user_to_group() {
    echo "Deneme islemi: add_user_to_group $*"
}

remove_user_from_group() {
    echo "Deneme islemi: remove_user_from_group $*"
}

APP_NAME="TUI Test"
PASSED=0
FAILED=0

# Gercek pencere yerine test ciktisi
whiptail() {
    printf '%s\n' "$@"
    return 0
}

# Basarili deneme fonksiyonu
mock_success() {
    echo "Deneme islemi basarili."
    return 0
}

# Basarisiz deneme fonksiyonu
mock_failure() {
    echo "Deneme islemi basarisiz."
    return 1
}

# Parametre kontrolu icin deneme fonksiyonu
mock_arguments() {
    printf '%s\n' "$@"
    return 0
}
# Onay verme testi
mock_confirm_yes() {
    whiptail() {
        return 0
    }

    tui_confirm "Islem onaylansin mi?"
}

# Onay vermeme testi
mock_confirm_no() {
    whiptail() {
        return 1
    }

    tui_confirm "Islem onaylansin mi?"
}

# ESC ile iptal testi
mock_confirm_escape() {
    whiptail() {
        return 255
    }

    tui_confirm "Islem onaylansin mi?"
}
# Test fonksiyonu
run_test() {
    local name="$1"
    local expected_status="$2"
    local expected_output="$3"

    shift 3

    local output
    local status

    output=$("$@" 2>&1)
    status=$?

    if [[ "$status" -eq "$expected_status" &&
          "$output" == *"$expected_output"* ]]; then

        echo "[BASARILI] $name"
        PASSED=$((PASSED + 1))
    else
        echo "[BASARISIZ] $name"
        echo "Beklenen kod: $expected_status"
        echo "Gercek kod: $status"
        echo "Gercek cikti: $output"
        FAILED=$((FAILED + 1))
    fi
}

echo "========================================"
echo "TUI OTOMATIK TESTLERI"
echo "========================================"

run_test "Basarili islem sonucu" \
    0 "Deneme islemi basarili." \
    tui_show_output mock_success

run_test "Basarisiz islem sonucu" \
    1 "Deneme islemi basarisiz." \
    tui_show_output mock_failure

run_test "Kullanici parametresi" \
    0 "tui_test_user" \
    tui_show_output mock_arguments tui_test_user

run_test "Grup parametresi" \
    0 "tui_test_group" \
    tui_show_output mock_arguments tui_test_group

run_test "Bosluk iceren aciklama" \
    0 "Deneme Kullanici Aciklamasi" \
    tui_show_output mock_arguments \
    tui_test_user "Deneme Kullanici Aciklamasi"

run_test "Bilgilendirme mesaji" \
    0 "Deneme mesaji" \
    tui_message "Deneme mesaji"

run_test "Onay penceresi" \
    0 "--defaultno" \
    tui_confirm "Islem onaylansin mi?"
run_test "Kullanici ekleme yonlendirmesi" \
    0 "Deneme islemi: add_user tui_test" \
    tui_run_action add_user tui_test

run_test "Kullanici guncelleme yonlendirmesi" \
    0 "Deneme islemi: update_user tui_test Deneme Kullanici" \
    tui_run_action update_user tui_test "Deneme Kullanici"

run_test "Kullanici silme yonlendirmesi" \
    0 "Deneme islemi: delete_user tui_test" \
    tui_run_action delete_user tui_test

run_test "Grup ekleme yonlendirmesi" \
    0 "Deneme islemi: add_group tui_grup" \
    tui_run_action add_group tui_grup

run_test "Grup silme yonlendirmesi" \
    0 "Deneme islemi: delete_group tui_grup" \
    tui_run_action delete_group tui_grup

run_test "Gruba ekleme yonlendirmesi" \
    0 "Deneme islemi: add_user_to_group tui_test tui_grup" \
    tui_run_action add_user_to_group tui_test tui_grup

run_test "Gruptan cikarma yonlendirmesi" \
    0 "Deneme islemi: remove_user_from_group tui_test tui_grup" \
    tui_run_action remove_user_from_group tui_test tui_grup

run_test "Gecersiz islem yonlendirmesi" \
    1 "Gecersiz islem." \
    tui_run_action bilinmeyen_islem
run_test "Evet onay kontrolu" \
    0 "" mock_confirm_yes

run_test "Hayir iptal kontrolu" \
    1 "" mock_confirm_no

run_test "ESC iptal kontrolu" \
    255 "" mock_confirm_escape
# Cron zaman girisi testleri

CRON_REPORT_HOUR=8
CRON_REPORT_MINUTE=0

run_test "Cron saat giris penceresi" \
    0 "Saat giriniz (0-23):" \
    tui_input_cron_hour

run_test "Cron dakika giris penceresi" \
    0 "Dakika giriniz (0-59):" \
    tui_input_cron_minute

# Cron zaman dogrulamasini taklit et

cron_validate_time() {
    if [[ "$1" == "14" && "$2" == "30" ]]; then
        return 0
    fi

    echo "Gecersiz saat veya dakika."
    return 1
}

run_test "Gecerli Cron zaman dogrulamasi" \
    0 "" \
    tui_validate_cron_time 14 30

run_test "Gecersiz Cron saat dogrulamasi" \
    1 "Gecersiz saat veya dakika." \
    tui_validate_cron_time 25 30

run_test "Gecersiz Cron dakika dogrulamasi" \
    1 "Gecersiz saat veya dakika." \
    tui_validate_cron_time 14 65
echo "========================================"
echo "TEST SONUCLARI"
echo "========================================"
echo "Toplam test : $((PASSED + FAILED))"
echo "Basarili    : $PASSED"
echo "Basarisiz   : $FAILED"
echo "========================================"

if [[ "$FAILED" -gt 0 ]]; then
    exit 1
fi

exit 0
