# -*- coding: utf-8 -*-
"""CPU-intensive update checks for a standalone Python 2.7 / 3 process.

Only this local file is run. Remote sources arrive as bytes on stdin.
No imports from Enigma2, no execution of downloaded Python or shell code.
"""
from __future__ import absolute_import, print_function
import ast
import json
import re
import signal
import sys

LANGUAGES = "EN DE AR CS EL FI FR HU IT NL PL RU SK UA ZH".split()


def version_tuple(text):
    if not re.match(r"^v?[0-9]+(?:\.[0-9]+)*\Z", text) or len(text) > 64:
        raise ValueError("Invalid version")
    return tuple(int(part) for part in text.lstrip("v").split("."))


def plugin_version(source):
    tree = ast.parse(source, filename="plugin.py")
    # Also reject compile-time errors such as a top-level return. Reuse
    # the parsed tree and discard the code object without running it.
    compile(tree, "plugin.py", "exec", 0, True)
    for node in tree.body:
        if not isinstance(node, ast.Assign):
            continue
        if not any(isinstance(t, ast.Name) and t.id in ("__version__", "VERSION", "version")
                   for t in node.targets):
            continue
        try:
            value = ast.literal_eval(node.value)
        except (ValueError, TypeError):
            continue
        if isinstance(value, (str, type(u""))):
            return value.strip()
    raise ValueError("Missing version")


def installer_info(source, language):
    # Skip the large binary payload in the current installer. Older installers
    # without this marker can still use the legacy EN / DE changelog.
    header = source.partition(b"\n# Generic helpers")[0].decode("utf-8")
    match = re.search(r"""^[ \t]*VERSION\s*=\s*["']([^"']+)["']""", header, re.M)
    if not match:
        raise ValueError("Missing installer version")
    version = match.group(1).strip()
    changes = {}
    pattern = r"""^[ \t]*changelog(?:_([A-Z]{2}))?\s*=\s*(['"])(.*?)\2"""
    for code, quote, text in re.findall(pattern, header, re.M | re.S):
        if text.strip() and (not code or code in LANGUAGES):
            changes[code] = text.strip()
    if not any(code in changes for code in LANGUAGES) and "" in changes:
        legacy = changes[""]
        for code, text in re.findall(r"(?:^|\s)(EN|DE):\s*(.*?)(?=\s*\|\s*(?:DE|EN):|$)",
                                     legacy, re.I | re.S):
            changes[code.upper()] = text.strip()
    for code in [language.upper(), "DE", "EN"] + LANGUAGES + [""]:
        if changes.get(code):
            return version, changes[code][:32768]
    return version, ""


def main():
    runtime, mode, argument = sys.argv[1:]
    if runtime != "%d.%d" % sys.version_info[:2]:
        return 2
    signal.alarm(30)
    source = getattr(sys.stdin, "buffer", sys.stdin).read(4194305)
    if not source or len(source) > 4194304:
        raise ValueError("Invalid update length")
    if mode == "plugin":
        version = plugin_version(source)
        result = (version, version_tuple(version) > version_tuple(argument))
    elif mode == "installer":
        result = installer_info(source, argument)
    else:
        raise ValueError("Unknown check")
    print(json.dumps(result, ensure_ascii=True))
    return 0


if __name__ == "__main__":
    sys.exit(main())
