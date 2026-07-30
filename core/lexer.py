"""
Mink Lexer
Mink 1.0
"""

import re


TOKEN_REGEX = re.compile(
    r'''
    (?P<STRING>"(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*')
    |(?P<NUMBER>\d+(?:\.\d+)?)
    |(?P<WORD>[A-Za-z_][A-Za-z0-9_]*)
    |(?P<OP>==|!=|>=|<=|=|\+|-|\*|/|%|>|<)
    |(?P<COMMA>,)
    |(?P<LPAREN>\()
    |(?P<RPAREN>\))
    |(?P<LBRACKET>\[)
    |(?P<RBRACKET>\])
    |(?P<NEWLINE>\n)
    |(?P<SPACE>[ \t]+)
    ''',
    re.VERBOSE
)


class Token:

    def __init__(
        self,
        kind,
        value,
        position=0
    ):

        self.kind = kind
        self.value = value
        self.position = position

    def __repr__(self):

        return (
            f"Token("
            f"kind={self.kind!r}, "
            f"value={self.value!r}, "
            f"position={self.position})"
        )


def tokenize(text):

    tokens = []

    position = 0

    while position < len(text):

        match = TOKEN_REGEX.match(
            text,
            position
        )

        if not match:

            raise SyntaxError(
                "Unknown character at position "
                + str(position)
                + ": "
                + repr(text[position])
            )

        kind = match.lastgroup
        value = match.group()

        if kind != "SPACE":

            if kind == "STRING":

                if (
                    value.startswith('"')
                    or value.startswith("'")
                ):

                    value = value[1:-1]

            tokens.append(
                Token(
                    kind,
                    value,
                    position
                )
            )

        position = match.end()

    return tokens
