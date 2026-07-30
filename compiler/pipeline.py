"""
Mink Compiler Pipeline
Mink 1.0
"""

from core.parser import parse
from core.runtime import Runtime


class MinkCompiler:

    def __init__(self):

        self.runtime = Runtime()

    def compile(
        self,
        source
    ):

        # Source
        #   ↓
        # Parser
        #   ↓
        # Mink IR

        program = parse(
            source
        )

        return program

    def run(
        self,
        source
    ):

        program = self.compile(
            source
        )

        self.runtime.run(
            program
        )
