from .parser import Parser
from .context import Context


class Executor:

    def __init__(self):

        self.parser = Parser()

        self.context = Context()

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
