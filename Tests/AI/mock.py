"""One local Chat Completions endpoint for the Swift integration tests."""

import json
import sys
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path


class Handler(BaseHTTPRequestHandler):
    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers['Content-Length'])))
        model = body['model']
        if self.path != '/v1/chat/completions' or body['stream'] is not False:
            return self.send_error(400)
        if self.headers.get('Content-Type') != 'application/json':
            return self.send_error(415)
        if model == 'slow':
            time.sleep(5)
        elif model == 'redirect':
            self.send_response(307)
            self.send_header('Location', '/leak')
            return self.end_headers()
        elif model == 'limited':
            return self.send_error(429, 'Private diagnostics')
        elif model == 'denied':
            return self.send_error(401)
        elif model == 'probe':
            if body['messages'] != [{'role': 'user', 'content': 'Reply with OK.'}]:
                return self.send_error(400)
            if self.headers.get('Authorization') is not None:
                return self.send_error(401)
        elif model == 'review':
            if self.headers.get('Authorization') != 'Bearer test-placeholder':
                return self.send_error(401)
            system, user = body['messages']
            if system['role'] != 'system' or not system['content'].endswith('\n\nOutline scope'):
                return self.send_error(400)
            if user != {'role': 'user', 'content': '已脱敏\nNotes for the brief'}:
                return self.send_error(422)

        self.send_response(200)
        self.send_header('Content-Type', 'application/json')
        self.end_headers()
        if model == 'invalid':
            return self.wfile.write(b'not JSON')
        text = ' \n' if model == 'empty' else 'OK ✓'
        self.wfile.write(json.dumps({'choices': [{'message': {'content': text}}]}).encode())

    def log_message(self, *args):
        pass


with ThreadingHTTPServer(('127.0.0.1', 0), Handler) as server:
    Path(sys.argv[1]).write_text(str(server.server_port))
    server.serve_forever()
