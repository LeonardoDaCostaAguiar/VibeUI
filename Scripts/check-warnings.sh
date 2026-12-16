#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
python3 - <<'PYEOF'
import pathlib
import re
import sys

findings = []
for root in ["Sources", "Tests", "VibeUIUITests"]:
    for path in sorted(pathlib.Path(root).rglob("*.swift")):
        text = path.read_text(errors="ignore")
        for match in re.finditer(r"\{\s*\[([^\]]+)\]\s*([^{]*?)\bin\b", text):
            captures = [item.strip() for item in match.group(1).split(",")]
            start = text.index("{", match.start())
            depth = 0
            end = start
            while end < len(text):
                if text[end] == "{":
                    depth += 1
                elif text[end] == "}":
                    depth -= 1
                    if depth == 0:
                        break
                end += 1
            body = text[match.end():end]
            for capture in captures:
                name = capture.split()[-1]
                if not re.search(r"\b" + re.escape(name) + r"\b", body):
                    line = text[:match.start()].count("\n") + 1
                    findings.append(f"{path}:{line} capture {name} never used")
        for number, line_text in enumerate(text.splitlines(), start=1):
            if re.search(r"withAnimation\([^)]*\) \{ [A-Za-z_.]+\.insert\(", line_text):
                findings.append(f"{path}:{number} result of withAnimation unused (insert)")
            if "nonisolated(unsafe) private static let" in line_text:
                findings.append(f"{path}:{number} nonisolated(unsafe) on constant")
            if ".foregroundColor(" in line_text or ".cornerRadius(" in line_text:
                findings.append(f"{path}:{number} deprecated SwiftUI API")

if findings:
    print("\n".join(findings))
    sys.exit(1)
print("warnings sweep clean")
PYEOF
