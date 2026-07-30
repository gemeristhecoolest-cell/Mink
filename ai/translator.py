"""
Mink AI Translator
"""

from .prompt import build_prompt


class MinkTranslator:

    def __init__(
        self,
        provider
    ):

        self.provider = provider

    def translate(
        self,
        mink_code,
        target="python"
    ):

        prompt = build_prompt(
            mink_code,
            target
        )

        result = self.provider.generate(
            prompt
        )

        return self.clean_code(
            result
        )

    def clean_code(
        self,
        code
    ):

        code = code.strip()

        # Remove accidental Markdown fences

        if code.startswith(
            "```"
        ):

            lines = code.splitlines()

            if lines:

                lines = lines[1:]

            if (
                lines
                and lines[-1]
                .strip()
                == "```"
            ):

                lines = lines[:-1]

            code = "\n".join(
                lines
            )

        return code.strip()
