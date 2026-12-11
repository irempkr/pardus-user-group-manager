#!/bin/bash
# shellcheck disable=SC2317

BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)" || exit 1

# shellcheck source=interfaces/gui.sh
source "$BASE_DIR/interfaces/gui.sh" || exit 1

APP_NAME="GUI Test"
APP_VERSION="1.0.0"

PASSED=0
FAILED=0

zenity() {
    printf '%s\n' "$@"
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
        echo "Cikti: $output"
        FAILED=$((FAILED + 1))
    fi
}

echo "========================================"
echo "GUI OTOMATIK TESTLERI"
echo "========================================"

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

run_test "Kullanici adi girisi" \
    0 "--entry" gui_input_username

run_test "Grup adi girisi" \
    0 "--entry" gui_input_groupname

run_test "Aciklama girisi" \
    0 "--entry" gui_input_fullname

run_test "Kullanici ekleme yonlendirmesi" \
    0 "add_user gui_test" \
    gui_run_action add_user gui_test

run_test "Kullanici guncelleme yonlendirmesi" \
    0 "update_user gui_test Deneme Kullanici" \
    gui_run_action update_user gui_test "Deneme Kullanici"

run_test "Kullanici silme yonlendirmesi" \
    0 "delete_user gui_test" \
    gui_run_action delete_user gui_test

run_test "Grup ekleme yonlendirmesi" \
    0 "add_group gui_grup" \
    gui_run_action add_group gui_grup

run_test "Grup silme yonlendirmesi" \
    0 "delete_group gui_grup" \
    gui_run_action delete_group gui_grup

run_test "Gruba ekleme yonlendirmesi" \
    0 "add_user_to_group gui_test gui_grup" \
    gui_run_action add_user_to_group gui_test gui_grup

run_test "Gruptan cikarma yonlendirmesi" \
    0 "remove_user_from_group gui_test gui_grup" \
    gui_run_action remove_user_from_group gui_test gui_grup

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

run_test "Program bilgileri penceresi" \
    0 "Program Bilgileri" \
    gui_show_about

echo "========================================"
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

echo "TEST SONUCLARI"
echo "========================================"
echo "Toplam test : $((PASSED + FAILED))"
echo "Basarili    : $PASSED"
echo "Basarisiz   : $FAILED"
echo "========================================"

[[ "$FAILED" -eq 0 ]]
