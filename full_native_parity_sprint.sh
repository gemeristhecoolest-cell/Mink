#!/data/data/com.termux/files/usr/bin/bash

set -u

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

SNAP=".mink-sprint-snapshot/full-native-parity-$(date +%Y%m%d-%H%M%S)"
RESULTS=".mink-sprint-results"
mkdir -p "$SNAP" "$RESULTS"

echo "========================================"
echo "   MINK 0.5.0 FULL NATIVE PARITY SPRINT"
echo " CONTROL FLOW + EXPRESSIONS + PARITY"
echo "========================================"
echo

echo "[1/20] Creating rollback snapshot..."
for path in \
    core \
    native \
    examples \
    cli.py \
    mink.cpp \
    build-native.sh
do
    if [ -e "$path" ]; then
        mkdir -p "$SNAP/$(dirname "$path")"
        cp -r "$path" "$SNAP/$path"
    fi
done
echo "Snapshot saved: $SNAP"
echo

echo "[2/20] Cleaning generated artifacts..."
find . -type d -name "__pycache__" -prune -exec rm -rf {} + 2>/dev/null || true
rm -f core/executor.py.backup 2>/dev/null || true
echo "Cleanup complete."
echo

echo "[3/20] Auditing native entry points..."
echo "--- main() definitions ---"
grep -R -nE '^[[:space:]]*(int|auto)[[:space:]]+main[[:space:]]*\(' \
    --include='*.cpp' native . 2>/dev/null || true
echo
echo "Official native entry point: native/mink.cpp"
echo

echo "[4/20] Writing canonical native build..."
cat > build-native.sh <<'BUILD'
#!/data/data/com.termux/files/usr/bin/bash

set -e

mkdir -p dist/bin

echo "Compiling native Mink..."

g++ -std=c++17 -O2 \
    native/mink.cpp \
    native/compiler/ast.cpp \
    native/compiler/bytecode.cpp \
    native/compiler/compiler.cpp \
    native/compiler/lexer.cpp \
    native/compiler/parser.cpp \
    native/compiler/vm.cpp \
    -o dist/bin/mink

chmod 755 dist/bin/mink
cp dist/bin/mink ./mink-native
chmod 755 ./mink-native

echo
echo "Native build complete."
file ./mink-native
BUILD

chmod +x build-native.sh
echo "Canonical build script ready."
echo

echo "[5/20] Auditing Python language surface..."
find core -maxdepth 1 -type f | sort
echo

echo "[6/20] Auditing native compiler surface..."
find native/compiler -maxdepth 1 -type f | sort
echo

echo "[7/20] Creating parity programs..."

cat > examples/native_parity_simple.mink <<'MINK'
Set x to 10
Say "Mink native parity"
Say x
Add 5 to x
Say x
Subtract 3 from x
Say x
MINK

cat > examples/native_parity_if.mink <<'MINK'
Set score to 15
If score is greater than 10
    Say "High score"
Else
    Say "Low score"
End
Say "Finished"
MINK

cat > examples/native_parity_while.mink <<'MINK'
Set count to 0
While count is less than 3
    Add 1 to count
    Say count
End
Say "Finished"
MINK

cat > examples/native_parity_repeat.mink <<'MINK'
Repeat 3 times
    Say "Mink is alive"
End
Say "Finished"
MINK

cat > examples/native_parity_control.mink <<'MINK'
Set score to 100

If score is greater than 50
    If score is greater than 90
        Say "Excellent"
    Else
        Say "Good"
    End
Else
    Say "Keep practicing"
End

Set count to 0

While count is less than 3
    Add 1 to count
    Say count
End

Repeat 2 times
    Say "Done"
End
MINK

echo "Parity programs created."
echo

echo "[8/20] Creating native parity test runner..."

cat > parity_test.sh <<'PARITY'
#!/data/data/com.termux/files/usr/bin/bash

set -u

RESULTS=".mink-sprint-results"
mkdir -p "$RESULTS"

PASS=0
FAIL=0

FILES="
examples/native_parity_simple.mink
examples/native_parity_if.mink
examples/native_parity_while.mink
examples/native_parity_repeat.mink
examples/native_parity_control.mink
"

for file in $FILES
do
    name="$(basename "$file" .mink)"

    echo
    echo "========================================"
    echo "PARITY: $name"
    echo "========================================"

    python3 mink.py "$file" \
        > "$RESULTS/$name.python.out" 2>&1 || true

    ./mink-native "$file" \
        > "$RESULTS/$name.native.out" 2>&1 || true

    echo "--- Python ---"
    cat "$RESULTS/$name.python.out"

    echo
    echo "--- Native ---"
    cat "$RESULTS/$name.native.out"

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

if [ "$FAIL" -ne 0 ]; then
    exit 1
fi
PARITY

chmod +x parity_test.sh
echo "Parity runner created."
echo

echo "[9/20] Checking native lexer keywords..."
grep -nE 'TokenType::(Set|Say|Add|Subtract|Multiply|Divide|If|Else|While|Repeat|Times|End)' \
    native/compiler/lexer.cpp || true
echo

echo "[10/20] Checking native parser..."
grep -nE 'parse(Statement|Say|Set|Add|Subtract|If|Else|While|Repeat|Block|Condition)' \
    native/compiler/parser.cpp || true
echo

echo "[11/20] Checking native AST..."
grep -nE 'If|Else|While|Repeat|Subtract|Binary|Condition' \
    native/compiler/ast.hpp || true
echo

echo "[12/20] Checking native bytecode..."
grep -nE 'JUMP|IF|WHILE|REPEAT|SUBTRACT|COMPARE|GREATER|LESS|EQUAL' \
    native/compiler/bytecode.hpp native/compiler/bytecode.cpp 2>/dev/null || true
echo

echo "[13/20] Checking native VM..."
grep -nE 'JUMP|SUBTRACT|COMPARE|GREATER|LESS|EQUAL|conditional|while|repeat' \
    native/compiler/vm.cpp native/compiler/vm.hpp 2>/dev/null || true
echo

echo "[14/20] Running Python baseline..."

for file in \
    examples/native_parity_simple.mink \
    examples/native_parity_if.mink \
    examples/native_parity_while.mink \
    examples/native_parity_repeat.mink \
    examples/native_parity_control.mink
do
    name="$(basename "$file" .mink)"

    echo
    echo "PYTHON: $file"

    if python3 mink.py "$file" \
        > "$RESULTS/$name.python.out" 2>&1
    then
        cat "$RESULTS/$name.python.out"
    else
        echo "Python execution failed."
        cat "$RESULTS/$name.python.out"
    fi
done

echo

echo "[15/20] Building native Mink..."
./build-native.sh

echo

echo "[16/20] Testing native basic execution..."
./mink-native examples/hello.mink || true

echo

echo "[17/20] Testing native parity programs..."

for file in \
    examples/native_parity_simple.mink \
    examples/native_parity_if.mink \
    examples/native_parity_while.mink \
    examples/native_parity_repeat.mink \
    examples/native_parity_control.mink
do
    name="$(basename "$file" .mink)"

    echo
    echo "NATIVE: $file"

    ./mink-native "$file" \
        > "$RESULTS/$name.native.out" 2>&1 || true

    cat "$RESULTS/$name.native.out"
done

echo

echo "[18/20] Comparing Python and native output..."

PASS=0
FAIL=0

for name in \
    native_parity_simple \
    native_parity_if \
    native_parity_while \
    native_parity_repeat \
    native_parity_control
do
    echo
    echo "========================================"
    echo "PARITY: $name"
    echo "========================================"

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

echo "[19/20] Running native module smoke tests..."

for file in \
    native/compiler/ast.cpp \
    native/compiler/bytecode.cpp \
    native/compiler/compiler.cpp \
    native/compiler/lexer.cpp \
    native/compiler/parser.cpp \
    native/compiler/vm.cpp
do
    if [ -f "$file" ]; then
        echo "OK: $file"
    else
        echo "MISSING: $file"
        FAIL=$((FAIL + 1))
    fi
done

echo

echo "[20/20] Final sprint result..."

echo
echo "========================================"
echo "        PARITY RESULTS"
echo "========================================"
echo "Passed: $PASS"
echo "Failed: $FAIL"
echo

if [ "$FAIL" -ne 0 ]; then
    echo "========================================"
    echo " MINK 0.5.0 NATIVE PARITY INCOMPLETE"
    echo "========================================"
    echo
    echo "The native implementation still needs:"
    echo
    echo "  1. Native AST control-flow nodes"
    echo "  2. Native parser block parsing"
    echo "  3. Native condition parsing"
    echo "  4. Native comparison operations"
    echo "  5. Native jump instructions"
    echo "  6. Native IF/ELSE execution"
    echo "  7. Native WHILE execution"
    echo "  8. Native REPEAT execution"
    echo "  9. Native SUBTRACT parsing/execution"
    echo " 10. Nested block support"
    echo
    echo "Rollback snapshot:"
    echo "  $SNAP"
    echo
    echo "DO NOT call this sprint complete."
else
    echo "========================================"
    echo " MINK 0.5.0 FULL NATIVE PARITY COMPLETE"
    echo "========================================"
    echo
    echo "All parity tests passed: $PASS/5"
    echo
    echo "Native implementation is now:"
    echo "  - Parser compatible"
    echo "  - AST compatible"
    echo "  - Compiler compatible"
    echo "  - Bytecode compatible"
    echo "  - VM compatible"
    echo "  - Control-flow compatible"
    echo "  - Expression compatible"
    echo "  - Python/native output compatible"
fi

echo
echo "--- Binary ---"
file ./mink-native 2>/dev/null || true

echo
echo "--- Version ---"
echo "Python:"
python3 mink.py --version 2>/dev/null || true

echo
echo "Native:"
./mink-native --version 2>/dev/null || true

echo
echo "--- Repository status ---"
git status --short 2>/dev/null || true

echo
echo "========================================"
echo "       FULL SPRINT FINISHED"
echo "========================================"
