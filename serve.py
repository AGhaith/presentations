"""Serve the presentations on http://127.0.0.1:8765 and let the deck editor save straight into its own file.

Run it with start.bat (or `python serve.py`). Only this computer can reach it, and the only files it will
ever write are existing decks/*.html.
"""
import http.server
import os
import sys
import webbrowser
from pathlib import Path
from urllib.parse import unquote, urlparse

ROOT = Path(__file__).resolve().parent
DECKS = ROOT / "decks"
PORT = 8765
URL = f"http://127.0.0.1:{PORT}/"


class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(ROOT), **kwargs)

    def end_headers(self):
        # always serve the latest saved version
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def do_PUT(self):
        target = (ROOT / unquote(urlparse(self.path).path).lstrip("/")).resolve()
        if target.parent != DECKS or target.suffix != ".html" or not target.is_file():
            self.send_error(403, "Only existing decks/*.html files can be saved")
            return
        body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        tmp = target.with_suffix(".html.tmp")
        tmp.write_bytes(body)
        os.replace(tmp, target)  # all or nothing: a crash never leaves half a file
        self.send_response(204)
        self.end_headers()


def main():
    try:
        server = http.server.ThreadingHTTPServer(("127.0.0.1", PORT), Handler)
    except OSError:
        # already running from an earlier start: just open it
        webbrowser.open(URL)
        return
    print(f"Presentations running at {URL}\nClose this window to stop.")
    webbrowser.open(URL)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    sys.exit(main())
