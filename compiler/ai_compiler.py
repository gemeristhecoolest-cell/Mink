"""
Mink AI Compiler
Mink 1.0
"""

from ai.manager import AIManager
from ai.translator import MinkTranslator


class AICompiler:

    def __init__(
        self,
        manager=None
    ):

        # If an AIManager was provided,
        # use it normally.

        if isinstance(
            manager,
            AIManager
        ):

            self.manager = manager

            provider = (
                self.manager.get_provider()
            )

        # If a provider was passed directly,
        # use it directly.

        elif manager is not None:

            self.manager = None

            provider = manager

        # If nothing was provided,
        # create the default manager.

        else:

            self.manager = AIManager()

            provider = (
                self.manager.get_provider()
            )

        self.translator = MinkTranslator(
            provider
        )

    def compile(
        self,
        mink_code,
        target="python"
    ):

        return self.translator.translate(
            mink_code,
            target
        )

    def compile_to_file(
        self,
        mink_code,
        filename,
        target="python"
    ):

        generated = self.compile(
            mink_code,
            target
        )

        with open(
            filename,
            "w"
        ) as file:

            file.write(
                generated
            )

        return filename
