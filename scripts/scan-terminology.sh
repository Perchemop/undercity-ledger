#!/usr/bin/env bash
# Forbidden terminology scan (guide §2.7, Appendix B): fails when D&D/DDO
# vocabulary appears in tracked files. Research notes may name inspirations
# only in docs/inspiration.md at capability level, so that one file is
# exempt; everything else (shipped text, code comments, repo docs,
# marketing) must use the original terms.
#
# Dependency-free like the other scanners so the gate itself adds no
# supply-chain surface. Case-insensitive; word-boundary where sensible.
set -euo pipefail

cd "$(dirname "$0")/.."

# Terms are one per line; comments allowed. The scan script references the
# terms it scans for, so exclude itself from matching.
TERMS=(
    'Dungeons & Dragons'
    'D&D'
    'DDO'
    'armour class'
    'armor class'
    'saving throw'
    'prestige enhancement'
    'capstone'
    'hireling'
    'spell DC'
    'UMD'
    'action boost'
    'ransack'
    'named loot'
    'Eberron'
    'Forgotten Realms'
    'Underdark'
    'beholder'
    'mind flayer'
    'illithid'
)

# Note: 'feat', 'enhancement', 'favour/favor', 'evasion', 'fortification',
# 'concealment' are common English words; they are watched terms (guide
# App B) but cannot be banned by substring without flooding CI on docs.
# They are enforced at review time and by the shipped-text scan once the
# game text exists. The structurally distinctive terms above are machine-
# checked from bootstrap.

matches="$({
    git ls-files -z -- ':!*scan-terminology.sh' ':!docs/inspiration.md'
} | while IFS= read -r -d '' f; do
    [ -f "$f" ] || continue
    for term in "${TERMS[@]}"; do
        grep -HinF -- "$term" "$f" 2>/dev/null || true
    done
done)"

if [ -n "${matches//[[:space:]]/}" ]; then
    echo "ERROR: forbidden terminology present in tracked files (guide Appendix B):" >&2
    echo "$matches" >&2
    echo "Use the original terms (guide §2.7). docs/inspiration.md is the only allowed place, at capability level." >&2
    exit 1
fi

echo "terminology scan: clean (no forbidden terms outside docs/inspiration.md)"
