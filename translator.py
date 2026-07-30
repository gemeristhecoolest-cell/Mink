"""
Mink Translator
Version 0.2

Translates flexible Mink commands into canonical commands.
"""

import re


def translate(line, context=None):
    line = line.strip()

    if not line:
        return None

    # --------------------------------
    # SAY
    # --------------------------------

    # Say "Hello"
    # Do say "Hello"
    # Just say "Hello"
    # Print "Hello"
    # Output "Hello"

    match = re.match(
        r'^(?:do\s+)?(?:just\s+)?(?:say|print|output)\s+["\'](.*?)["\']$',
        line,
        re.IGNORECASE
    )

    if match:
        return {
            "action": "say",
            "value": match.group(1)
        }

    # --------------------------------
    # SAY VARIABLE
    # --------------------------------

    # Say score
    # Print score
    # Output score

    match = re.match(
        r'^(?:do\s+)?(?:say|print|output)\s+([A-Za-z_][A-Za-z0-9_]*)$',
        line,
        re.IGNORECASE
    )

    if match:
        return {
            "action": "say_variable",
            "name": match.group(1)
        }

    # --------------------------------
    # SET VARIABLE
    # --------------------------------

    # Set score to 10
    # Do set score to 10
    # Let score be 10
    # Make score 10

    match = re.match(
        r'^(?:do\s+)?(?:set|let)\s+([A-Za-z_][A-Za-z0-9_]*)\s+(?:to|be)\s+(-?\d+(?:\.\d+)?)$',
        line,
        re.IGNORECASE
    )

    if not match:
        match = re.match(
            r'^(?:do\s+)?make\s+([A-Za-z_][A-Za-z0-9_]*)\s+(-?\d+(?:\.\d+)?)$',
            line,
            re.IGNORECASE
        )

    if match:
        value = match.group(2)

        if "." in value:
            value = float(value)
        else:
            value = int(value)

        return {
            "action": "set",
            "name": match.group(1),
            "value": value
        }

    # --------------------------------
    # ADD
    # --------------------------------

    # Add 5 to score
    # Do add 5 to score

    match = re.match(
        r'^(?:do\s+)?add\s+(-?\d+(?:\.\d+)?)\s+to\s+([A-Za-z_][A-Za-z0-9_]*)$',
        line,
        re.IGNORECASE
    )

    if match:
        value = match.group(1)

        if "." in value:
            value = float(value)
        else:
            value = int(value)

        return {
            "action": "add",
            "name": match.group(2),
            "value": value
        }

    # --------------------------------
    # UNKNOWN
    # --------------------------------

    return {
        "action": "unknown",
        "original": line
    }
