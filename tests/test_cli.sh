#!/bin/bash

# CLI otomatik test betigi

BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)" || exit 1

ARAC="$BASE_DIR/arac.sh"

PASSED=0
FAILED=0

# Komutun cikti ve donus kodunu kontrol et
run_test() {
    local test_name="$1"
    local expected_status="$2"
    local expected_output="$3"

    shift 3

    local output
    local actual_status

    output=$("$ARAC" "$@" 2>&1)
    actual_status=$?

    if [[ "$actual_status" -eq "$expected_status" &&
          "$output" == *"$expected_output"* ]]; then

        echo "[BASARILI] $test_name"
        PASSED=$((PASSED + 1))
    else
        echo "[BASARISIZ] $test_name"
        echo "  Beklenen kod: $expected_status"
        echo "  Gercek kod: $actual_status"
        echo "  Beklenen metin: $expected_output"
        echo "  Gercek cikti: $output"

        FAILED=$((FAILED + 1))
    fi
}

echo "========================================"
echo "CLI OTOMATIK TESTLERI"
echo "========================================"

# Genel komut testleri

run_test "Varsayilan yardim ekrani" \
    0 "Kullanim:"

run_test "Yardim komutu" \
    0 "Kullanim:" --help

run_test "Surum komutu" \
    0 "Surum:" --version

run_test "Yardim fazla parametre" \
    1 "HATA:" --help deneme

run_test "Surum fazla parametre" \
    1 "HATA:" --version deneme

run_test "Bilinmeyen ana komut" \
    1 "Bilinmeyen komut" deneme

run_test "Bos ana komut" \
    1 "Bilinmeyen komut" ""

# Kullanici islemleri testleri

run_test "Kullanici listeleme" \
    0 "Sistemdeki kullanicilar" user list

run_test "Normal kullanici listeleme" \
    0 "Normal kullanicilar" user list-normal

run_test "Mevcut kullanici sorgulama" \
    0 "uid=" user info "$(id -un)"

run_test "Eksik kullanici alt komutu" \
    1 "HATA:" user

run_test "Eksik kullanici parametresi" \
    1 "HATA:" user info

run_test "Fazla kullanici parametresi" \
    1 "HATA:" user list deneme

run_test "Gecersiz kullanici adi" \
    1 "Gecersiz isim" user info '123!user'

run_test "Gecersiz kullanici komutu" \
    1 "HATA:" user deneme

# Grup islemleri testleri

run_test "Grup listeleme" \
    0 "Sistemdeki gruplar" group list

run_test "Mevcut grup sorgulama" \
    0 "root:" group info root

run_test "Eksik grup alt komutu" \
    1 "HATA:" group

run_test "Eksik grup parametresi" \
    1 "HATA:" group info

run_test "Fazla grup parametresi" \
    1 "HATA:" group list deneme

run_test "Gecersiz grup adi" \
    1 "Gecersiz isim" group info '123!grup'

run_test "Gecersiz grup komutu" \
    1 "HATA:" group deneme

# Grup uyeligi testleri

run_test "Kullanici gruplarini listeleme" \
    0 "$(id -gn)" membership list "$(id -un)"

run_test "Eksik uyelik alt komutu" \
    1 "HATA:" membership

run_test "Eksik uyelik parametresi" \
    1 "HATA:" membership list

run_test "Eksik uyelik ekleme parametresi" \
    1 "HATA:" membership add

run_test "Eksik uyelik cikarma parametresi" \
    1 "HATA:" membership remove

run_test "Gecersiz uyelik kullanici adi" \
    1 "Gecersiz isim" membership list '123!user'

run_test "Gecersiz uyelik komutu" \
    1 "HATA:" membership deneme

# Test sonuclari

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

