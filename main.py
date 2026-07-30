"""
Mink Programming Language
Mink 1.0 Development

Modes:
    mink
    mink -e "Say \"Hello\""
    mink program.mink
"""

import sys

from translator import translate
from runtime import execute
from context import Context


VERSION = "1.0 Development"


def execute_line(line, context):
    """Translate and execute one Mink instruction."""

    line = line.strip()

    if not line:
        return

    if line.startswith("#"):
        return

    command = translate(line, context)

    if command is not None:
        execute(command, context)


def run_file(filename):
    """Run a Mink source file."""

    print("Mink", VERSION)
    print("Running:", filename)
    print()

    context = Context()

    try:
        with open(filename, "r") as file:
            lines = file.readlines()

    except FileNotFoundError:
        print("Mink Error: File not found:", filename)
        return

    for line in lines:
        execute_line(line, context)


def run_code(code):
    """Run Mink code directly without creating a file."""

    context = Context()

    # Allow multiple lines passed through -e
    for line in code.splitlines():
        execute_line(line, context)


def repl():
    """Start the interactive Mink shell."""

    context = Context()

    print("Mink", VERSION)
    print("Interactive Mode")
    print("Type 'help' for help.")
    print("Type 'exit' or 'quit' to leave.")
    print()

    while True:
        try:
            line = input("> ")

        except KeyboardInterrupt:
            print()
            continue

        except EOFError:
            print()
            break

        command = line.strip().lower()

        if command in ("exit", "quit"):
            break

        if command == "help":
            print()
            print("Mink Interactive Mode")
            print()
            print("Examples:")
            print('  Say "Hello"')
            print("  Set score to 10")
            print("  Add 5 to score")
            print("  Say score")
            print()
            print("Commands:")
            print("  help")
            print("  exit")
            print("  quit")
            print()
            continue

        execute_line(line, context)


def show_help():
    print("Mink Programming Language", VERSION)
    print()
    print("Usage:")
    print("  mink                     Start interactive mode")
    print("  mink <file.mink>         Run a Mink file")
    print("  mink -e <code>           Run Mink code directly")
    print("  mink --version           Show version")
    print("  mink --help              Show help")
    print()


def main():
    args = sys.argv[1:]

    # No arguments = REPL
    if not args:
        repl()
        return

    # Help
    if args[0] in ("--help", "-h"):
        show_help()
        return

    # Version
    if args[0] in ("--version", "-v"):
        print("Mink", VERSION)
        return

    # Execute code directly
    if args[0] in ("-e", "--execute"):
        if len(args) < 2:
            print("Mink Error: No code provided.")
            print('Example: mink -e \'Say "Hello"\'')
            return

        run_code(" ".join(args[1:]))
        return

    # Run file
    filename = args[0]
    run_file(filename)


if __name__ == "__main__":
    main()
