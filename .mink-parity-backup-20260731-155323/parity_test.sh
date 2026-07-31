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

    if python3 mink.py "$f" > "$RESULTS/$name.python.out" 2>&1; then
        cat "$RESULTS/$name.python.out"
    else
        echo "Python execution failed."
        cat "$RESULTS/$name.python.out"
    fi

    echo
    echo "--- Native ---"

    if ./mink-native "$f" > "$RESULTS/$name.native.out" 2>&1; then
        cat "$RESULTS/$name.native.out"
    else
        echo "Native execution failed."
        cat "$RESULTS/$name.native.out"
    fi

    echo
    echo "--- Comparison ---"

    if diff -u \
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

if [ "$FAIL" -eq 0 ]; then
    echo
    echo "========================================"
    echo " MINK 0.5.0 FULL NATIVE PARITY COMPLETE"
    echo "========================================"
    exit 0
else
    echo
    echo "========================================"
    echo " MINK 0.5.0 NATIVE PARITY INCOMPLETE"
    echo "========================================"
    exit 1
fi
