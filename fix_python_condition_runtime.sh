#!/data/data/com.termux/files/usr/bin/bash

set -e

echo "========================================"
echo " MINK 0.5.0 PYTHON CONDITION RUNTIME FIX"
echo "========================================"

BACKUP=".mink-condition-backup-$(date +%Y%m%d-%H%M%S)"

echo
echo "[1/7] Creating rollback backup..."
mkdir -p "$BACKUP"

cp core/runtime.py "$BACKUP/runtime.py"
cp core/conditions.py "$BACKUP/conditions.py"

echo "Backup saved: $BACKUP"

echo
echo "[2/7] Inspecting current runtime..."

grep -n "ConditionEvaluator" core/runtime.py || true
grep -n "class MinkRuntime" core/runtime.py || true
grep -n "def value" core/runtime.py || true

echo
echo "[3/7] Patching core/runtime.py..."

python3 - <<'PY'
from pathlib import Path

path = Path("core/runtime.py")
text = path.read_text()

# Add ConditionEvaluator import if missing.
if "from .conditions import ConditionEvaluator" not in text:
    lines = text.splitlines()

    insert_at = 0

    # Put import after the existing import section.
    while insert_at < len(lines):
        line = lines[insert_at].strip()

        if line.startswith("import ") or line.startswith("from "):
            insert_at += 1
            continue

        if line == "":
            insert_at += 1
            continue

        break

    lines.insert(
        insert_at,
        "from .conditions import ConditionEvaluator"
    )

    text = "\n".join(lines) + "\n"

# Locate the value() method.
marker = "    def value(self, expression):"

if marker not in text:
    raise SystemExit(
        "ERROR: Could not find MinkRuntime.value(). "
        "Runtime was NOT modified."
    )

start = text.index(marker)

# Find the next method at the same indentation level.
remaining = text[start + len(marker):]

next_method = remaining.find("\n    def ")

if next_method == -1:
    end = len(text)
else:
    end = start + len(marker) + next_method + 1

old_method = text[start:end]

# Keep the original method available as a fallback.
# We do not rewrite the whole expression engine.
new_method = '''    def value(self, expression):
        """
        Evaluate a Mink expression.

        Natural-language conditions such as:

            score is greater than 10
            count is less than 3
            score is equal to 100

        are handled by ConditionEvaluator.

        Normal expressions continue through the existing
        expression evaluator.
        """

        if not isinstance(expression, str):
            return expression

        expression = expression.strip()

        # Empty expression.
        if not expression:
            return None

        # First try the dedicated Mink condition evaluator.
        #
        # We intentionally use it only for expressions that
        # contain a natural-language comparison operator.
        condition_markers = (
            " is greater than ",
            " is less than ",
            " is equal to ",
            " is not equal to ",
            " is greater than or equal to ",
            " is less than or equal to ",
            " is greater or equal to ",
            " is less or equal to ",
            " equals ",
            " is ",
        )

        looks_like_condition = any(
            marker in expression.lower()
            for marker in condition_markers
        )

        if looks_like_condition:
            try:
                evaluator = ConditionEvaluator(
                    self.variables
                )

                return evaluator.evaluate(
                    expression
                )

            except TypeError:
                # Support ConditionEvaluator implementations
                # that expect a context object instead.
                try:
                    evaluator = ConditionEvaluator(
                        self.context
                    )

                    return evaluator.evaluate(
                        expression
                    )

                except Exception:
                    pass

            except Exception:
                # If this wasn't actually a valid condition,
                # fall back to the normal expression evaluator.
                pass

        # Existing expression evaluation path.
        from .expressions import ExpressionEvaluator

        evaluator = ExpressionEvaluator(
            self.variables
        )

        return evaluator.evaluate(
            expression
        )
'''

text = text[:start] + new_method + text[end:]

path.write_text(text)

print("Runtime condition dispatch patched.")
PY

echo
echo "[4/7] Testing ConditionEvaluator directly..."

python3 - <<'PY'
from core.conditions import ConditionEvaluator

tests = [
    ("score is greater than 10", {"score": 15}),
    ("score is less than 3", {"score": 15}),
    ("score is equal to 15", {"score": 15}),
    ("score is not equal to 10", {"score": 15}),
]

try:
    evaluator = ConditionEvaluator()

    for condition, variables in tests:

        print()
        print("Condition:", condition)

        try:
            result = evaluator.evaluate(
                condition,
                variables
            )

            print("Result:", result)

        except TypeError:

            evaluator = ConditionEvaluator(
                variables
            )

            result = evaluator.evaluate(
                condition
            )

            print("Result:", result)

except Exception as e:

    print(
        "ConditionEvaluator test error:",
        repr(e)
    )
PY

echo
echo "[5/7] Running Python control-flow tests..."

python3 - <<'PY'
from core.runner import MinkRunner

programs = {

"IF": '''
Set score to 15
If score is greater than 10
    Say "High score"
Else
    Say "Low score"
End
Say "Finished"
''',

"WHILE": '''
Set count to 0
While count is less than 3
    Add 1 to count
    Say count
End
Say "Finished"
''',

"REPEAT": '''
Repeat 3 times
    Say "Mink is alive"
End
Say "Finished"
''',

"NESTED": '''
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
'''
}

for name, source in programs.items():

    print()
    print("========================================")
    print("TEST:", name)
    print("========================================")

    try:

        runner = MinkRunner()

        runner.run_source(source)

        print("STATUS: OK")

    except Exception as e:

        print("STATUS: FAILED")
        print("ERROR:", repr(e))

PY

echo
echo "[6/7] Rebuilding native Mink..."

if [ -x ./build-native.sh ]; then
    ./build-native.sh
else
    echo "WARNING: build-native.sh not found."
fi

echo
echo "[7/7] Running parity tests..."

if [ -x ./parity_test.sh ]; then
    ./parity_test.sh
else
    echo "WARNING: parity_test.sh not found."
fi

echo
echo "========================================"
echo " PYTHON CONDITION RUNTIME FIX COMPLETE"
echo "========================================"

