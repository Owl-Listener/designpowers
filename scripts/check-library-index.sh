#!/usr/bin/env bash
# Verify the pinned design-library index against the live upstream library.
#
# The pinned index (skills/design-library/library-index.md) is an offline
# snapshot used for browsing without a network call. Upstream
# (VoltAgent/awesome-design-md) adds and removes brands over time, so this
# check compares the two:
#
#   - a slug in our index that no longer exists upstream FAILS the check: the
#     skill would offer a brand it cannot fetch.
#   - a brand upstream that is missing from our index is only REPORTED: nothing
#     is broken, the offline menu is just behind. Upstream grows by several
#     brands a week, so failing on this made the weekly run permanently red.
#     Pass --strict to fail on it too, when refreshing the index.
#
# Brands listed under "Excluded from this index" are deliberately not offered
# and are skipped when comparing against upstream.
#
# Uses a blobless shallow
# clone (no API token, no rate limits, light download).
set -euo pipefail

STRICT=0
[ "${1:-}" = "--strict" ] && STRICT=1

REPO="https://github.com/VoltAgent/awesome-design-md.git"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
INDEX="$ROOT/skills/design-library/library-index.md"

[ -f "$INDEX" ] || { echo "ERROR: pinned index not found at $INDEX" >&2; exit 2; }

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "Cloning live library (blobless, shallow)…"
git clone --depth 1 --filter=blob:none --quiet "$REPO" "$tmp/lib"

live="$(ls "$tmp/lib/design-md" | sort -u)"
# Pinned slugs: list items of the form  - **Name** · `slug` · description
pinned="$(grep -oE '^- \*\*.+\*\* · `[^`]+`' "$INDEX" | sed -E 's/.*· `([^`]+)`.*/\1/' | sort -u)"

# Excluded slugs: deliberately not offered (e.g. gambling brands), listed in the
# index as  - excluded: `slug` — reason.  They are skipped in the comparison.
excluded="$(grep -oE '^- excluded: `[^`]+`' "$INDEX" | sed -E 's/.*`([^`]+)`.*/\1/' | sort -u || true)"

# An excluded slug must not also be pinned as an offered brand.
conflict="$(comm -12 <(echo "$pinned") <(echo "$excluded") | grep . || true)"
if [ -n "$conflict" ]; then
  echo "ERROR: slugs are both pinned and excluded in the index:" >&2
  echo "$conflict" | sed 's/^/  ! /' >&2
  exit 1
fi

if [ -n "$excluded" ]; then
  echo "Excluded by policy: $(echo "$excluded" | tr '\n' ' ')"
  live="$(comm -23 <(echo "$live") <(echo "$excluded"))"
fi

live_count="$(echo "$live" | grep -c . || true)"
pin_count="$(echo "$pinned" | grep -c . || true)"
echo "Live brands: $live_count   Pinned brands: $pin_count"

missing="$(comm -23 <(echo "$live") <(echo "$pinned") || true)"   # upstream, not in index
stale="$(comm -13 <(echo "$live") <(echo "$pinned") || true)"     # index, not upstream

failed=0
if [ -n "$stale" ]; then
  failed=1
  echo ""
  echo "FAIL — pinned index slugs no longer in the upstream library:"
  echo "$stale" | sed 's/^/  - /'
fi
if [ -n "$missing" ]; then
  missing_count="$(echo "$missing" | grep -c .)"
  echo ""
  echo "BEHIND — $missing_count upstream brand(s) not yet in the pinned index:"
  echo "$missing" | sed 's/^/  + /'
  if [ "$STRICT" -eq 1 ]; then
    failed=1
  elif [ -n "${GITHUB_ACTIONS:-}" ]; then
    # Shows as a yellow notice on the workflow run, without failing it.
    echo "::warning title=Design library index is behind::$missing_count upstream brand(s) are not in skills/design-library/library-index.md. Review them before adding: upstream is an outside collection."
  fi
fi

if [ "$failed" -ne 0 ]; then
  echo ""
  echo "Update skills/design-library/library-index.md, then re-run this check."
  exit 1
fi

if [ -n "$missing" ]; then
  echo ""
  echo "OK — every pinned brand still exists upstream (index is behind; see above)."
else
  echo "OK — pinned index matches the live library ($live_count brands)."
fi
