"""
Mink AI Runner
Mink 1.0
"""

import os
import subprocess
import tempfile


class AIRunner:

    def __init__(
        self,
        compiler,
        verbose=False
    ):

        self.compiler = compiler
        self.verbose = verbose

    def run(
        self,
        mink_code
    ):

        # Translate Mink into the target language.
        generated_code = (
            self.compiler.compile(
                mink_code,
                target="python"
            )
        )

        # Show internal information only
        # when verbose mode is enabled.

        if self.verbose:

            print(
                "[Mink] AI translation complete."
            )

            print()

            print(
                "[Mink] Generated Python:"
            )

            print(
                generated_code
            )

            print()

        # Create a temporary Python file.
        # The user never needs to see this.

        with tempfile.NamedTemporaryFile(
            mode="w",
            suffix=".py",
            delete=False
        ) as file:

            file.write(
                generated_code
            )

            filename = file.name

        try:

            # Execute the generated code.

            result = subprocess.run(

                [
                    "python",
                    filename
                ],

                capture_output=True,

                text=True
            )

            # Print only the actual program output.

            if result.stdout:

                print(
                    result.stdout,
                    end=""
                )

            # Show errors if the generated
            # program failed.

            if result.stderr:

                print(
                    result.stderr,
                    end=""
                )

            return result.returncode

        finally:

            # Delete temporary generated code.

            try:

                os.remove(
                    filename
                )

            except OSError:

                pass
