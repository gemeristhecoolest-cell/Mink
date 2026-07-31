from .ast import (
    Say,
    SetVariable,
    Call
)


class ParserError(Exception):
    pass


class ExpressionParser:

    def __init__(
        self,
        tokens
    ):

        self.tokens = tokens
        self.position = 0

    def current(self):

        return self.tokens[
            self.position
        ]

    def advance(self):

        token = self.current()

        self.position += 1

        return token

    def expect(
        self,
        token_type
    ):

        token = self.current()

        if token.type != token_type:

            raise ParserError(
                f"Expected {token_type}, "
                f"got {token.type}"
            )

        return self.advance()

    def parse(self):

        return self.expression()

    def expression(self):

        return self.equality()

    def equality(self):

        left = self.comparison()

        while self.current().type in (
            "EQ",
            "NE"
        ):

            operator = self.advance()

            right = self.comparison()

            left = (
                "binary",
                operator.value,
                left,
                right
            )

        return left

    def comparison(self):

        left = self.term()

        while self.current().type in (
            "GT",
            "GTE",
            "LT",
            "LTE"
        ):

            operator = self.advance()

            right = self.term()

            left = (
                "binary",
                operator.value,
                left,
                right
            )

        return left

    def term(self):

        left = self.factor()

        while self.current().type in (
            "PLUS",
            "MINUS"
        ):

            operator = self.advance()

            right = self.factor()

            left = (
                "binary",
                operator.value,
                left,
                right
            )

        return left

    def factor(self):

        left = self.unary()

        while self.current().type in (
            "STAR",
            "SLASH",
            "PERCENT"
        ):

            operator = self.advance()

            right = self.unary()

            left = (
                "binary",
                operator.value,
                left,
                right
            )

        return left

    def unary(self):

        if self.current().type == "MINUS":

            self.advance()

            return (
                "unary",
                "-",
                self.unary()
            )

        return self.primary()

    def primary(self):

        token = self.current()

        if token.type == "NUMBER":

            self.advance()

            return (
                "literal",
                token.value
            )

        if token.type == "STRING":

            self.advance()

            return (
                "literal",
                token.value
            )

        if token.type == "TRUE":

            self.advance()

            return (
                "literal",
                True
            )

        if token.type == "FALSE":

            self.advance()

            return (
                "literal",
                False
            )

        if token.type == "NONE":

            self.advance()

            return (
                "literal",
                None
            )

        if token.type == "IDENTIFIER":

            self.advance()

            return (
                "variable",
                token.value
            )

        if token.type == "LPAREN":

            self.advance()

            value = self.expression()

            self.expect(
                "RPAREN"
            )

            return value

        raise ParserError(
            f"Unexpected expression token: "
            f"{token.type}"
        )
