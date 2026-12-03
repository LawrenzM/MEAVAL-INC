#!/usr/bin/env python3
"""Serve the PetMate web dashboard locally.

Run with: python app.py
Then open: http://localhost:8000
"""

from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path


HOST = "127.0.0.1"
PORT = 8000
WEB_DIRECTORY = Path(__file__).resolve().parent / "web"


def main() -> None:
    handler = lambda *args, **kwargs: SimpleHTTPRequestHandler(
        *args, directory=str(WEB_DIRECTORY), **kwargs
    )
    server = ThreadingHTTPServer((HOST, PORT), handler)
    print(f"PetMate is running at http://{HOST}:{PORT}")
    print("Press Ctrl+C to stop the server.")

    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nServer stopped.")
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
