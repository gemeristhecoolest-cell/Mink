"""
Mink Validator
"""


VALID_ACTIONS = {
    "say",
    "set",
    "add",
    "unknown"
}


def validate(
    instruction
):

    if (
        instruction.action
        not in VALID_ACTIONS
    ):

        return False

    return True
