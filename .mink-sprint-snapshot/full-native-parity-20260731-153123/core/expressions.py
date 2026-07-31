import ast


class ExpressionError(Exception):
    pass


class ExpressionEvaluator:

    def __init__(self, variables):

        self.variables = variables

    def evaluate(self, expression):

        expression = expression.strip()

        if not expression:

            return None

        try:

            tree = ast.parse(
                expression,
                mode="eval"
            )

        except SyntaxError as error:

            raise ExpressionError(
                f"Invalid expression: {expression}"
            ) from error

        try:

            return self._evaluate(
                tree.body
            )

        except ExpressionError:

            raise

        except Exception as error:

            raise ExpressionError(
                f"Could not evaluate: {expression}"
            ) from error

    def _evaluate(self, node):

        # Constants
        # Strings, integers, floats, booleans, None

        if isinstance(
            node,
            ast.Constant
        ):

            return node.value

        # Lists

        if isinstance(
            node,
            ast.List
        ):

            return [
                self._evaluate(
                    item
                )
                for item in node.elts
            ]

        # Tuples

        if isinstance(
            node,
            ast.Tuple
        ):

            return tuple(
                self._evaluate(
                    item
                )
                for item in node.elts
            )

        # Dictionaries

        if isinstance(
            node,
            ast.Dict
        ):

            return {
                self._evaluate(key):
                self._evaluate(value)

                for key, value
                in zip(
                    node.keys,
                    node.values
                )
            }

        # Variables

        if isinstance(
            node,
            ast.Name
        ):

            if node.id in self.variables:

                return self.variables[
                    node.id
                ]

            if node.id == "True":

                return True

            if node.id == "False":

                return False

            if node.id == "None":

                return None

            raise ExpressionError(
                f"Unknown variable: {node.id}"
            )

        # Indexing
        # Example:
        # numbers[0]

        if isinstance(
            node,
            ast.Subscript
        ):

            value = self._evaluate(
                node.value
            )

            index = self._evaluate(
                node.slice
            )

            try:

                return value[index]

            except (
                IndexError,
                KeyError,
                TypeError
            ):

                raise ExpressionError(
                    "Invalid index"
                )

        # Binary operations

        if isinstance(
            node,
            ast.BinOp
        ):

            left = self._evaluate(
                node.left
            )

            right = self._evaluate(
                node.right
            )

            if isinstance(
                node.op,
                ast.Add
            ):

                return left + right

            if isinstance(
                node.op,
                ast.Sub
            ):

                return left - right

            if isinstance(
                node.op,
                ast.Mult
            ):

                return left * right

            if isinstance(
                node.op,
                ast.Div
            ):

                return left / right

            if isinstance(
                node.op,
                ast.FloorDiv
            ):

                return left // right

            if isinstance(
                node.op,
                ast.Mod
            ):

                return left % right

            if isinstance(
                node.op,
                ast.Pow
            ):

                return left ** right

            raise ExpressionError(
                "Unsupported operator"
            )

        # Unary operations

        if isinstance(
            node,
            ast.UnaryOp
        ):

            value = self._evaluate(
                node.operand
            )

            if isinstance(
                node.op,
                ast.USub
            ):

                return -value

            if isinstance(
                node.op,
                ast.UAdd
            ):

                return +value

            if isinstance(
                node.op,
                ast.Not
            ):

                return not value

            raise ExpressionError(
                "Unsupported unary operator"
            )

        # Comparisons

        if isinstance(
            node,
            ast.Compare
        ):

            left = self._evaluate(
                node.left
            )

            for operator, comparator in zip(
                node.ops,
                node.comparators
            ):

                right = self._evaluate(
                    comparator
                )

                if isinstance(
                    operator,
                    ast.Eq
                ):

                    result = (
                        left == right
                    )

                elif isinstance(
                    operator,
                    ast.NotEq
                ):

                    result = (
                        left != right
                    )

                elif isinstance(
                    operator,
                    ast.Lt
                ):

                    result = (
                        left < right
                    )

                elif isinstance(
                    operator,
                    ast.LtE
                ):

                    result = (
                        left <= right
                    )

                elif isinstance(
                    operator,
                    ast.Gt
                ):

                    result = (
                        left > right
                    )

                elif isinstance(
                    operator,
                    ast.GtE
                ):

                    result = (
                        left >= right
                    )

                else:

                    raise ExpressionError(
                        "Unsupported comparison"
                    )

                if not result:

                    return False

                left = right

            return True

        # AND / OR

        if isinstance(
            node,
            ast.BoolOp
        ):

            if isinstance(
                node.op,
                ast.And
            ):

                for value in node.values:

                    if not self._evaluate(
                        value
                    ):

                        return False

                return True

            if isinstance(
                node.op,
                ast.Or
            ):

                for value in node.values:

                    if self._evaluate(
                        value
                    ):

                        return True

                return False

        raise ExpressionError(
            "Unsupported expression: "
            + ast.dump(node)
        )
