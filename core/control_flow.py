class ControlFlowError(Exception):
    pass


class ControlFlow:

    def __init__(self, executor):
        self.executor = executor

    def execute_block(
        self,
        lines,
        start=0,
        end=None
    ):

        if end is None:
            end = len(lines)

        i = start

        while i < end:

            line = lines[i].strip()

            if not line:
                i += 1
                continue

            lower = line.lower()

            if lower in (
                "end",
                "else"
            ):
                return i

            if lower.startswith("if "):

                i = self.execute_if(
                    lines,
                    i,
                    end
                )

                i += 1
                continue

            if lower.startswith("repeat "):

                i = self.execute_repeat(
                    lines,
                    i,
                    end
                )

                i += 1
                continue

            if lower.startswith("while "):

                i = self.execute_while(
                    lines,
                    i,
                    end
                )

                i += 1
                continue

            self.executor.execute(
                line
            )

            i += 1

        return i

    def find_block_end(
        self,
        lines,
        start,
        limit=None
    ):

        if limit is None:
            limit = len(lines)

        depth = 0

        for i in range(
            start,
            limit
        ):

            text = lines[i].strip().lower()

            if (
                text.startswith("if ")
                or text.startswith("repeat ")
                or text.startswith("while ")
            ):

                depth += 1

            elif text == "end":

                depth -= 1

                if depth == 0:
                    return i

        raise ControlFlowError(
            "Missing End statement"
        )

    def find_else(
        self,
        lines,
        start,
        block_end
    ):

        depth = 0

        for i in range(
            start + 1,
            block_end
        ):

            text = lines[i].strip().lower()

            if (
                text.startswith("if ")
                or text.startswith("repeat ")
                or text.startswith("while ")
            ):

                depth += 1

            elif text == "end":

                depth -= 1

            elif (
                text == "else"
                and depth == 0
            ):

                return i

        return None

    def execute_if(
        self,
        lines,
        start,
        limit=None
    ):

        block_end = self.find_block_end(
            lines,
            start,
            limit
        )

        else_pos = self.find_else(
            lines,
            start,
            block_end
        )

        condition = lines[start]

        result = self.executor.evaluate_condition(
            condition
        )

        if result:

            body_end = (
                else_pos
                if else_pos is not None
                else block_end
            )

            self.execute_block(
                lines,
                start + 1,
                body_end
            )

        elif else_pos is not None:

            self.execute_block(
                lines,
                else_pos + 1,
                block_end
            )

        return block_end

    def execute_repeat(
        self,
        lines,
        start,
        limit=None
    ):

        block_end = self.find_block_end(
            lines,
            start,
            limit
        )

        header = lines[start].strip()

        parts = header.split()

        if len(parts) < 3:

            raise ControlFlowError(
                "Invalid Repeat syntax"
            )

        count_value = parts[1]

        try:

            count = int(
                count_value
            )

        except ValueError:

            if count_value in self.executor.variables:

                count = int(
                    self.executor.variables[
                        count_value
                    ]
                )

            else:

                raise ControlFlowError(
                    "Invalid Repeat count"
                )

        body = lines[
            start + 1:block_end
        ]

        for _ in range(
            count
        ):

            self.execute_block(
                body
            )

        return block_end

    def execute_while(
        self,
        lines,
        start,
        limit=None
    ):

        block_end = self.find_block_end(
            lines,
            start,
            limit
        )

        condition = lines[start]

        body = lines[
            start + 1:block_end
        ]

        safety = 0

        while self.executor.evaluate_condition(
            condition
        ):

            self.execute_block(
                body
            )

            safety += 1

            if safety >= 100000:

                raise ControlFlowError(
                    "While loop exceeded "
                    "100000 iterations"
                )

        return block_end
