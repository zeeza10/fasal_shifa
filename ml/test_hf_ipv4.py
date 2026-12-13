import subprocess
import sys
import unittest
from pathlib import Path


REPOSITORY_ROOT = Path(__file__).resolve().parents[1]


class HuggingFaceIPv4Tests(unittest.TestCase):
    def test_prefers_ipv4_without_dropping_results_or_repatching(self) -> None:
        script = """
import importlib
import socket
import tools.hf_ipv4 as hf_ipv4

calls = []
results = [
    (socket.AF_INET6, socket.SOCK_STREAM, 6, "", ("::1", 443, 0, 0)),
    (socket.AF_INET, socket.SOCK_STREAM, 6, "", ("127.0.0.1", 443)),
]

def fake_getaddrinfo(*args, **kwargs):
    calls.append((args, kwargs))
    return results

socket.getaddrinfo = fake_getaddrinfo
hf_ipv4.install()
arguments = ("example.test", 443)
keywords = {"type": socket.SOCK_STREAM}
resolved = socket.getaddrinfo(*arguments, **keywords)
assert [entry[0] for entry in resolved] == [socket.AF_INET, socket.AF_INET6]
assert len(resolved) == len(results)
assert calls == [(arguments, keywords)]

installed_resolver = socket.getaddrinfo
importlib.reload(hf_ipv4)
hf_ipv4.install()
assert socket.getaddrinfo is installed_resolver
"""
        result = subprocess.run(
            [sys.executable, "-c", script],
            cwd=REPOSITORY_ROOT,
            capture_output=True,
            check=False,
            text=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr)


if __name__ == "__main__":
    unittest.main()
