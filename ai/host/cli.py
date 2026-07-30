from .server import MinkAIServer


def run_host():

    print(
        "Starting Mink AI Host..."
    )

    server = MinkAIServer(
        host="0.0.0.0",
        port=8090
    )

    server.start()
