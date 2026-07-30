"""
Mink Value System
Mink 1.0
"""


class MinkValue:

    type_name = "value"

    def __init__(self, value):
        self.value = value

    def __str__(self):
        return str(self.value)

    def __repr__(self):
        return (
            f"{self.__class__.__name__}"
            f"({self.value!r})"
        )


class MinkString(MinkValue):

    type_name = "string"


class MinkNumber(MinkValue):

    type_name = "number"


class MinkBoolean(MinkValue):

    type_name = "boolean"


class MinkList(MinkValue):

    type_name = "list"


class MinkNoun:

    type_name = "noun"

    def __init__(
        self,
        name,
        noun_type=None
    ):

        self.name = name
        self.noun_type = noun_type
        self.properties = {}

    def set_property(
        self,
        name,
        value
    ):

        self.properties[name] = value

    def get_property(
        self,
        name
    ):

        return self.properties.get(
            name
        )

    def __repr__(self):

        return (
            f"MinkNoun("
            f"name={self.name!r}, "
            f"type={self.noun_type!r}, "
            f"properties="
            f"{self.properties!r})"
        )
