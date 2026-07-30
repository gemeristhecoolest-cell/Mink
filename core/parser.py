"""
Mink Parser
Mink 1.0
"""

from .lexer import tokenize
from .ir import Instruction, Program


def convert_value(token):

    if token.kind == "STRING":
        return token.value

    if token.kind == "NUMBER":

        if "." in token.value:
            return float(token.value)

        return int(token.value)

    if token.kind == "WORD":

        if token.value.lower() == "true":
            return True

        if token.value.lower() == "false":
            return False

        return token.value

    return token.value


def parse_line(line):

    line = line.strip()

    if not line:
        return None

    if line.startswith("#"):
        return None

    tokens = tokenize(line)

    if not tokens:
        return None

    words = [
        token.value.lower()
        for token in tokens
    ]

    # =========================
    # SAY
    # =========================

    if words[0] in (
        "say",
        "print",
        "output"
    ):

        if len(tokens) < 2:
            return Instruction(
                "error",
                message="Say requires a value"
            )

        return Instruction(
            "say",
            value=convert_value(
                tokens[1]
            )
        )

    # =========================
    # SET
    # =========================

    if words[0] in (
        "set",
        "let"
    ):

        if len(tokens) < 4:
            return Instruction(
                "error",
                message="Set requires a name and value"
            )

        return Instruction(
            "set",
            name=tokens[1].value,
            value=convert_value(
                tokens[-1]
            )
        )

    # =========================
    # ADD
    # =========================

    if words[0] == "add":

        if len(tokens) < 4:
            return Instruction(
                "error",
                message="Add requires a value and target"
            )

        return Instruction(
            "add",
            value=convert_value(
                tokens[1]
            ),
            name=tokens[-1].value
        )

    # =========================
    # UNKNOWN
    # =========================

    return Instruction(
        "unknown",
        original=line
    )


def parse(text):

    program = Program()

    for line in text.splitlines():

        instruction = parse_line(
            line
        )

        if instruction:

            program.add(
                instruction
            )

    return program
