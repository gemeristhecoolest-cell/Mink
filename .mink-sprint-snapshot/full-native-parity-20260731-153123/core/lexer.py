from dataclasses import dataclass


@dataclass
class Token:
    type: str
    value: object
    line: int
    column: int


class LexerError(Exception):
    pass


class Lexer:

    KEYWORDS = {
        "say": "SAY",
        "set": "SET",
        "to": "TO",
        "add": "ADD",
        "subtract": "SUBTRACT",
        "from": "FROM",
        "if": "IF",
        "else": "ELSE",
        "while": "WHILE",
        "for": "FOR",
        "in": "IN",
        "function": "FUNCTION",
        "return": "RETURN",
        "break": "BREAK",
        "continue": "CONTINUE",
        "true": "TRUE",
        "false": "FALSE",
        "none": "NONE",
    }

    TWO_CHAR = {
        "==": "EQ",
        "!=": "NE",
        ">=": "GTE",
        "<=": "LTE",
        "&&": "AND",
        "||": "OR",
    }

    ONE_CHAR = {
        "+": "PLUS",
        "-": "MINUS",
        "*": "STAR",
        "/": "SLASH",
        "%": "PERCENT",
        ">": "GT",
        "<": "LT",
        "=": "ASSIGN",
        "(": "LPAREN",
        ")": "RPAREN",
        "[": "LBRACKET",
        "]": "RBRACKET",
        "{": "LBRACE",
        "}": "RBRACE",
        ",": "COMMA",
        ":": "COLON",
        ".": "DOT",
    }

    def tokenize(self, source):

        tokens = []

        i = 0
        line = 1
        column = 1

        while i < len(source):

            char = source[i]

            # Spaces

            if char in " \t\r":

                i += 1
                column += 1

                continue

            # New line

            if char == "\n":

                tokens.append(
                    Token(
                        "NEWLINE",
                        "\n",
                        line,
                        column
                    )
                )

                i += 1
                line += 1
                column = 1

                continue

            # Comments

            if char == "#":

                while (
                    i < len(source)
                    and source[i] != "\n"
                ):

                    i += 1
                    column += 1

                continue

            # Strings

            if char in "\"'":

                quote = char

                start_line = line
                start_column = column

                i += 1
                column += 1

                value = ""

                while i < len(source):

                    char = source[i]

                    if char == quote:

                        i += 1
                        column += 1

                        break

                    if char == "\\":

                        i += 1

                        if i >= len(source):

                            raise LexerError(
                                "Unterminated string"
                            )

                        escaped = source[i]

                        escapes = {
                            "n": "\n",
                            "t": "\t",
                            "r": "\r",
                            "\\": "\\",
                            "\"": "\"",
                            "'": "'",
                        }

                        value += escapes.get(
                            escaped,
                            escaped
                        )

                        i += 1
                        column += 2

                        continue

                    value += char

                    i += 1
                    column += 1

                else:

                    raise LexerError(
                        f"Unterminated string at "
                        f"{start_line}:{start_column}"
                    )

                tokens.append(
                    Token(
                        "STRING",
                        value,
                        start_line,
                        start_column
                    )
                )

                continue

            # Numbers

            if char.isdigit():

                start_column = column

                number = ""

                while (
                    i < len(source)
                    and source[i].isdigit()
                ):

                    number += source[i]

                    i += 1
                    column += 1

                if (
                    i < len(source)
                    and source[i] == "."
                    and i + 1 < len(source)
                    and source[i + 1].isdigit()
                ):

                    number += "."

                    i += 1
                    column += 1

                    while (
                        i < len(source)
                        and source[i].isdigit()
                    ):

                        number += source[i]

                        i += 1
                        column += 1

                    value = float(number)

                else:

                    value = int(number)

                tokens.append(
                    Token(
                        "NUMBER",
                        value,
                        line,
                        start_column
                    )
                )

                continue

            # Identifiers / keywords

            if (
                char.isalpha()
                or char == "_"
            ):

                start_column = column

                word = ""

                while (
                    i < len(source)
                    and (
                        source[i].isalnum()
                        or source[i] == "_"
                    )
                ):

                    word += source[i]

                    i += 1
                    column += 1

                token_type = self.KEYWORDS.get(
                    word.lower(),
                    "IDENTIFIER"
                )

                tokens.append(
                    Token(
                        token_type,
                        word,
                        line,
                        start_column
                    )
                )

                continue

            # Two-character operators

            pair = source[i:i + 2]

            if pair in self.TWO_CHAR:

                tokens.append(
                    Token(
                        self.TWO_CHAR[pair],
                        pair,
                        line,
                        column
                    )
                )

                i += 2
                column += 2

                continue

            # One-character operators

            if char in self.ONE_CHAR:

                tokens.append(
                    Token(
                        self.ONE_CHAR[char],
                        char,
                        line,
                        column
                    )
                )

                i += 1
                column += 1

                continue

            raise LexerError(
                f"Unexpected character "
                f"'{char}' at "
                f"{line}:{column}"
            )

        tokens.append(
            Token(
                "EOF",
                None,
                line,
                column
            )
        )

        return tokens
