import re

from .vocabulary import (
    ALIASES,
    IGNORED_WORDS
)

from .ir import MinkIR


class Parser:

    def clean_words(self, text):

        words = text.lower().split()

        return [
            word
            for word in words
            if word not in IGNORED_WORDS
        ]

    def find_verb(self, words):

        for word in words:

            if word in ALIASES:
                return word

        return None

    def parse(self, text):

        original = text.strip()

        if not original:
            return None

        words = self.clean_words(
            original
        )

        if not words:
            return None

        verb = self.find_verb(
            words
        )

        if verb is None:
            return None

        action = ALIASES[
            verb
        ]

        # -------------------------
        # SAY
        # -------------------------

        if action == "say":

            match = re.search(
                r'["\'](.*?)["\']',
                original
            )

            if match:

                return MinkIR(
                    action="say",
                    args=[
                        match.group(1)
                    ],
                    source=original
                )

            verb_index = (
                original.lower().find(
                    verb.lower()
                )
            )

            if verb_index >= 0:

                remaining = original[
                    verb_index
                    + len(verb):
                ].strip()

                if remaining:

                    return MinkIR(
                        action="say",
                        args=[
                            remaining
                        ],
                        source=original
                    )

            return None

        # -------------------------
        # SET
        # -------------------------

        if action == "set":

            match = re.search(
                r'\bset\s+'
                r'(\w+)\s+'
                r'to\s+'
                r'(.+)',
                original,
                re.IGNORECASE
            )

            if match:

                return MinkIR(
                    action="set",
                    args=[
                        match.group(1),
                        match.group(2).strip()
                    ],
                    source=original
                )

            return None

        # -------------------------
        # ADD
        # -------------------------

        if action == "add":

            match = re.search(
                r'\badd\s+'
                r'(\S+)\s+'
                r'to\s+'
                r'(\w+)',
                original,
                re.IGNORECASE
            )

            if match:

                return MinkIR(
                    action="add",
                    args=[
                        match.group(1),
                        match.group(2)
                    ],
                    source=original
                )

            return None

        # -------------------------
        # SUBTRACT
        # -------------------------

        if action == "subtract":

            match = re.search(
                r'\b'
                r'(?:subtract|remove)\s+'
                r'(\S+)\s+'
                r'(?:from|to)\s+'
                r'(\w+)',
                original,
                re.IGNORECASE
            )

            if match:

                return MinkIR(
                    action="subtract",
                    args=[
                        match.group(1),
                        match.group(2)
                    ],
                    source=original
                )

            return None

        return None
