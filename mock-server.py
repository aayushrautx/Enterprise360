from http.server import BaseHTTPRequestHandler, HTTPServer

class Handler(BaseHTTPRequestHandler):

    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.end_headers()

        self.wfile.write(
            b"Hello! Gateway is working successfully."
        )

server = HTTPServer(("localhost", 9001), Handler)

print("Mock server running on port 9001...")

server.serve_forever()


# python mock-server.py