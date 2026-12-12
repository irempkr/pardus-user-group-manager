#!/bin/bash
# shellcheck disable=SC2317

BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)" || exit 1

# shellcheck source=interfaces/tui.sh
source "$BASE_DIR/interfaces/tui.sh" || exit 1

APP_NAME="TUI Test"
PASSED=0
FAILED=0

whiptail() {
    printf '%s\n' "$@"
}

# Sistem hesaplarini degistirmeyen test fonksiyonlari

add_user() {
    printf 'add_user <%s>\n' "$1"
}

update_user() {
    printf 'update_user <%s> <%s>\n' "$1" "$2"
}

delete_user() {
    printf 'delete_user <%s>\n' "$1"
}

add_group() {
    printf 'add_group <%s>\n' "$1"
}

delete_group() {
    printf 'delete_group <%s>\n' "$1"
}

add_user_to_group() {
    printf 'add_user_to_group <%s> <%s>\n' "$1" "$2"
}

remove_user_from_group() {
    printf 'remove_user_from_group <%s> <%s>\n' "$1" "$2"
}

lock_user() {
    printf 'lock_user <%s>\n' "$1"
}

unlock_user() {
    printf 'unlock_user <%s>\n' "$1"
}

add_users_from_csv() {
    printf 'add_users_from_csv <%s>\n' "$1"
}

mock_failure() {
    echo "Islem basarisiz."
    return 1
}

# Test yardimci fonksiyonu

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
        echo "Beklenen metin: $expected_output"
        echo "Cikti: $output"
        FAILED=$((FAILED + 1))
    fi
}

echo "========================================"
echo "TUI ISLEM TESTLERI"
echo "========================================"

# Mevcut yonlendirme testleri

run_test "Kullanici ekleme" \
    0 "add_user <tui_test>" \
    tui_run_action add_user tui_test

run_test "Kullanici guncelleme" \
    0 "update_user <tui_test> <Deneme Kullanici>" \
    tui_run_action update_user tui_test "Deneme Kullanici"

run_test "Kullanici silme" \
    0 "delete_user <tui_test>" \
    tui_run_action delete_user tui_test

run_test "Grup ekleme" \
    0 "add_group <tui_grup>" \
    tui_run_action add_group tui_grup

run_test "Grup silme" \
    0 "delete_group <tui_grup>" \
    tui_run_action delete_group tui_grup

run_test "Gruba ekleme" \
    0 "add_user_to_group <tui_test> <tui_grup>" \
    tui_run_action add_user_to_group tui_test tui_grup

run_test "Gruptan cikarma" \
    0 "remove_user_from_group <tui_test> <tui_grup>" \
    tui_run_action remove_user_from_group tui_test tui_grup

# Yeni hesap yonetimi testleri

run_test "Kullanici kilitleme yonlendirmesi" \
    0 "lock_user <tui_test>" \
    tui_run_action lock_user tui_test

run_test "Kullanici kilit acma yonlendirmesi" \
    0 "unlock_user <tui_test>" \
    tui_run_action unlock_user tui_test

run_test "CSV islem yonlendirmesi" \
    0 "add_users_from_csv <examples/users.csv>" \
    tui_run_action add_users_from_csv examples/users.csv

run_test "Bosluk iceren CSV dosya yolu" \
    0 "add_users_from_csv <Deneme Klasoru/users.csv>" \
    tui_run_action add_users_from_csv "Deneme Klasoru/users.csv"

# Yeni parametre kontrolleri

run_test "Eksik kilitleme parametresi" \
    1 "Gecersiz parametre sayisi." \
    tui_run_action lock_user

run_test "Fazla kilitleme parametresi" \
    1 "Gecersiz parametre sayisi." \
    tui_run_action lock_user tui_test fazla

run_test "Eksik kilit acma parametresi" \
    1 "Gecersiz parametre sayisi." \
    tui_run_action unlock_user

run_test "Fazla kilit acma parametresi" \
    1 "Gecersiz parametre sayisi." \
    tui_run_action unlock_user tui_test fazla

run_test "Eksik CSV parametresi" \
    1 "Gecersiz parametre sayisi." \
    tui_run_action add_users_from_csv

run_test "Fazla CSV parametresi" \
    1 "Gecersiz parametre sayisi." \
    tui_run_action add_users_from_csv users.csv fazla

# Mevcut hata testleri

run_test "Hata kodu" \
    1 "Islem basarisiz." \
    tui_show_output mock_failure

run_test "Gecersiz islem" \
    1 "Gecersiz islem." \
    tui_run_action bilinmeyen_islem

run_test "Eksik islem adi" \
    1 "Gecersiz islem." \
    tui_run_action

run_test "Eksik kullanici parametresi" \
    1 "Gecersiz parametre sayisi." \
    tui_run_action add_user

run_test "Fazla grup parametresi" \
    1 "Gecersiz parametre sayisi." \
    tui_run_action add_group grup_test fazla

run_test "Eksik uyelik parametresi" \
    1 "Gecersiz parametre sayisi." \
    tui_run_action add_user_to_group tui_test

# Basarisiz yonetim islemini taklit et

add_user() {
    echo "Yetki veya islem hatasi."
    return 1
}

run_test "Basarisiz yonetim islemi" \
    1 "Yetki veya islem hatasi." \
    tui_run_action add_user tui_test

# Yeni basarisiz islem senaryolari

lock_user() {
    echo "Kullanici zaten kilitli."
    return 1
}

unlock_user() {
    echo "Kullanici kilitli durumda degil."
    return 1
}

add_users_from_csv() {
    echo "Bazi kullanicilar olusturulamadi."
    return 1
}

run_test "Basarisiz kilitleme islemi" \
    1 "Kullanici zaten kilitli." \
    tui_run_action lock_user tui_test

run_test "Basarisiz kilit acma islemi" \
    1 "Kullanici kilitli durumda degil." \
    tui_run_action unlock_user tui_test

run_test "Basarisiz CSV islemi" \
    1 "Bazi kullanicilar olusturulamadi." \
    tui_run_action add_users_from_csv users.csv

# Test sonuclari

echo "========================================"
echo "Toplam test : $((PASSED + FAILED))"
echo "Basarili    : $PASSED"
echo "Basarisiz   : $FAILED"
echo "========================================"

[[ "$FAILED" -eq 0 ]]
