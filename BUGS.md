# Known bugs

Bugs that exist in the code right now. Newest first. Remove a bug once its fix is confirmed.

<!-- Copy this for each bug:

## Short name of the bug
- Found: YYYY-MM-DD
- What happens:
- How to make it happen:
- Where: file or part of the app
- Likely cause: (say "guess" if not proven)
- Related bugs:

-->

## Lint before commit reads the whole file, not just the part being committed
- Found: 2026-12-27, from a note in the code; not seen happening yet
- What happens: A commit can be blocked by a problem in a part you did not choose to commit, or let through when the problem is already fixed on disk but not in the commit.
- How to make it happen: Stage part of a file, then commit while the rest differs.
- Where: `.githooks/pre-commit`
- Likely cause: it checks the file on disk instead of the staged copy (`git show :file`).
- Related bugs: none known
