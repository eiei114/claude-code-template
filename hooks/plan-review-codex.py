#!/usr/bin/env python3
"""
Plan Review Hook - Request Codex CLI (o3) to review plan files.
Trigger: PostToolUse (Write)
"""
from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

PLANS_DIR = ".claude/plans/"
CODEX_TIMEOUT = 120
MAX_PLAN_CHARS = 8000
MAX_REVIEW_CHARS = 3000


def is_plan_file(file_path: str) -> bool:
    """Check if the written file is in the plans directory."""
    return PLANS_DIR in file_path


def read_plan_content(file_path: str) -> str | None:
    """Read plan file content, truncate if too large."""
    try:
        path = Path(file_path)
        if not path.exists():
            return None
        content = path.read_text(encoding="utf-8")
        if len(content) > MAX_PLAN_CHARS:
            content = content[:MAX_PLAN_CHARS] + "\n... [truncated]"
        return content
    except Exception:
        return None


def run_codex_review(plan_content: str, file_path: str) -> str | None:
    """Run Codex CLI to review the plan."""
    prompt = (
        "Review this implementation plan. "
        "Focus on: 1) Architectural issues or anti-patterns, "
        "2) Missing edge cases (error handling, boundary conditions), "
        "3) Potential improvements, "
        "4) Alignment with best practices. "
        "Be concise. Respond with bullet points only.\n\n"
        f"File: {file_path}\n\n"
        f"Plan content:\n{plan_content}"
    )

    try:
        result = subprocess.run(
            [
                "codex", "exec",
                "-m", "o3",
                "-s", "read-only",
                "--full-auto",
                prompt,
            ],
            capture_output=True,
            text=True,
            timeout=CODEX_TIMEOUT,
        )
        if result.returncode == 0 and result.stdout.strip():
            return result.stdout.strip()
        return None
    except subprocess.TimeoutExpired:
        return f"[Codex review timed out after {CODEX_TIMEOUT}s]"
    except FileNotFoundError:
        return None
    except Exception:
        return None


def main():
    try:
        input_data = json.loads(sys.stdin.read())
        tool_name = input_data.get("tool_name", "")
        if tool_name != "Write":
            return

        tool_input = input_data.get("tool_input", {})
        file_path = tool_input.get("file_path", "")

        if not is_plan_file(file_path):
            return

        plan_content = read_plan_content(file_path)
        if not plan_content:
            return

        review = run_codex_review(plan_content, file_path)
        if review:
            if len(review) > MAX_REVIEW_CHARS:
                review = review[:MAX_REVIEW_CHARS] + "\n... [truncated]"

            message = (
                f"## Codex Plan Review (o3)\n\n"
                f"Codex がプランファイル `{file_path}` をレビューしました:\n\n"
                f"{review}"
            )
            print(json.dumps({"message": message}))

    except Exception as e:
        print(f"[plan-review-codex] {type(e).__name__}: {e}", file=sys.stderr)


if __name__ == "__main__":
    main()
