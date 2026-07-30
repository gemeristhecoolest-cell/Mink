"""
Mink Runtime
Mink 1.0 Development
"""


def execute(command, context):
    if command is None:
        return

    action = command.get("action")

    # -------------------------------
    # SAY TEXT
    # -------------------------------

    if action == "say":
        print(command.get("value", ""))
        return

    # -------------------------------
    # SAY VARIABLE
    # -------------------------------

    if action == "say_variable":
        name = command.get("name")

        if not context.has_variable(name):
            print("Mink Error: Unknown noun or variable:", name)
            return

        print(context.get_variable(name))
        return

    # -------------------------------
    # SET
    # -------------------------------

    if action == "set":
        name = command.get("name")
        value = command.get("value")

        context.set_variable(name, value)

        return

    # -------------------------------
    # ADD
    # -------------------------------

    if action == "add":
        name = command.get("name")
        value = command.get("value")

        if not context.has_variable(name):
            print("Mink Error: Unknown variable:", name)
            return

        current_value = context.get_variable(name)

        if not isinstance(current_value, (int, float)):
            print("Mink Error: Cannot add to:", name)
            return

        context.set_variable(
            name,
            current_value + value
        )

        return

    # -------------------------------
    # UNKNOWN
    # -------------------------------

    if action == "unknown":
        print(
            "Mink Error: I don't understand:",
            command.get("original", "")
        )
        return

    print("Mink Error: Unknown action:", action)
