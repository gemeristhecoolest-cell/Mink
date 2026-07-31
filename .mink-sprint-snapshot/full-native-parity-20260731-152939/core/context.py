class Context:
    def __init__(self):
        self.variables = {}
        self.objects = {}
        self.history = []

    def set(self, name, value):
        self.variables[name] = value

    def get(self, name):
        return self.variables.get(name)

    def has(self, name):
        return name in self.variables

    def add_history(self, command):
        self.history.append(command)

    def describe(self):
        return {
            "variables": self.variables,
            "objects": self.objects,
            "history": self.history,
        }
