class Node:
    pass


class Program(Node):

    def __init__(self, statements=None):
        self.statements = statements or []


class Say(Node):

    def __init__(self, value):
        self.value = value


class SetVariable(Node):

    def __init__(self, name, value):
        self.name = name
        self.value = value


class Add(Node):

    def __init__(self, amount, name):
        self.amount = amount
        self.name = name


class Subtract(Node):

    def __init__(self, amount, name):
        self.amount = amount
        self.name = name


class If(Node):

    def __init__(
        self,
        condition,
        body,
        else_body=None
    ):

        self.condition = condition
        self.body = body
        self.else_body = else_body or []


class While(Node):

    def __init__(
        self,
        condition,
        body
    ):

        self.condition = condition
        self.body = body


class For(Node):

    def __init__(
        self,
        variable,
        iterable,
        body
    ):

        self.variable = variable
        self.iterable = iterable
        self.body = body


class Break(Node):
    pass


class Continue(Node):
    pass


class Function(Node):

    def __init__(
        self,
        name,
        parameters,
        body
    ):

        self.name = name
        self.parameters = parameters
        self.body = body


class Call(Node):

    def __init__(
        self,
        name,
        arguments
    ):

        self.name = name
        self.arguments = arguments


class Return(Node):

    def __init__(
        self,
        value=None
    ):

        self.value = value


class Repeat:
    def __init__(self, count, body):
        self.count = count
        self.body = body
