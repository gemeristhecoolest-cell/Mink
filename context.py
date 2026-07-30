"""
Mink Context
Mink 1.0

The Context stores everything Mink currently knows.
"""


class Context:

    def __init__(self):
        # Normal variables
        self.variables = {}

        # Named nouns / objects
        self.nouns = {}

        # Loaded sections
        self.sections = {}

        # User functions
        self.functions = {}

        # Current execution state
        self.state = {}

    # ==================================
    # VARIABLES
    # ==================================

    def set_variable(self, name, value):
        self.variables[name] = value

    def get_variable(self, name):
        return self.variables.get(name)

    def has_variable(self, name):
        return name in self.variables

    # ==================================
    # NOUNS
    # ==================================

    def create_noun(self, name, noun_type=None):
        noun = {
            "name": name,
            "type": noun_type,
            "properties": {}
        }

        self.nouns[name] = noun

        return noun

    def get_noun(self, name):
        return self.nouns.get(name)

    def has_noun(self, name):
        return name in self.nouns

    # ==================================
    # PROPERTIES
    # ==================================

    def set_property(self, noun_name, property_name, value):

        if not self.has_noun(noun_name):
            self.create_noun(noun_name)

        self.nouns[noun_name]["properties"][property_name] = value

    def get_property(self, noun_name, property_name):

        noun = self.get_noun(noun_name)

        if noun is None:
            return None

        return noun["properties"].get(property_name)

    # ==================================
    # SECTIONS
    # ==================================

    def load_section(self, name, data):
        self.sections[name] = data

    # ==================================
    # FUNCTIONS
    # ==================================

    def register_function(self, name, function):
        self.functions[name] = function

    # ==================================
    # DEBUG
    # ==================================

    def debug(self):

        print()
        print("===== MINK CONTEXT =====")

        print("\nVariables:")

        for name, value in self.variables.items():
            print(f"  {name} = {value}")

        print("\nNouns:")

        for name, noun in self.nouns.items():
            print(f"  {name} = {noun}")

        print("\nSections:")

        for name in self.sections:
            print(f"  {name}")

        print("\nFunctions:")

        for name in self.functions:
            print(f"  {name}")

        print("========================")
        print()
