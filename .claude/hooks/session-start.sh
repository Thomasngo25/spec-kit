#!/bin/bash
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-.}"

# The package installs into the system Python, so its check lives in that Python's package directory
pyhashes="$(python3 -I -c 'import sysconfig; print(sysconfig.get_path("purelib"))')/.session-start.sha256"
if ! sha256sum --check --status "$pyhashes" 2>/dev/null; then
  # Delete the old hashes first, so a failed install runs again next time
  rm -f "$pyhashes"

  # Editable install, so the working tree is what gets tested
  python3 -m pip install -e ".[test]"

  # List this script and every file that decides what gets installed
  sha256sum .claude/hooks/session-start.sh pyproject.toml > "$pyhashes"
fi
