#!/bin/bash

# Cron otomatik test betigi

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)" || exit 1

TEST_DIR=$(mktemp -d) || exit 1
trap 'rm -rf -- "$TEST_DIR"' EXIT

BASE_DIR="$TEST_DIR"
MOCK_CRONTAB="$TEST_DIR/crontab.txt"

PASSED=0
FAILED=0

# shellcheck source=lib/common.sh
source "$PROJECT_DIR/lib/common.sh"

# shellcheck source=lib/cron.sh
source "$PROJECT_DIR/lib/cron.sh"

CRON_REPORT_HOUR=8
CRON_REPORT_MINUTE=0
CRON_REPORT_FILE="logs/cron_report.log"
CRON_ERROR_FILE="logs/cron_error.log"

MOCK_READ_ERROR=0
MOCK_WRITE_ERROR=0

# Gercek crontab yerine test dosyasini kullan
# shellcheck disable=SC2317
crontab() {
    case "${1:-}" in
        -l)
            if [[ "$MOCK_READ_ERROR" -eq 1 ]]; then
                echo "Crontab okuma hatasi" >&2
                return 1
            fi

            if [[ -f "$MOCK_CRONTAB" ]]; then
                cat "$MOCK_CRONTAB"
            else
                echo "no crontab for $(id -un)" >&2
                return 1
            fi
            ;;

        -)
            if [[ "$MOCK_WRITE_ERROR" -eq 1 ]]; then
                echo "Crontab yazma hatasi" >&2
                return 1
            fi

            cat > "$MOCK_CRONTAB"
            ;;

        *)
            return 1
            ;;
    esac
}

# Test sonucunu kontrol et
run_test() {
    local test_name="$1"
    local expected_status="$2"
    local expected_output="$3"

    shift 3

    local output
    local actual_status

    output=$("$@" 2>&1)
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
echo "CRON OTOMATIK TESTLERI"
echo "========================================"

# Zaman dogrulama testleri

run_test "Gecerli saat ve dakika" \
    0 "" cron_validate_time 8 30

run_test "En dusuk saat ve dakika" \
    0 "" cron_validate_time 0 0

run_test "En yuksek saat ve dakika" \
    0 "" cron_validate_time 23 59

run_test "Basta sifir bulunan zaman" \
    0 "" cron_validate_time 08 09

run_test "Gecersiz saat" \
    1 "Gecersiz saat" cron_validate_time 24 0

run_test "Gecersiz dakika" \
    1 "Gecersiz saat" cron_validate_time 8 60

run_test "Sayisal olmayan saat" \
    1 "sayisal olmalidir" cron_validate_time abc 30

run_test "Negatif saat" \
    1 "sayisal olmalidir" cron_validate_time -1 30

run_test "Eksik zaman parametresi" \
    1 "sayisal olmalidir" cron_validate_time 8

# Bos crontab testleri

run_test "Bos crontab okuma" \
    0 "" cron_read_tasks

run_test "Bos gorev listeleme" \
    0 "gorevi bulunamadi" cron_list_reports

run_test "Olmayan gorevi kaldirma" \
    1 "Kaldirilacak" cron_remove_report

# Mevcut bagimsiz gorev

OTHER_TASK="15 10 * * * /bin/true"

printf '%s\n' "$OTHER_TASK" > "$MOCK_CRONTAB"

# Gorev ekleme testleri

run_test "Varsayilan raporlama gorevi ekleme" \
    0 "08:00" cron_add_report

run_test "Varsayilan cron zamanlamasi" \
    0 "0 8 * * *" cron_read_tasks

run_test "Mevcut gorevin korunmasi" \
    0 "$OTHER_TASK" cron_read_tasks

run_test "Rapor cikti yonlendirmesi" \
    0 ">> \"$BASE_DIR/logs/cron_report.log\"" \
    cron_read_tasks

run_test "Hata cikti yonlendirmesi" \
    0 "2>> \"$BASE_DIR/logs/cron_error.log\"" \
    cron_read_tasks

run_test "Rapor dosyasinin olusturulmasi" \
    0 "" test -f "$BASE_DIR/logs/cron_report.log"

run_test "Hata dosyasinin olusturulmasi" \
    0 "" test -f "$BASE_DIR/logs/cron_error.log"

run_test "Rapor dosyasi izinleri" \
    0 "600" stat -c '%a' "$BASE_DIR/logs/cron_report.log"

run_test "Hata dosyasi izinleri" \
    0 "600" stat -c '%a' "$BASE_DIR/logs/cron_error.log"

run_test "Tekrar gorev ekleme" \
    1 "zaten mevcut" cron_add_report

run_test "Eklenen gorevi listeleme" \
    0 "pardus-user-group-manager-report" cron_list_reports

# Gorev kaldirma testleri

run_test "Gorev kaldirma" \
    0 "gorevi kaldirildi" cron_remove_report

run_test "Kaldirma sonrasi listeleme" \
    0 "gorevi bulunamadi" cron_list_reports

run_test "Kaldirma sonrasi diger gorevin korunmasi" \
    0 "$OTHER_TASK" cron_read_tasks

# Ozel saat testleri

run_test "Ozel saatte gorev ekleme" \
    0 "14:30" cron_add_report 14 30

run_test "Ozel cron zamanlamasi" \
    0 "30 14 * * *" cron_read_tasks

run_test "Ozel gorevi kaldirma" \
    0 "gorevi kaldirildi" cron_remove_report

# Crontab hata testleri

MOCK_READ_ERROR=1

run_test "Crontab okuma hatasi" \
    1 "Crontab okunamadi" cron_read_tasks

run_test "Okuma hatasinda gorev ekleme" \
    1 "Crontab okunamadi" cron_add_report

MOCK_READ_ERROR=0
MOCK_WRITE_ERROR=1

run_test "Crontab yazma hatasi" \
    1 "Cron gorevi eklenemedi" cron_add_report

MOCK_WRITE_ERROR=0
# Bos ve hatali Cron parametre testleri

run_test "Bos saat parametresi" \
    1 "sayisal olmalidir" cron_add_report "" 30

run_test "Bos dakika parametresi" \
    1 "sayisal olmalidir" cron_add_report 14 ""

run_test "Iki bos zaman parametresi" \
    1 "sayisal olmalidir" cron_add_report "" ""

run_test "Eksik Cron ekleme parametresi" \
    1 "Gecersiz Cron parametre sayisi" cron_add_report 14

run_test "Fazla Cron ekleme parametresi" \
    1 "Gecersiz Cron parametre sayisi" cron_add_report 14 30 fazla

run_test "Hatali parametre sonrasi gorev olusmamasi" \
    0 "gorevi bulunamadi" cron_list_reports

run_test "Hatali parametre sonrasi diger gorevin korunmasi" \
    0 "$OTHER_TASK" cron_read_tasks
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
