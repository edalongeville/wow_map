#!/usr/bin/env bash
# Fails when ForeverMap/ changed since <base> without a `## Version` bump in the .toc.
# Usage: check-version.sh <base-ref>
set -euo pipefail
base="${1:?base ref}"
toc=ForeverMap/ForeverMap.toc

changed=$(git diff --name-only "$base" HEAD -- ForeverMap)
[ -z "$changed" ] && { echo "ForeverMap/ unchanged"; exit 0; }

if ! git cat-file -e "$base:$toc" 2>/dev/null; then
  echo "$toc is new: nothing to compare"
  exit 0
fi

ver() { sed -n 's/^## Version:[[:space:]]*//p' | tr -d '\r' | head -1; }
old=$(git show "$base:$toc" | ver)
new=$(ver < "$toc")

if [ "$(printf '%s\n%s\n' "$old" "$new" | sort -V | tail -1)" = "$new" ] && [ "$old" != "$new" ]; then
  echo "Version bumped: $old -> $new"
else
  echo "::error file=$toc::ForeverMap/ changed but ## Version is still $new (was $old); bump it."
  exit 1
fi
