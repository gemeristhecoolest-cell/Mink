#!/usr/bin/env python3

"""
Mink Programming Language
Mink 1.0
"""

import sys
import os

from ai.local import LocalAIProvider
from compiler.ai_compiler import AICompiler
from compiler.ai_runner import AIRunner


def show_help():

    print("""
Mink Programming Language

Usage:

    mink <file.mink>
    mink run <file.mink>
    mink build <file.mink>
    mink ai <file.mink>

Commands:

    run     Translate and execute Mink
    build   Translate Mink into Python
    ai      Use AI translation
    help    Show this help
""")


def read_mink_file(
    filename
):

    try:

        with open(
            filename,
            "r"
        ) as file:

            return file.read()

    except FileNotFoundError:

        print(
            "Mink error: file not found:"
        )

        print(
            filename
        )

        sys.exit(
            1
        )


def create_compiler():

    provider = LocalAIProvider(

        url=(
            "http://127.0.0.1:8080/"
            "v1/chat/completions"
        ),

        model="local-model"
    )

    return AICompiler(
        provider
    )


def run_mink(
    filename
):

    code = read_mink_file(
        filename
    )

    compiler = create_compiler()

    runner = AIRunner(
        compiler
    )

    runner.run(
        code
    )


def build_mink(
    filename
):

    code = read_mink_file(
        filename
    )

    compiler = create_compiler()

    python_code = compiler.compile(
        code
    )

    output = (
        os.path.splitext(
            filename
        )[0]
        + ".py"
    )

    with open(
        output,
        "w"
    ) as file:

        file.write(
            python_code
        )

    print(
        "Mink compiled successfully."
    )

    print(
        "Output:"
    )

    print(
        output
    )


def main():

    args = sys.argv[1:]

    if not args:

        show_help()

        return

    if args[0] in (
        "help",
        "--help",
        "-h"
    ):

        show_help()

        return

    if args[0] in ("repl", "console"):

        from repl import MinkREPL

        MinkREPL().start()

        return

    if args[0] == "run":

        if len(args) < 2:

            print(
                "Usage: mink run <file.mink>"
            )

            return

        run_mink(
            args[1]
        )

        return

    if args[0] == "build":

        if len(args) < 2:

            print(
                "Usage: mink build <file.mink>"
            )

            return

        build_mink(
            args[1]
        )

        return

    if args[0] == "ai":

        if len(args) < 2:

            print(
                "Usage: mink ai <file.mink>"
            )

            return

        run_mink(
            args[1]
        )

        return

    # Default:
    # mink file.mink

    run_mink(
        args[0]
    )


if __name__ == "__main__":

    main()
