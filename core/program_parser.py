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
