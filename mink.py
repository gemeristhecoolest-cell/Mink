#!/usr/bin/env python3

import sys
import os

from core.runner import MinkRunner


VERSION = "0.5.0"


def run_file(filename):

    if not os.path.isfile(filename):

        print(
            f"Mink error: "
            f"file not found: {filename}"
        )

        return 1

    try:

        runner = MinkRunner()

        runner.run_file(
            filename
        )

        return 0

    except Exception as error:

        print(
            f"Mink error: {error}"
        )

        return 1


def run_code(code):

    try:

        runner = MinkRunner()

        runner.run_source(
            code
        )

        return 0

    except Exception as error:

        print(
            f"Mink error: {error}"
        )

        return 1


def repl():

    runner = MinkRunner()

    print(
        f"Mink {VERSION}"
    )

    print(
        "Interactive console"
    )

    print(
        "Type 'exit' to quit."
    )

    print()

    while True:

        try:

            code = input(
                ">>> "
            )

        except (
            KeyboardInterrupt,
            EOFError
        ):

            print()

            break

        code = code.strip()

        if not code:

            continue

        if code.lower() in (
            "exit",
            "quit"
        ):

            break

        try:

            runner.run_source(
                code
            )

        except Exception as error:

            print(
                f"Mink error: {error}"
            )


def help_message():

    print(f"""
Mink {VERSION}

Usage:

    mink
        Start the Mink interactive console

    mink <file>.mink
        Run a Mink program

    mink -c "<code>"
        Execute Mink code directly

    mink --version
        Show Mink version

    mink --help
        Show this help
""")


def main():

    args = sys.argv[1:]

    # No arguments = REPL

    if not args:

        repl()

        return 0

    # Help

    if args[0] in (
        "--help",
        "-h",
        "help"
    ):

        help_message()

        return 0

    # Version

    if args[0] in (
        "--version",
        "-v",
        "version"
    ):

        print(
            f"Mink {VERSION}"
        )

        return 0

    # Direct code

    if args[0] in (
        "-c",
        "--code"
    ):

        if len(args) < 2:

            print(
                "Mink error: "
                "missing code"
            )

            return 1

        return run_code(
            args[1]
        )

    # File

    filename = args[0]

    return run_file(
        filename
    )


if __name__ == "__main__":

    sys.exit(
        main()
    )
