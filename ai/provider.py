"""
Mink AI Provider
Mink 1.0
"""

from abc import ABC, abstractmethod


class AIProvider(ABC):

    @abstractmethod
    def generate(
        self,
        prompt
    ):
        """
        Receive a prompt and return generated text.
        """
        pass
