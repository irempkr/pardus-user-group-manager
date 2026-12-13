#!/bin/bash

BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)" || exit 1

PASSED=0
FAILED=0

TEST_FILES=(
    "test_cli.sh"
    "test_tui.sh"
    "test_tui_actions.sh"
    "test_gui.sh"
    "test_cron.sh"
)

echo "========================================"
echo "GENEL PROJE TESTLERI"
echo "========================================"

for test_file in "${TEST_FILES[@]}"; do

    echo
    echo "Calistirilan test: $test_file"
    echo "----------------------------------------"

    if bash "$BASE_DIR/tests/$test_file"; then
        PASSED=$((PASSED + 1))
    else
        FAILED=$((FAILED + 1))
    fi

done

echo
echo "========================================"
echo "GENEL TEST OZETI"
echo "========================================"
echo "Toplam test dosyasi : $((PASSED + FAILED))"
echo "Basarili dosya      : $PASSED"
echo "Basarisiz dosya     : $FAILED"
echo "========================================"

if [[ "$FAILED" -eq 0 ]]; then
    echo "Tum testler basariyla tamamlandi."
    exit 0
else
    echo "Basarisiz testler bulunuyor."
    exit 1
fi
