import os


PROJECT_FILES = [
    "mink.toml",
    "mink.json",
    ".mink",
]


def find_project(start=None):

    if start is None:

        start = os.getcwd()

    current = os.path.abspath(
        start
    )

    while True:

        for filename in PROJECT_FILES:

            path = os.path.join(
                current,
                filename
            )

            if os.path.exists(path):

                return current

        parent = os.path.dirname(
            current
        )

        if parent == current:

            break

        current = parent

    return None


def is_mink_project():

    return (
        find_project()
        is not None
    )
