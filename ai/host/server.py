import json
import threading
from http.server import HTTPServer, BaseHTTPRequestHandler


class MinkAIHandler(BaseHTTPRequestHandler):

    def do_GET(self):

        if self.path == "/mink-ai":

            response = {
                "name": "Mink AI",
                "version": "1.0",
                "service": "mink-ai",
                "status": "online"
            }

            data = json.dumps(
                response
            ).encode()

            self.send_response(200)

            self.send_header(
                "Content-Type",
                "application/json"
            )

            self.send_header(
                "Content-Length",
                str(len(data))
            )

            self.end_headers()

            self.wfile.write(data)

            return

        if self.path == "/health":

            data = b'{"status":"ok"}'

            self.send_response(200)

            self.send_header(
                "Content-Type",
                "application/json"
            )

            self.send_header(
                "Content-Length",
                str(len(data))
            )

            self.end_headers()

            self.wfile.write(data)

            return

        self.send_response(404)

        self.end_headers()

    def log_message(
        self,
        format,
        *args
    ):

        print(
            "[Mink AI]",
            format % args
        )


class MinkAIServer:

    def __init__(
        self,
        host="0.0.0.0",
        port=8080
    ):

        self.host = host

        self.port = port

        self.server = HTTPServer(
            (
                self.host,
                self.port
            ),
            MinkAIHandler
        )

    def start(self):

        print()
        print(
            "Mink AI Host"
        )

        print(
            "=============="
        )

        print(
            f"Address: "
            f"http://{self.host}:"
            f"{self.port}"
        )

        print(
            "Status: ONLINE"
        )

        print()
        print(
            "Waiting for "
            "Mink devices..."
        )

        try:

            self.server.serve_forever()

        except KeyboardInterrupt:

            print()
            print(
                "Stopping Mink AI..."
            )

            self.server.shutdown()
