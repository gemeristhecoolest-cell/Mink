from core.conditions import ConditionEvaluator
from core.control_flow import ControlFlow
from .parser import Parser
from .context import Context


class Executor:


    def resolve_value(self, value):

        if not isinstance(value, str):
            return value

        value = value.strip()

        # Quoted string
        if (
            len(value) >= 2
            and value[0] == '"'
            and value[-1] == '"'
        ):
            return value[1:-1]

        # Integer
        try:
            return int(value)
        except ValueError:
            pass

        # Float
        try:
            return float(value)
        except ValueError:
            pass

        # Boolean
        if value.lower() == "true":
            return True

        if value.lower() == "false":
            return False

        # Existing variable
        if hasattr(self, "variables"):
            if value in self.variables:
                return self.variables[value]

        return value


    def evaluate_condition(self, condition):
        return self.conditions.evaluate(condition)


    def __init__(self):

        self.parser = Parser()

        self.context = Context()

        self.variables = {}

        self.conditions = ConditionEvaluator(self.variables)

        self.control = ControlFlow(self)

    def convert_value(
        self,
        value
    ):

        value = value.strip()

        if (
            value.startswith('"')
            and value.endswith('"')
        ):

            return value[1:-1]

        if (
            value.startswith("'")
            and value.endswith("'")
        ):

            return value[1:-1]

        try:

            return int(value)

        except ValueError:

            pass

        try:

            return float(value)

        except ValueError:

            pass

        if value.lower() == "true":

            return True

        if value.lower() == "false":

            return False

        if self.context.has(
            value
        ):

            return self.context.get(
                value
            )

        return value

    def execute(
        self,
        code
    ):

        ir = self.parser.parse(
            code
        )

        if ir is None:

            return False

        self.context.add_history(
            code
        )

        action = ir.action

        args = ir.args

        # SAY

        if action == "say":

            value = self.convert_value(
                args[0]
            )

            print(value)

            return True

        # SET

        if action == "set":

            name = args[0]

            value = self.convert_value(
                args[1]
            )

            self.context.set(
                name,
                value
            )

            return True

        # ADD

        if action == "add":

            amount = self.convert_value(
                args[0]
            )

            name = args[1]

            current = self.context.get(
                name
            )

            self.context.set(
                name,
                current + amount
            )

            return True

        # SUBTRACT

        if action == "subtract":

            amount = self.convert_value(
                args[0]
            )

            name = args[1]

            current = self.context.get(
                name
            )

            self.context.set(
                name,
                current - amount
            )

            return True

        return False
