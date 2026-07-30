class MinkIR:
    def __init__(
        self,
        action,
        args=None,
        source="",
        confidence=1.0
    ):
        self.action = action
        self.args = args or []
        self.source = source
        self.confidence = confidence

    def __repr__(self):
        return (
            f"MinkIR("
            f"action={self.action!r}, "
            f"args={self.args!r}, "
            f"confidence={self.confidence})"
        )

    def to_dict(self):
        return {
            "action": self.action,
            "args": self.args,
            "source": self.source,
            "confidence": self.confidence,
        }
