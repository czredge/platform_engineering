#!/usr/bin/env python3
"""redact.py: remove anything that looks like a secret before text leaves for a model. Reads stdin, prints the result and how many were removed."""
import re, sys
SECRETS = [r"(?i)(password|passwd|secret|token|api[_-]?key)\s*[=:]\s*\S+", r"postgres(?:ql)?://[^:\s]+:[^@\s]+@", r"AKIA[0-9A-Z]{16}", r"-----BEGIN [A-Z ]*PRIVATE KEY-----"]

def redact(text):
    n = 0
    for p in SECRETS:
        text, k = re.subn(p, "[REDACTED]", text); n += k
    return text, n

if __name__ == "__main__":
    text, n = redact(sys.stdin.read())
    print(text, end=""); print(f"({n} secret-looking value(s) removed)", file=sys.stderr)
