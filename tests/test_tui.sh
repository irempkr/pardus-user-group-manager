#!/bin/bash
# shellcheck disable=SC2317

# TUI otomatik testleri

BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)" || exit 1

# shellcheck source=interfaces/tui.sh
source "$BASE_DIR/interfaces/tui.sh" || exit 1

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
