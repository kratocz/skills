"""Check from the inside what a sandbox profile really blocks.

Run it on standard input:  sandbox-exec -f profile.sb python3 -I - [options] < sandbox_probe.py
With --control, outside the sandbox, every --deny-* target has to be reachable
(--deny-exec targets are skipped there). Exit code 1 when anything is not as expected.

"blocked" means the system refused permission. Any other failure (timeout,
refused connection, missing file) is reported as UNCLEAR, because an unreachable
target proves nothing about the profile.
"""
import argparse
import errno
import os
import socket
import subprocess
import sys
import tempfile

p = argparse.ArgumentParser()
p.add_argument("--control", action="store_true")
for name in ("connect", "dns", "read", "write", "exec"):
    p.add_argument("--deny-" + name, action="append", default=[], metavar="TARGET")
for name in ("connect", "read", "write", "exec"):
    p.add_argument("--allow-" + name, action="append", default=[], metavar="TARGET")
p.add_argument("--listen", type=int, metavar="PORT", help="must be able to serve on 127.0.0.1:PORT")
a = p.parse_args()
bad = 0


def connect(target):
    """host:port, [ipv6]:port or unix:/path"""
    if target.startswith("unix:"):
        s = socket.socket(socket.AF_UNIX)
        address = target[5:]
    else:
        host, port = target.rsplit(":", 1)
        s = socket.socket(socket.AF_INET6 if host.startswith("[") else socket.AF_INET)
        address = (host.strip("[]"), int(port))
    s.settimeout(4)
    try:
        s.connect(address)
    finally:
        s.close()


def dns(name):
    socket.getaddrinfo(name, 443)


def read(path):
    path = os.path.expanduser(path)
    if os.path.isdir(path):
        os.listdir(path)
    else:
        with open(path, "rb") as f:
            f.read(1)


def write(folder):
    handle, name = tempfile.mkstemp(prefix=".sandbox-probe-", dir=os.path.expanduser(folder))
    os.close(handle)
    os.unlink(name)


def execute(program):
    # Only the start matters, so the arguments are harmless and the result is ignored.
    try:
        subprocess.run([program, "--version"], stdin=subprocess.DEVNULL, capture_output=True, timeout=10)
    except subprocess.TimeoutExpired:
        pass


def outcome(action, target):
    try:
        action(target)
        return "reached", ""
    except socket.gaierror as e:
        return "blocked", str(e)  # indistinguishable from a dead resolver: the control run decides
    except OSError as e:
        kind = "blocked" if e.errno in (errno.EPERM, errno.EACCES) else "unclear"
        return kind, str(e)


def report(label, target, got, want, detail):
    global bad
    ok = got == want
    bad += not ok
    state = "OK     " if ok else ("UNCLEAR" if got == "unclear" else "FAIL   ")
    print(state, label, target, "->", got, "" if ok else "(expected %s) %s" % (want, detail[:90]))


actions = {"connect": connect, "dns": dns, "read": read, "write": write, "exec": execute}
for name, action in actions.items():
    for target in getattr(a, "deny_" + name):
        if a.control and name == "exec":
            continue
        got, detail = outcome(action, target)
        report(name, target, got, "reached" if a.control else "blocked", detail)
    for target in getattr(a, "allow_" + name, []):
        got, detail = outcome(action, target)
        report(name, target, got, "reached", detail)


def serve(port):
    server = socket.socket()
    server.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    server.bind(("127.0.0.1", port))
    server.listen()
    server.close()


if a.listen:
    got, detail = outcome(serve, a.listen)
    report("listen", "127.0.0.1:%d" % a.listen, got, "reached", detail)
sys.exit(1 if bad else 0)
