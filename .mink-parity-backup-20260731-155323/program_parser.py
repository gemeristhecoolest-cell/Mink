from .ast import (
    Program,
    Say,
    SetVariable,
    Add,
    Subtract,
    If,
    While,
    For,
    Break,
    Continue,
    Function,
    Call,
    Return
)


class ProgramParser:

    def parse(self, source):

        lines = source.splitlines()

        lines = [
            line
            for line in lines
            if line.strip()
            and not line.strip().startswith("#")
        ]

        statements, _ = self._parse_block(
            lines,
            0,
            0
        )

        return Program(statements)

    def _indent(self, line):

        return len(line) - len(
            line.lstrip()
        )

    def _parse_block(
        self,
        lines,
        index,
        indent
    ):

        statements = []

        while index < len(lines):

            line = lines[index]

            current_indent = self._indent(
                line
            )

            if current_indent < indent:
                break

            if current_indent > indent:
                index += 1
                continue

            text = line.strip()

            # SAY

            if text.lower().startswith("say "):

                statements.append(
                    Say(
                        text[4:].strip()
                    )
                )

                index += 1
                continue

            # SET

            if text.lower().startswith("set "):

                parts = text.split(
                    " to ",
                    1
                )

                if len(parts) == 2:

                    value = parts[1].strip()

                    # Detect function call

                    if "(" in value and value.endswith(")"):

                        name = value.split(
                            "(",
                            1
                        )[0].strip()

                        args = value[
                            len(name) + 1:-1
                        ].strip()

                        arguments = []

                        if args:

                            arguments = [
                                x.strip()
                                for x in args.split(",")
                            ]

                        statements.append(
                            SetVariable(
                                parts[0][4:].strip(),
                                Call(
                                    name,
                                    arguments
                                )
                            )
                        )

                    else:

                        statements.append(
                            SetVariable(
                                parts[0][4:].strip(),
                                value
                            )
                        )

                index += 1
                continue

            # ADD

            if text.lower().startswith("add "):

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

            # SUBTRACT

            if text.lower().startswith("subtract "):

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

            # FUNCTION

            if (
                text.lower().startswith("function ")
                and text.endswith(":")
            ):

                definition = text[
                    9:-1
                ].strip()

                parts = definition.split()

                name = parts[0]

                parameters = parts[1:]

                body, index = self._parse_block(
                    lines,
                    index + 1,
                    indent + 4
                )

                statements.append(
                    Function(
                        name,
                        parameters,
                        body
                    )
                )

                continue

            # Standalone function call

            if (
                "(" in text
                and text.endswith(")")
            ):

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

                statements.append(
                    Call(
                        name,
                        arguments
                    )
                )

                index += 1
                continue

            # IF

            if (
                text.lower().startswith("if ")
                and text.endswith(":")
            ):

                condition = text[
                    3:-1
                ].strip()

                body, next_index = self._parse_block(
                    lines,
                    index + 1,
                    indent + 4
                )

                else_body = []

                index = next_index

                if index < len(lines):

                    next_line = lines[index]

                    if (
                        self._indent(next_line)
                        == indent
                        and next_line.strip().lower()
                        == "else:"
                    ):

                        else_body, index = (
                            self._parse_block(
                                lines,
                                index + 1,
                                indent + 4
                            )
                        )

                statements.append(
                    If(
                        condition,
                        body,
                        else_body
                    )
                )

                continue

            # WHILE

            if (
                text.lower().startswith("while ")
                and text.endswith(":")
            ):

                condition = text[
                    6:-1
                ].strip()

                body, index = self._parse_block(
                    lines,
                    index + 1,
                    indent + 4
                )

                statements.append(
                    While(
                        condition,
                        body
                    )
                )

                continue

            # FOR

            if (
                text.lower().startswith("for ")
                and " in " in text
                and text.endswith(":")
            ):

                content = text[
                    4:-1
                ].strip()

                variable, iterable = content.split(
                    " in ",
                    1
                )

                body, index = self._parse_block(
                    lines,
                    index + 1,
                    indent + 4
                )

                statements.append(
                    For(
                        variable.strip(),
                        iterable.strip(),
                        body
                    )
                )

                continue

            # BREAK

            if text.lower() == "break":

                statements.append(
                    Break()
                )

                index += 1
                continue

            # CONTINUE

            if text.lower() == "continue":

                statements.append(
                    Continue()
                )

                index += 1
                continue

            # RETURN

            if text.lower().startswith("return"):

                value = text[
                    6:
                ].strip()

                statements.append(
                    Return(
                        value or None
                    )
                )

                index += 1
                continue

            index += 1

        return statements, index
