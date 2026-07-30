"""
Mink Runtime
Mink 1.0
"""

from .context import Context


class Runtime:

    def __init__(self):

        self.context = Context()

    def execute(
        self,
        instruction
    ):

        action = instruction.action
        args = instruction.arguments

        # =========================
        # SAY
        # =========================

        if action == "say":

            value = args["value"]

            # Variable lookup
            if (
                isinstance(value, str)
                and self.context.has_variable(
                    value
                )
            ):

                value = (
                    self.context.get_variable(
                        value
                    )
                )

            print(value)

            return

        # =========================
        # SET
        # =========================

        if action == "set":

            self.context.set_variable(
                args["name"],
                args["value"]
            )

            return

        # =========================
        # ADD
        # =========================

        if action == "add":

            name = args["name"]

            if not self.context.has_variable(
                name
            ):

                print(
                    "Mink Error: Unknown variable:",
                    name
                )

                return

            current = (
                self.context.get_variable(
                    name
                )
            )

            value = args["value"]

            self.context.set_variable(
                name,
                current + value
            )

            return

        # =========================
        # ERROR
        # =========================

        if action == "error":

            print(
                "Mink Error:",
                args["message"]
            )

            return

        # =========================
        # UNKNOWN
        # =========================

        if action == "unknown":

            print(
                "Mink Error: I don't understand:",
                args["original"]
            )

            return

    def run(
        self,
        program
    ):

        for instruction in program:

            self.execute(
                instruction
            )
