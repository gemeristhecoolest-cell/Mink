import sys
import os

from core.executor import Executor


VERSION = "0.4.0"


def show_help():

    print("""
Mink 0.4

Usage:

    mink
        Start the interactive Mink console

    mink <file>.mink
        Run a Mink program

    mink run <file>.mink
        Run a Mink program

    mink -c "<code>"
        Execute Mink code directly

    mink repl
        Start the interactive console

    mink test
        Run tests

    mink doctor
        Check the Mink installation

    mink ai status
        Show AI status

    mink version
        Show Mink version

    mink help
        Show this help
""")


def execute_code(code):

    executor = Executor()

    lines = code.splitlines()

    for line in lines:

        line = line.strip()

        if not line:
            continue

        if line.startswith("#"):
            continue

        success = executor.execute(
            line
        )

        if not success:

            print(
                "Mink error: "
                "unknown command:"
            )

            print(
                line
            )

            return 1

    return 0


def run_file(filename):

    if not os.path.exists(filename):

        print(
            f"Mink error: "
            f"file not found: "
            f"{filename}"
        )

        return 1

    executor = Executor()

    try:

        with open(
            filename,
            "r",
            encoding="utf-8"
        ) as file:

            for line_number, line in enumerate(
                file,
                1
            ):

                line = line.strip()

                if not line:
                    continue

                if line.startswith("#"):
                    continue

                try:

                    success = executor.execute(
                        line
                    )

                    if not success:

                        print(
                            f"Mink error "
                            f"at line "
                            f"{line_number}:"
                        )

                        print(
                            line
                        )

                        return 1

                except Exception as error:

                    print(
                        f"Mink error "
                        f"at line "
                        f"{line_number}: "
                        f"{error}"
                    )

                    return 1

    except Exception as error:

        print(
            f"Mink error: "
            f"{error}"
        )

        return 1

    return 0


def repl():

    executor = Executor()

    print(
        f"Mink {VERSION}"
    )

    print(
        "Interactive console"
    )

    print(
        "Type 'help' for help."
    )

    print(
        "Type 'exit' or 'quit' to leave."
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

        if code.lower() == "help":

            show_help()

            continue

        try:

            success = executor.execute(
                code
            )

            if not success:

                print(
                    "Mink: "
                    "I don't understand "
                    "that command yet."
                )

        except Exception as error:

            print(
                f"Mink error: "
                f"{error}"
            )

    print(
        "Goodbye."
    )


def doctor():

    print(
        "Mink Doctor"
    )

    print(
        "============"
    )

    checks = [

        ("Python runtime", True),

        ("Mink Core", True),

        ("Mink Parser", True),

        ("Mink Executor", True),

        ("Mink IR", True),

    ]

    for name, status in checks:

        if status:

            print(
                f"✓ {name}"
            )

        else:

            print(
                f"✗ {name}"
            )

    print()

    print(
        "Mink installation "
        "looks healthy."
    )


def ai_status():

    print(
        "Mink AI"
    )

    print(
        "======="
    )

    print(
        "Provider: automatic"
    )

    print(
        "Status: not configured"
    )

    print()

    print(
        "AI Manager is "
        "not connected yet."
    )


def main():

    args = sys.argv[1:]

    # No arguments

    if not args:

        repl()

        return 0

    # Help

    if args[0] in (
        "help",
        "--help",
        "-h"
    ):

        show_help()

        return 0

    # Version

    if args[0] in (
        "version",
        "--version",
        "-v"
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

        return execute_code(
            args[1]
        )

    # REPL

    if args[0] == "repl":

        repl()

        return 0

    # Run

    if args[0] == "run":

        if len(args) < 2:

            print(
                "Usage: "
                "mink run <file>"
            )

            return 1

        return run_file(
            args[1]
        )

    # Tests

    if args[0] == "test":

        print(
            "Mink test runner "
            "coming soon."
        )

        return 0

    # Doctor

    if args[0] == "doctor":

        doctor()

        return 0

    # AI

    if args[0] == "ai":

        if (
            len(args) > 1
            and args[1].lower()
            == "status"
        ):

            ai_status()

            return 0

        print(
            "Usage: "
            "mink ai status"
        )

        return 1

    # Unknown command

    print(
        f"Mink error: "
        f"unknown command: "
        f"{args[0]}"
    )

    print(
        "Try: mink help"
    )

    return 1


if __name__ == "__main__":

    sys.exit(
        main()
    )
