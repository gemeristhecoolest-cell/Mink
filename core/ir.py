"""
Mink Intermediate Representation
Mink 1.0
"""

class Instruction:

    def __init__(self, action, **arguments):
        self.action = action
        self.arguments = arguments

    def __repr__(self):
        return (
            f"Instruction("
            f"action={self.action!r}, "
            f"arguments={self.arguments!r}"
            f")"
        )


class Program:

    def __init__(self):
        self.instructions = []

    def add(self, instruction):
        self.instructions.append(instruction)

    def __iter__(self):
        return iter(self.instructions)

    def __len__(self):
        return len(self.instructions)

    def __repr__(self):
        return repr(self.instructions)
