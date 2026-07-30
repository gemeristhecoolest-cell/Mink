"""
Mink Local AI Provider

Works with an OpenAI-compatible local
LLM server.
"""

import json
import urllib.request

from .provider import AIProvider


class LocalAIProvider(
    AIProvider
):

    def __init__(
        self,
        url="http://127.0.0.1:8080/v1/chat/completions",
        model="local-model"
    ):

        self.url = url
        self.model = model

    def generate(
        self,
        prompt
    ):

        data = {

            "model": self.model,

            "messages": [

                {
                    "role": "user",
                    "content": prompt
                }

            ],

            "temperature": 0.1
        }

        body = json.dumps(
            data
        ).encode(
            "utf-8"
        )

        request = urllib.request.Request(

            self.url,

            data=body,

            headers={
                "Content-Type":
                "application/json"
            },

            method="POST"
        )

        try:

            with urllib.request.urlopen(
                request,
                timeout=300
            ) as response:

                result = json.loads(
                    response.read().decode(
                        "utf-8"
                    )
                )

        except Exception as error:

            raise RuntimeError(
                "Mink AI connection failed: "
                + str(error)
            )

        try:

            return (
                result
                ["choices"]
                [0]
                ["message"]
                ["content"]
            )

        except (
            KeyError,
            IndexError,
            TypeError
        ):

            raise RuntimeError(
                "Mink AI returned an invalid response."
            )
