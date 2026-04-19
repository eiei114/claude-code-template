#!/usr/bin/env python3
"""
Error-to-Codex Hook - Detect errors and suggest Codex analysis.
Trigger: PostToolUse (Bash)
"""
from __future__ import annotations

import json
import re
import sys

ERROR_PATTERNS = [
    # Generic error patterns
    r"Fatal error:",
    r"fatal error:",
    r"error:",
    r"Error:",
    r"FAILED",
    r"failed",
    r"Segmentation fault",
    r"Undefined symbol",
    r"Build failed",
    # --- Add your project-specific error patterns below ---
    # r"EXC_BAD_ACCESS",
    # r"EXC_BREAKPOINT",
    # r"xcodebuild:.*error:",
]

SKIP_COMMANDS = [
    "git status", "git log", "git diff", "git branch",
    "ls", "dir", "pwd", "cd", "echo", "cat",
    "codex", "gemini",
]

SKIP_ERRORS = [
    "command not found",
    "already exists",
    "No such file",
    "not a git repository",
    "nothing to commit",
]


def should_skip_command(command: str) -> bool:
    cmd_lower = command.lower().strip()
    return any(cmd_lower.startswith(skip) for skip in SKIP_COMMANDS)


def should_skip_error(output: str) -> bool:
    return any(skip in output for skip in SKIP_ERRORS)


def detect_error(output: str) -> str | None:
    if not output or len(output) < 20:
        return None
    for pattern in ERROR_PATTERNS:
        if re.search(pattern, output):
            return pattern
    return None


def main():
    try:
        input_data = json.loads(sys.stdin.read())
        tool_name = input_data.get("tool_name", "")
        if tool_name != "Bash":
            return

        tool_input = input_data.get("tool_input", {})
        command = tool_input.get("command", "")
        output = input_data.get("tool_output", "")

        if should_skip_command(command):
            return
        if should_skip_error(output):
            return

        error_pattern = detect_error(output)
        if error_pattern:
            error_lines = output.strip().split("\n")[:5]
            error_summary = "\n".join(error_lines)
            suggestion = (
                f"エラーを検出しました（パターン: {error_pattern}）\n"
                f"```\n{error_summary}\n```\n"
                f"codex-debugger エージェントに根本原因分析を委譲することを検討してください。"
            )
            print(json.dumps({"message": suggestion}))

    except Exception as e:
        print(f"[error-to-codex] {type(e).__name__}: {e}", file=sys.stderr)


if __name__ == "__main__":
    main()
