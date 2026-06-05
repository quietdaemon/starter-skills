#!/usr/bin/env python3
"""idea-inbox: append a one-line capture to a backlog file and git-commit it.

Usage:
    python3 idea_inbox.py "2026-06-04 — sticker pack idea — merch"

Pure stdlib. Prints "OK — captured" on success, or an error line on failure.
Configure BACKLOG_FILE (and ensure its repo has a writable remote if you want
the commit pushed). Capture-first: this script never prompts.
"""
import os
import subprocess
import sys

# --- configure these two ---
BACKLOG_FILE = os.path.expanduser("~/notes/backlog.md")  # <-- your backlog file
INBOX_HEADING = "## Inbox"                                # section to append under
PUSH = False                                              # set True to push after commit
# ---------------------------

def fail(msg: str) -> None:
    print(f"ERROR — {msg}")
    sys.exit(1)

def main() -> None:
    if len(sys.argv) < 2 or not sys.argv[1].strip():
        fail("no idea text provided")
    line = sys.argv[1].strip()

    path = BACKLOG_FILE
    repo = os.path.dirname(path)
    if not os.path.isdir(repo):
        fail(f"backlog dir not found: {repo}")

    # Append under the inbox heading (create file/heading if missing).
    try:
        text = ""
        if os.path.exists(path):
            with open(path, encoding="utf-8") as f:
                text = f.read()
        if INBOX_HEADING not in text:
            text = (text.rstrip() + f"\n\n{INBOX_HEADING}\n") if text else f"{INBOX_HEADING}\n"
        # insert the new line right after the heading
        head, _, rest = text.partition(INBOX_HEADING)
        new_text = f"{head}{INBOX_HEADING}\n- {line}\n{rest.lstrip(chr(10))}"
        with open(path, "w", encoding="utf-8") as f:
            f.write(new_text)
    except OSError as e:
        fail(f"write failed: {e}")

    # Commit (and optionally push). Non-fatal if there's nothing to commit.
    try:
        subprocess.run(["git", "-C", repo, "add", path], check=True,
                       capture_output=True, timeout=20)
        subprocess.run(["git", "-C", repo, "commit", "-m", f"idea: {line[:60]}"],
                       check=True, capture_output=True, timeout=20)
        if PUSH:
            subprocess.run(["git", "-C", repo, "push"], check=True,
                           capture_output=True, timeout=30)
    except subprocess.CalledProcessError as e:
        fail(f"git failed: {e.stderr.decode().strip() if e.stderr else e}")
    except subprocess.TimeoutExpired:
        fail("git timed out")

    print("OK — captured")

if __name__ == "__main__":
    main()
