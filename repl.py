#!/usr/bin/env python3
import sys
import os

from ai.local import LocalAIProvider
from compiler.ai_compiler import AICompiler
from compiler.ai_runner import AIRunner


class MinkREPL:

    def __init__(self):

        self.provider = LocalAIProvider(
            url="http://127.0.0.1:8080/v1/chat/completions",
            model="local-model"
        )

        self.compiler = AICompiler(
            self.provider
        )

        self.runner = AIRunner(
            self.compiler
        )

        self.history = []

    def execute(self, code):

        self.history.append(code)

        self.runner.run(
            code
        )

    def start(self):

        print()
        print("Mink 0.1")
        print("Interactive Console")
        print("Type 'exit' or 'quit' to leave.")
        print()

        while True:

            try:

                line = input("> ")

            except (
                KeyboardInterrupt,
                EOFError
            ):

                print()
                break

            line = line.strip()

            if not line:

                continue

            if line.lower() in (
                "exit",
                "quit"
            ):

                break

            if line.lower() == "clear":

                os.system("clear")

                continue

            try:

                self.execute(
                    line
                )

            except Exception as error:

                print(
                    "Mink Error:",
                    error
                )

        print(
            "Goodbye."
        )


if __name__ == "__main__":

    MinkREPL().start()
