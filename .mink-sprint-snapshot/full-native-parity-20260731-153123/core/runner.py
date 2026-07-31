from .program_parser import ProgramParser
from .runtime import MinkRuntime


class MinkRunner:

    def __init__(self):

        self.parser = ProgramParser()
        self.runtime = MinkRuntime()

    def run_source(
        self,
        source
    ):

        program = self.parser.parse(
            source
        )

        self.runtime.execute_block(
            program.statements
        )

    def run_file(
        self,
        filename
    ):

        with open(
            filename,
            "r",
            encoding="utf-8"
        ) as file:

            source = file.read()

        self.run_source(
            source
        )
