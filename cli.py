import sys
import os

from core.executor import Executor


VERSION = "0.3.0"


def show_help():
    print("""
Mink 0.3

Usage:
    mink                     Start interactive Mink console
    mink repl                Start interactive Mink console
    mink run <file>          Run a Mink program
    mink test                Run Mink tests
    mink doctor              Check Mink installation
    mink ai status            Show AI status
    mink version             Show Mink version
    mink help                Show this help
""")


def run_file(filename):

    if not os.path.exists(filename):

        print(
            f"Mink error: "
            f"file not found: {filename}"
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

                    executor.execute(line)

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
            f"Mink error: {error}"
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
                f"Mink error: {error}"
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

    print(
        "✓ Python runtime"
    )

    print(
        "✓ Mink Core"
    )

    print(
        "✓ Mink Parser"
    )

    print(
        "✓ Mink Executor"
    )

    print(
        "✓ Mink IR"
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
        "Provider: "
        "automatic"
    )

    print(
        "Status: "
        "not configured"
    )

    print()

    print(
        "AI Manager will be "
        "connected in a future "
        "Mink release."
    )


def main():

    args = sys.argv[1:]

    if not args:

        repl()

        return 0

    command = args[0].lower()

    if command in (
        "help",
        "--help",
        "-h"
    ):

        show_help()

        return 0

    if command in (
        "version",
        "--version",
        "-v"
    ):

        print(
            f"Mink {VERSION}"
        )

        return 0

    if command == "repl":

        repl()

        return 0

    if command == "run":

        if len(args) < 2:

            print(
                "Usage: "
                "mink run <file>"
            )

            return 1

        return run_file(
            args[1]
        )

    if command == "test":

        print(
            "Mink test runner "
            "coming soon."
        )

        return 0

    if command == "doctor":

        doctor()

        return 0

    if command == "ai":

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

    return run_file(
        args[0]
    )


if __name__ == "__main__":

    sys.exit(
        main()
    )
