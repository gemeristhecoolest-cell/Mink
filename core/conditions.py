class ConditionError(Exception):
    pass


class ConditionEvaluator:

    def __init__(self, variables):
        self.variables = variables

    def resolve(self, value):

        value = value.strip()

        # Remove condition keywords
        lower = value.lower()

        if lower.startswith("if "):
            value = value[3:].strip()

        elif lower.startswith("while "):
            value = value[6:].strip()

        # Quoted string
        if (
            len(value) >= 2
            and value[0] == '"'
            and value[-1] == '"'
        ):
            return value[1:-1]

        # Variable lookup
        if value in self.variables:

            result = self.variables[value]

            # Convert old string-based numbers
            if isinstance(result, str):

                try:

                    if "." in result:
                        return float(result)

                    return int(result)

                except ValueError:
                    pass

            return result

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
        if lower == "true":
            return True

        if lower == "false":
            return False

        # Unknown value
        return value

    def evaluate(self, condition):

        condition = condition.strip()

        lower = condition.lower()

        # Remove leading control keywords
        if lower.startswith("if "):

            condition = condition[3:].strip()

        elif lower.startswith("while "):

            condition = condition[6:].strip()

        operators = [
            " is greater than or equal to ",
            " is less than or equal to ",
            " is greater than ",
            " is less than ",
            " is not equal to ",
            " is equal to ",
            " equals ",
            " is not "
        ]

        lower = condition.lower()

        for operator in operators:

            if operator not in lower:
                continue

            index = lower.find(
                operator
            )

            left = condition[
                :index
            ].strip()

            right = condition[
                index + len(operator):
            ].strip()

            a = self.resolve(
                left
            )

            b = self.resolve(
                right
            )

            op = operator.strip().lower()

            try:

                if op == "is greater than":
                    return a > b

                if op == "is less than":
                    return a < b

                if op == "is greater than or equal to":
                    return a >= b

                if op == "is less than or equal to":
                    return a <= b

                if op in (
                    "equals",
                    "is equal to"
                ):
                    return a == b

                if op in (
                    "is not equal to",
                    "is not"
                ):
                    return a != b

            except TypeError:

                raise ConditionError(
                    "Cannot compare "
                    + repr(a)
                    + " and "
                    + repr(b)
                )

        raise ConditionError(
            "Unsupported condition: "
            + condition
        )
