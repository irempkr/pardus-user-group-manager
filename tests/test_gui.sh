#!/bin/bash
# shellcheck disable=SC2317

BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)" || exit 1

# shellcheck source=interfaces/gui.sh
source "$BASE_DIR/interfaces/gui.sh" || exit 1

APP_NAME="GUI Test"
APP_VERSION="1.0.0"

PASSED=0
FAILED=0

# Gercek Zenity penceresi yerine test ciktisi
zenity() {
    if [[ "$1" == "--text-info" ]]; then
        cat
    fi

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

mock_success() {
    echo "Islem basarili."
}

mock_failure() {
    echo "Islem basarisiz."
    return 1
}

mock_arguments() {
    printf '<%s>\n' "$@"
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
echo "GUI OTOMATIK TESTLERI"
echo "========================================"

# Pencere testleri

run_test "Bilgilendirme penceresi" \
    0 "--info" gui_message "Test mesaji"

run_test "Hata penceresi" \
    0 "--error" gui_error "Test hatasi"

run_test "Onay penceresi" \
    0 "--question" gui_confirm "Onayliyor musunuz?"

run_test "Varsayilan iptal secenegi" \
    0 "--default-cancel" gui_confirm "Onay"

run_test "Basarili islem penceresi" \
    0 "--text-info" gui_show_output mock_success

run_test "Basarisiz islem penceresi" \
    1 "Islem basarisiz." gui_show_output mock_failure

run_test "Basarili islem metni" \
    0 "Islem basarili." gui_show_output mock_success

run_test "Bosluk iceren parametre aktarimi" \
    0 "<Deneme Kullanici>" \
    gui_show_output mock_arguments "Deneme Kullanici"

# Veri giris pencereleri

run_test "Kullanici adi girisi" \
    0 "--entry" gui_input_username

run_test "Grup adi girisi" \
    0 "--entry" gui_input_groupname

run_test "Aciklama girisi" \
    0 "--entry" gui_input_fullname

# Ortak fonksiyon yonlendirme testleri

run_test "Kullanici ekleme yonlendirmesi" \
    0 "add_user <gui_test>" \
    gui_run_action add_user gui_test

run_test "Kullanici guncelleme yonlendirmesi" \
    0 "update_user <gui_test> <Deneme Kullanici>" \
    gui_run_action update_user gui_test "Deneme Kullanici"

run_test "Kullanici silme yonlendirmesi" \
    0 "delete_user <gui_test>" \
    gui_run_action delete_user gui_test

run_test "Grup ekleme yonlendirmesi" \
    0 "add_group <gui_grup>" \
    gui_run_action add_group gui_grup

run_test "Grup silme yonlendirmesi" \
    0 "delete_group <gui_grup>" \
    gui_run_action delete_group gui_grup

run_test "Gruba ekleme yonlendirmesi" \
    0 "add_user_to_group <gui_test> <gui_grup>" \
    gui_run_action add_user_to_group gui_test gui_grup

run_test "Gruptan cikarma yonlendirmesi" \
    0 "remove_user_from_group <gui_test> <gui_grup>" \
    gui_run_action remove_user_from_group gui_test gui_grup

# Yeni kullanici islemleri

run_test "Kullanici kilitleme yonlendirmesi" \
    0 "lock_user <gui_test>" \
    gui_run_action lock_user gui_test

run_test "Kullanici kilit acma yonlendirmesi" \
    0 "unlock_user <gui_test>" \
    gui_run_action unlock_user gui_test

run_test "CSV islem yonlendirmesi" \
    0 "add_users_from_csv <examples/users.csv>" \
    gui_run_action add_users_from_csv examples/users.csv

run_test "Bosluk iceren CSV dosya yolu" \
    0 "add_users_from_csv <ornek dosyalar/users.csv>" \
    gui_run_action add_users_from_csv "ornek dosyalar/users.csv"

# Parametre ve hata kontrolleri

run_test "Gecersiz islem" \
    1 "Geçersiz işlem." \
    gui_run_action bilinmeyen

run_test "Eksik islem adi" \
    1 "Geçersiz işlem." \
    gui_run_action

run_test "Eksik parametre" \
    1 "Geçersiz parametre sayısı." \
    gui_run_action add_user

run_test "Fazla parametre" \
    1 "Geçersiz parametre sayısı." \
    gui_run_action add_group grup_test fazla

run_test "Eksik uyelik parametresi" \
    1 "Geçersiz parametre sayısı." \
    gui_run_action add_user_to_group gui_test

run_test "Eksik kilitleme parametresi" \
    1 "Geçersiz parametre sayısı." \
    gui_run_action lock_user

run_test "Fazla kilitleme parametresi" \
    1 "Geçersiz parametre sayısı." \
    gui_run_action lock_user gui_test fazla

run_test "Eksik kilit acma parametresi" \
    1 "Geçersiz parametre sayısı." \
    gui_run_action unlock_user

run_test "Fazla kilit acma parametresi" \
    1 "Geçersiz parametre sayısı." \
    gui_run_action unlock_user gui_test fazla

run_test "Eksik CSV parametresi" \
    1 "Geçersiz parametre sayısı." \
    gui_run_action add_users_from_csv

run_test "Fazla CSV parametresi" \
    1 "Geçersiz parametre sayısı." \
    gui_run_action add_users_from_csv users.csv fazla

# Basarisiz yonetim islemlerini taklit et

add_user() {
    echo "Yetki veya islem hatasi."
    return 1
}

lock_user() {
    echo "Kullanici kilitlenemedi."
    return 1
}

unlock_user() {
    echo "Kullanici kilidi acilamadi."
    return 1
}

add_users_from_csv() {
    echo "Toplu kullanici olusturma basarisiz."
    return 1
}

run_test "Basarisiz yonetim islemi" \
    1 "Yetki veya islem hatasi." \
    gui_run_action add_user gui_test

run_test "Basarisiz kilitleme islemi" \
    1 "Kullanici kilitlenemedi." \
    gui_run_action lock_user gui_test

run_test "Basarisiz kilit acma islemi" \
    1 "Kullanici kilidi acilamadi." \
    gui_run_action unlock_user gui_test

run_test "Basarisiz CSV islemi" \
    1 "Toplu kullanici olusturma basarisiz." \
    gui_run_action add_users_from_csv users.csv

run_test "Program bilgileri penceresi" \
    0 "Program Bilgileri" \
    gui_show_about

# Onay ve iptal testleri

mock_confirm_yes() {
    zenity() {
        return 0
    }

    gui_confirm "Test"
}

mock_confirm_no() {
    zenity() {
        return 1
    }

    gui_confirm "Test"
}

mock_confirm_close() {
    zenity() {
        return 255
    }

    gui_confirm "Test"
}

run_test "Evet onay kontrolu" \
    0 "" mock_confirm_yes

run_test "Hayir iptal kontrolu" \
    1 "" mock_confirm_no

run_test "Pencere kapatma kontrolu" \
    255 "" mock_confirm_close
# Cron zaman girisi testleri

CRON_REPORT_HOUR=8
CRON_REPORT_MINUTE=0

run_test "Cron saat giris penceresi" \
    0 "Saat giriniz (0-23):" \
    gui_input_cron_hour

run_test "Cron dakika giris penceresi" \
    0 "Dakika giriniz (0-59):" \
    gui_input_cron_minute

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
    gui_validate_cron_time 14 30

run_test "Gecersiz Cron saat dogrulamasi" \
    1 "Gecersiz saat veya dakika." \
    gui_validate_cron_time 25 30

run_test "Gecersiz Cron dakika dogrulamasi" \
    1 "Gecersiz saat veya dakika." \
    gui_validate_cron_time 14 65

# Cron taklit fonksiyonlari

cron_add_report() {
    if [[ $# -eq 0 ]]; then
        echo "Varsayilan saatte gorev eklendi."
    else
        printf 'cron_add_report <%s> <%s>\n' "$1" "$2"
    fi

    return 0
}

cron_list_reports() {
    echo "Zamanlanmis gorevler listelendi."
    return 0
}

cron_remove_report() {
    echo "Zamanlanmis gorev kaldirildi."
    return 0
}

# Cron yonlendirme testleri

run_test "Varsayilan Cron gorevi ekleme" \
    0 "Varsayilan saatte gorev eklendi." \
    gui_run_action cron_add_report

run_test "Ozel saatte Cron gorevi ekleme" \
    0 "cron_add_report <14> <30>" \
    gui_run_action cron_add_report 14 30

run_test "Cron gorevlerini listeleme" \
    0 "Zamanlanmis gorevler listelendi." \
    gui_run_action cron_list_reports

run_test "Cron gorevi kaldirma" \
    0 "Zamanlanmis gorev kaldirildi." \
    gui_run_action cron_remove_report

# Cron parametre kontrolleri

run_test "Eksik Cron zaman parametresi" \
    1 "Geçersiz parametre sayısı." \
    gui_run_action cron_add_report 14

run_test "Fazla Cron zaman parametresi" \
    1 "Geçersiz parametre sayısı." \
    gui_run_action cron_add_report 14 30 fazla

run_test "Cron listeleme fazla parametre" \
    1 "Geçersiz parametre sayısı." \
    gui_run_action cron_list_reports fazla

run_test "Cron kaldirma fazla parametre" \
    1 "Geçersiz parametre sayısı." \
    gui_run_action cron_remove_report fazla

# Basarisiz Cron islemlerini taklit et

cron_add_report() {
    echo "Zamanlanmis raporlama gorevi zaten mevcut."
    return 1
}

cron_list_reports() {
    echo "Crontab okunamadi."
    return 1
}

cron_remove_report() {
    echo "Kaldirilacak raporlama gorevi bulunamadi."
    return 1
}

run_test "Basarisiz Cron gorevi ekleme" \
    1 "zaten mevcut" \
    gui_run_action cron_add_report

run_test "Basarisiz Cron listeleme" \
    1 "Crontab okunamadi." \
    gui_run_action cron_list_reports

run_test "Basarisiz Cron gorevi kaldirma" \
    1 "Kaldirilacak raporlama gorevi bulunamadi." \
    gui_run_action cron_remove_report
# Test sonuclari

echo "========================================"
echo "TEST SONUCLARI"
echo "========================================"
echo "Toplam test : $((PASSED + FAILED))"
echo "Basarili    : $PASSED"
echo "Basarisiz   : $FAILED"
echo "========================================"

[[ "$FAILED" -eq 0 ]]
