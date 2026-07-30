from ai.manager import AIManager


manager = AIManager()

status = manager.status()

print(
    "Mink AI"
)

print(
    "Provider:",
    status["provider"]
)

print(
    "Status:",
    status["status"]
)
