#!/usr/bin/env bash
set -e

echo "========================================"
echo " MINK 0.5.0 PARITY REPAIR SPRINT"
echo " PYTHON PARSER + NATIVE PARITY"
echo "========================================"

ROOT="$(pwd)"
BACKUP=".mink-parity-backup-$(date +%Y%m%d-%H%M%S)"

echo
echo "[1/10] Creating rollback backup..."
mkdir -p "$BACKUP"

if [ -f core/program_parser.py ]; then
    cp core/program_parser.py "$BACKUP/program_parser.py"
fi

if [ -f parity_test.sh ]; then
    cp parity_test.sh "$BACKUP/parity_test.sh"
fi

echo "Backup saved: $BACKUP"

echo
echo "[2/10] Rewriting Python ProgramParser..."

cat > core/program_parser.py <<'PYTHON'
from .ast import (
    Program,
    Say,
    SetVariable,
    Add,
    Subtract,
    If,
    While,
    Function,
    Call,
)


class ProgramParser:
    """
    Canonical Mink program parser.

    Supported syntax:

        Say "Hello"

        Set score to 10
        Set name to "Mink"

        Add 5 to score
        Subtract 3 from score

        If score is greater than 10
            Say "High"
        Else
            Say "Low"
        End

        While count is less than 3
            Add 1 to count
            Say count
        End

        Repeat 3 times
            Say "Hello"
        End

    Nested control-flow blocks are supported.

    Function definitions continue to use:

        Function greet:
            Say "Hello"
        End

    Function calls:

        greet()

    """

    def parse(self, source):
        lines = source.splitlines()

        # Keep indentation because it is useful for legacy
        # function syntax, but control-flow blocks primarily
        # use explicit End markers.
        lines = [
            line
            for line in lines
            if line.strip()
            and not line.strip().startswith("#")
        ]

        statements, _ = self._parse_block(
            lines,
            0,
            stop_tokens=None
        )

        return Program(statements)

    # ---------------------------------------------------------
    # Helpers
    # ---------------------------------------------------------

    def _indent(self, line):
        return len(line) - len(line.lstrip())

    def _is_end(self, text):
        return text.lower() == "end"

    def _is_else(self, text):
        return text.lower() == "else"

    def _parse_value_or_call(self, value):
        """
        Convert a function-call-looking value into Call AST.
        Otherwise return the raw value string, matching the
        existing SetVariable behavior.
        """

        value = value.strip()

        if "(" in value and value.endswith(")"):
            name = value.split("(", 1)[0].strip()

            args = value[
                len(name) + 1:-1
            ].strip()

            arguments = []

            if args:
                arguments = [
                    x.strip()
                    for x in args.split(",")
                ]

            return Call(
                name,
                arguments
            )

        return value

    def _parse_call(self, text):
        name = text.split(
            "(",
            1
        )[0].strip()

        args = text[
            len(name) + 1:-1
        ].strip()

        arguments = []

        if args:
            arguments = [
                x.strip()
                for x in args.split(",")
            ]

        return Call(
            name,
            arguments
        )

    # ---------------------------------------------------------
    # Block parser
    # ---------------------------------------------------------

    def _parse_block(
        self,
        lines,
        index,
        stop_tokens=None
    ):
        """
        Parse statements until:

            End
            Else

        or end-of-file.

        Returns:

            (statements, next_index)

        Explicit End markers are consumed by the block parser.
        """

        if stop_tokens is None:
            stop_tokens = set()

        statements = []

        while index < len(lines):

            raw_line = lines[index]
            text = raw_line.strip()

            if not text:
                index += 1
                continue

            lower = text.lower()

            # Stop markers belong to the parent block.
            if lower in stop_tokens:
                break

            if lower == "end":
                break

            if lower == "else":
                break

            # -------------------------------------------------
            # SAY
            # -------------------------------------------------

            if lower.startswith("say "):

                statements.append(
                    Say(
                        text[4:].strip()
                    )
                )

                index += 1
                continue

            # -------------------------------------------------
            # SET
            # -------------------------------------------------

            if lower.startswith("set "):

                parts = text.split(
                    " to ",
                    1
                )

                if len(parts) == 2:

                    variable = parts[0][4:].strip()
                    value = parts[1].strip()

                    statements.append(
                        SetVariable(
                            variable,
                            self._parse_value_or_call(
                                value
                            )
                        )
                    )

                index += 1
                continue

            # -------------------------------------------------
            # ADD
            # -------------------------------------------------

            if lower.startswith("add "):

                parts = text.split(
                    " to ",
                    1
                )

                if len(parts) == 2:

                    statements.append(
                        Add(
                            parts[0][4:].strip(),
                            parts[1].strip()
                        )
                    )

                index += 1
                continue

            # -------------------------------------------------
            # SUBTRACT
            # -------------------------------------------------

            if lower.startswith("subtract "):

                parts = text.split(
                    " from ",
                    1
                )

                if len(parts) == 2:

                    statements.append(
                        Subtract(
                            parts[0][9:].strip(),
                            parts[1].strip()
                        )
                    )

                index += 1
                continue

            # -------------------------------------------------
            # IF
            #
            # Supported:
            #
            # If condition
            #     ...
            # Else
            #     ...
            # End
            #
            # Also accepts legacy:
            #
            # If condition:
            #     ...
            # Else:
            #     ...
            # -------------------------------------------------

            if lower.startswith("if "):

                condition = text[3:].strip()

                if condition.endswith(":"):
                    condition = condition[:-1].strip()

                body, next_index = self._parse_block(
                    lines,
                    index + 1,
                    stop_tokens={"else", "end"}
                )

                else_body = []

                index = next_index

                # ELSE
                if index < len(lines):

                    else_text = lines[index].strip().lower()

                    if else_text in (
                        "else",
                        "else:"
                    ):

                        else_body, index = (
                            self._parse_block(
                                lines,
                                index + 1,
                                stop_tokens={"end"}
                            )
                        )

                # Consume END
                if index < len(lines):
                    if lines[index].strip().lower() == "end":
                        index += 1

                statements.append(
                    If(
                        condition,
                        body,
                        else_body
                    )
                )

                continue

            # -------------------------------------------------
            # WHILE
            #
            # While condition
            #     ...
            # End
            # -------------------------------------------------

            if lower.startswith("while "):

                condition = text[6:].strip()

                if condition.endswith(":"):
                    condition = condition[:-1].strip()

                body, index = self._parse_block(
                    lines,
                    index + 1,
                    stop_tokens={"end"}
                )

                # Consume END
                if index < len(lines):
                    if lines[index].strip().lower() == "end":
                        index += 1

                statements.append(
                    While(
                        condition,
                        body
                    )
                )

                continue

            # -------------------------------------------------
            # REPEAT
            #
            # Repeat 3 times
            #     ...
            # End
            #
            # The existing AST may not have Repeat.
            # We dynamically import it if available.
            # -------------------------------------------------

            if lower.startswith("repeat ") and lower.endswith(" times"):

                try:

                    from .ast import Repeat

                    count_text = text[
                        len("Repeat "):-len(" times")
                    ].strip()

                    body, index = self._parse_block(
                        lines,
                        index + 1,
                        stop_tokens={"end"}
                    )

                    if index < len(lines):
                        if lines[index].strip().lower() == "end":
                            index += 1

                    statements.append(
                        Repeat(
                            count_text,
                            body
                        )
                    )

                    continue

                except ImportError:

                    # If Repeat does not exist in the current AST,
                    # do not silently consume the block as normal
                    # statements. Raise a useful error.
                    raise RuntimeError(
                        "Mink parser requires a Repeat AST node "
                        "for 'Repeat N times' syntax."
                    )

            # -------------------------------------------------
            # FUNCTION
            #
            # Function greet:
            #     ...
            # End
            #
            # Legacy indentation-based functions are also
            # tolerated.
            # -------------------------------------------------

            if (
                lower.startswith("function ")
            ):

                definition = text[
                    len("function "):
                ].strip()

                if definition.endswith(":"):
                    definition = definition[:-1].strip()

                parts = definition.split()

                if not parts:
                    index += 1
                    continue

                name = parts[0]

                parameters = parts[1:]

                body, index = self._parse_block(
                    lines,
                    index + 1,
                    stop_tokens={"end"}
                )

                if index < len(lines):
                    if lines[index].strip().lower() == "end":
                        index += 1

                statements.append(
                    Function(
                        name,
                        parameters,
                        body
                    )
                )

                continue

            # -------------------------------------------------
            # STANDALONE FUNCTION CALL
            # -------------------------------------------------

            if (
                "(" in text
                and text.endswith(")")
            ):

                statements.append(
                    self._parse_call(
                        text
                    )
                )

                index += 1
                continue

            # -------------------------------------------------
            # UNKNOWN STATEMENT
            #
            # Preserve old behavior by skipping unknown lines.
            # This is important for compatibility with the
            # existing parser.
            # -------------------------------------------------

            index += 1

        return statements, index
PYTHON

echo "ProgramParser rewritten."

echo
echo "[3/10] Checking AST support..."

python3 - <<'PY'
from pathlib import Path

p = Path("core/ast.py")
text = p.read_text()

if "class Repeat" not in text:
    print("Repeat AST node not found.")
    print("Attempting to add Repeat node...")

    text += r'''

class Repeat:
    def __init__(self, count, body):
        self.count = count
        self.body = body
'''

    p.write_text(text)

    print("Repeat AST node added.")
else:
    print("Repeat AST node already exists.")
PY

echo
echo "[4/10] Checking runtime support for Repeat..."

grep -R "Repeat" core/runtime.py core/executor.py core/control_flow.py core/*.py 2>/dev/null || true

echo
echo "[5/10] Running Python parser smoke tests..."

python3 - <<'PY'
from core.program_parser import ProgramParser

tests = {
    "IF": """
Set score to 15
If score is greater than 10
    Say "High score"
Else
    Say "Low score"
End
Say "Finished"
""",

    "WHILE": """
Set count to 0
While count is less than 3
    Add 1 to count
    Say count
End
Say "Finished"
""",

    "REPEAT": """
Repeat 3 times
    Say "Mink is alive"
End
Say "Finished"
""",

    "NESTED": """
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
"""
}

parser = ProgramParser()

for name, source in tests.items():

    print()
    print("TEST:", name)

    try:

        program = parser.parse(source)

        print(
            "Parsed statements:",
            len(program.statements)
        )

        for statement in program.statements:
            print(
                "  ",
                type(statement).__name__
            )

    except Exception as e:

        print(
            "ERROR:",
            repr(e)
        )
        raise

print()
print("Parser smoke tests complete.")
PY

echo
echo "[6/10] Rebuilding native Mink..."

if [ -x ./build-native.sh ]; then
    ./build-native.sh
else
    echo "WARNING: build-native.sh not found."
    echo "Skipping native rebuild."
fi

echo
echo "[7/10] Rewriting parity test runner..."

cat > parity_test.sh <<'PARITY'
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
PARITY

chmod +x parity_test.sh

echo "Parity runner rewritten."

echo
echo "[8/10] Running direct Python parity tests..."

for f in \
    examples/native_parity_simple.mink \
    examples/native_parity_if.mink \
    examples/native_parity_while.mink \
    examples/native_parity_repeat.mink \
    examples/native_parity_control.mink
do

    echo
    echo "========================================"
    echo "PYTHON DIRECT TEST: $f"
    echo "========================================"

    python3 mink.py "$f"

done

echo
echo "[9/10] Running full parity..."

./parity_test.sh

echo
echo "[10/10] Final status..."

echo "========================================"
echo " MINK PARITY REPAIR FINISHED"
echo "========================================"

echo
echo "Backup:"
echo "  $BACKUP"

echo
echo "Results:"
echo "  $RESULTS"

echo
echo "If parity passed 5/5, the Python and native"
echo "implementations now agree on the tested language surface."

