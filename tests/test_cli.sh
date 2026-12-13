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

run_test "Acik CLI secimi" \
    0 "Kullanim:" --cli

run_test "CLI yardim komutu" \
    0 "report all" --cli --help

run_test "CLI kullanici listeleme" \
    0 "Normal kullanicilar" --cli user list-normal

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

# Hesap kilitleme parametre testleri

run_test "Eksik kilitleme parametresi" \
    1 "HATA:" user lock

run_test "Fazla kilitleme parametresi" \
    1 "HATA:" user lock deneme fazla

run_test "Gecersiz kilitleme kullanici adi" \
    1 "Gecersiz isim" user lock '123!user'

run_test "Eksik kilit acma parametresi" \
    1 "HATA:" user unlock

run_test "Fazla kilit acma parametresi" \
    1 "HATA:" user unlock deneme fazla

run_test "Gecersiz kilit acma kullanici adi" \
    1 "Gecersiz isim" user unlock '123!user'

# CSV parametre testleri

run_test "Eksik CSV parametresi" \
    1 "HATA:" user import-csv

run_test "Fazla CSV parametresi" \
    1 "HATA:" user import-csv deneme.csv fazla

run_test "Bos CSV dosya adi" \
    1 "CSV dosyasi belirtilmedi" user import-csv ""

run_test "Bulunamayan CSV dosyasi" \
    1 "CSV dosyasi bulunamadi" \
    user import-csv "$BASE_DIR/examples/olmayan_test_dosyasi.csv"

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

# Raporlama testleri

run_test "Kullanici raporu" \
    0 "KULLANICI RAPORU" report users

run_test "Sudo grubu raporu" \
    0 "SUDO GRUBU UYELERI RAPORU" report sudo

run_test "CLI kullanici raporu" \
    0 "KULLANICI RAPORU" --cli report users

run_test "Eksik rapor parametresi" \
    1 "HATA:" report

run_test "Fazla rapor parametresi" \
    1 "HATA:" report users fazla

run_test "Gecersiz rapor turu" \
    1 "Gecersiz rapor turu" report deneme
# Cron parametre testleri

run_test "Cron yardim ekrani" \
    0 "cron add" --help

run_test "Eksik Cron alt komutu" \
    1 "HATA:" cron

run_test "Gecersiz Cron alt komutu" \
    1 "HATA:" cron deneme

run_test "Eksik Cron zaman parametresi" \
    1 "HATA:" cron add 8

run_test "Fazla Cron zaman parametresi" \
    1 "HATA:" cron add 8 30 fazla

run_test "Gecersiz Cron saati" \
    1 "Gecersiz saat" cron add 25 30

run_test "Gecersiz Cron dakikasi" \
    1 "Gecersiz saat" cron add 8 65

run_test "Cron listeleme fazla parametre" \
    1 "HATA:" cron list fazla

run_test "Cron kaldirma fazla parametre" \
    1 "HATA:" cron remove fazla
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
