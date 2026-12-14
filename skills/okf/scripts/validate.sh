#!/bin/sh
set -eu
bundle="${1:?usage: validate.sh <bundle>}"
test -f "$bundle/index.md" || { echo "missing index.md"; exit 1; }
test -f "$bundle/log.md" || { echo "missing log.md"; exit 1; }
find "$bundle" -name '*.md' -exec sh -c '
  for f do
    case "$f" in */index.md|*/log.md) continue ;; esac
    [ "$(head -n 1 "$f")" = "---" ] || { echo "no frontmatter: $f"; exit 1; }
    grep -qE "^type: .+" "$f" || { echo "no type: $f"; exit 1; }
  done
' sh {} +
echo ok
