#!/usr/bin/env bash

set -u

RESULTS=".mink-sprint-results"
mkdir -p "$RESULTS"

PASS=0
FAIL=0

FILES=(
    examples/native_parity_simple.mink
    examples/native_parity_if.mink
    examples/native_parity_while.mink
    examples/native_parity_repeat.mink
    examples/native_parity_control.mink
)

for f in "${FILES[@]}"; do

    name="$(basename "$f" .mink)"

    echo
    echo "========================================"
    echo "PARITY: $name"
    echo "========================================"

    echo "--- Python ---"

    python3 mink.py "$f" \
        > "$RESULTS/$name.python.out" 2>&1

    PYTHON_STATUS=$?

    cat "$RESULTS/$name.python.out"

    if [ "$PYTHON_STATUS" -ne 0 ]; then
        echo
        echo "PYTHON EXECUTION FAILED"
    fi

    echo
    echo "--- Native ---"

    ./mink-native "$f" \
        > "$RESULTS/$name.native.out" 2>&1

    NATIVE_STATUS=$?

    cat "$RESULTS/$name.native.out"

    if [ "$NATIVE_STATUS" -ne 0 ]; then
        echo
        echo "NATIVE EXECUTION FAILED"
    fi

    echo
    echo "--- Comparison ---"

    if [ "$PYTHON_STATUS" -eq 0 ] \
        && [ "$NATIVE_STATUS" -eq 0 ] \
        && diff -u \
            "$RESULTS/$name.python.out" \
            "$RESULTS/$name.native.out"
    then

        echo "PARITY OK"

        PASS=$((PASS + 1))

    else

        echo "PARITY FAIL"

        FAIL=$((FAIL + 1))

    fi

done

echo
echo "========================================"
echo "PARITY RESULTS"
echo "========================================"

echo "Passed: $PASS"
echo "Failed: $FAIL"

echo

if [ "$PASS" -eq 5 ] && [ "$FAIL" -eq 0 ]; then

    echo "========================================"
    echo " MINK 0.5.0 FULL NATIVE PARITY COMPLETE"
    echo "========================================"

    echo
    echo "All 5 parity programs passed."

    exit 0

else

    echo "========================================"
    echo " MINK 0.5.0 NATIVE PARITY INCOMPLETE"
    echo "========================================"

    echo
    echo "Required result:"
    echo "  Passed: 5"
    echo "  Failed: 0"

    exit 1

fi
