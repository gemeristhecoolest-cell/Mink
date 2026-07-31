from .expressions import ExpressionEvaluator

from .ast import (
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
    Return,
    Repeat)


from .conditions import ConditionEvaluator
class ReturnSignal(Exception):

    def __init__(self, value=None):

        super().__init__()

        self.value = value


class BreakSignal(Exception):
    pass


class ContinueSignal(Exception):
    pass


class MinkRuntime:

    def __init__(self):

        self.variables = {}

        self.functions = {}

    def value(self, expression):
        """
        Evaluate a Mink expression.

        Natural-language conditions are evaluated by
        ConditionEvaluator. Normal expressions continue
        through ExpressionEvaluator.
        """

        if not isinstance(expression, str):
            return expression

        expression = expression.strip()

        if not expression:
            return None

        lower = expression.lower()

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
        )

        if any(marker in lower for marker in condition_markers):
            evaluator = ConditionEvaluator(self.variables)
            return evaluator.evaluate(expression)

        from .expressions import ExpressionEvaluator

        evaluator = ExpressionEvaluator(self.variables)
        return evaluator.evaluate(expression)

    def call_function(
        self,
        call
    ):

        if call.name not in self.functions:

            raise RuntimeError(
                f"Function not found: "
                f"{call.name}"
            )

        function = self.functions[
            call.name
        ]

        if len(call.arguments) != len(
            function.parameters
        ):

            raise RuntimeError(
                f"Function {call.name} "
                f"expects "
                f"{len(function.parameters)} "
                f"arguments"
            )

        old_variables = self.variables

        local_variables = {}

        for name, argument in zip(
            function.parameters,
            call.arguments
        ):

            local_variables[
                name
            ] = self.value(
                argument
            )

        self.variables = {
            **old_variables,
            **local_variables
        }

        try:

            self.execute_block(
                function.body
            )

        except ReturnSignal as signal:

            self.variables = old_variables

            return signal.value

        self.variables = old_variables

        return None

    def execute(
        self,
        node
    ):

        # FUNCTION

        if isinstance(
            node,
            Function
        ):

            self.functions[
                node.name
            ] = node

            return

        # SAY

        if isinstance(
            node,
            Say
        ):

            print(
                self.value(
                    node.value
                )
            )

            return

        # SET

        if isinstance(
            node,
            SetVariable
        ):

            self.variables[
                node.name
            ] = self.value(
                node.value
            )

            return

        # ADD

        if isinstance(
            node,
            Add
        ):

            amount = self.value(
                node.amount
            )

            current = self.variables.get(
                node.name,
                0
            )

            self.variables[
                node.name
            ] = current + amount

            return

        # SUBTRACT

        if isinstance(
            node,
            Subtract
        ):

            amount = self.value(
                node.amount
            )

            current = self.variables.get(
                node.name,
                0
            )

            self.variables[
                node.name
            ] = current - amount

            return

        # CALL

        if isinstance(
            node,
            Call
        ):

            self.call_function(
                node
            )

            return

        # IF

        if isinstance(
            node,
            If
        ):

            if self.value(
                node.condition
            ):

                self.execute_block(
                    node.body
                )

            else:

                self.execute_block(
                    node.else_body
                )

            return

        # WHILE

        if isinstance(
            node,
            While
        ):

            safety = 0

            while self.value(
                node.condition
            ):

                try:

                    self.execute_block(
                        node.body
                    )

                except BreakSignal:

                    break

                except ContinueSignal:

                    pass

                safety += 1

                if safety > 100000:

                    raise RuntimeError(
                        "Possible infinite loop"
                    )

            return

        # FOR

        if isinstance(
            node,
            For
        ):

            iterable = self.value(
                node.iterable
            )

            for item in iterable:

                self.variables[
                    node.variable
                ] = item

                try:

                    self.execute_block(
                        node.body
                    )

                except BreakSignal:

                    break

                except ContinueSignal:

                    continue

            return

        # BREAK

        if isinstance(
            node,
            Break
        ):

            raise BreakSignal()

        # CONTINUE

        if isinstance(
            node,
            Continue
        ):

            raise ContinueSignal()

        # RETURN

        if isinstance(
            node,
            Return
        ):

            value = None

            if node.value:

                value = self.value(
                    node.value
                )

            raise ReturnSignal(
                value
            )

        # REPEAT
        #
        # Repeat N times
        #     ...
        # End

        if isinstance(node, Repeat):

            count = self.value(
                node.count
            )

            try:
                count = int(count)

            except (
                TypeError,
                ValueError
            ) as error:

                raise RuntimeError(
                    f"Invalid Repeat count: {node.count}"
                ) from error

            if count < 0:

                raise RuntimeError(
                    "Repeat count cannot be negative"
                )

            for _ in range(count):

                self.execute_block(
                    node.body
                )

            return

        raise RuntimeError(
            "Unknown Mink AST node: "
            + type(node).__name__
        )

    def execute_block(
        self,
        statements
    ):

        for statement in statements:

            self.execute(
                statement
            )
