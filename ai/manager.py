"""
Mink AI Provider Manager
Mink 1.0
"""

import os

from .local import LocalAIProvider


class AIManager:

    def __init__(self):

        self.provider = None
        self.provider_name = None

    def use_local(
        self,
        url=None,
        model=None
    ):

        if url is None:

            url = os.environ.get(
                "MINK_AI_URL",
                "http://127.0.0.1:8080/v1/chat/completions"
            )

        if model is None:

            model = os.environ.get(
                "MINK_AI_MODEL",
                "local-model"
            )

        self.provider = LocalAIProvider(
            url=url,
            model=model
        )

        self.provider_name = "local"

        return self.provider

    def get_provider(self):

        if self.provider is None:

            self.use_local()

        return self.provider

    def status(self):

        if self.provider is None:

            return {
                "provider": "none",
                "status": "not configured"
            }

        return {
            "provider": self.provider_name,
            "status": "configured"
        }
