#!/usr/bin/env bash
# Marker check: verifies the guide §11 source-of-truth files and §8.3 PR
# template exist. Cheap structural gate; keeps a deletion of tracking files
# from merging unnoticed.
set -euo pipefail

cd "$(dirname "$0")/.."

required=(
    README.md
    AGENTS.md
    DECISIONS.md
    ROADMAP.md
    PROGRESS.md
    REQUIREMENTS_TRACEABILITY.md
    CHANGELOG.md
    ATTRIBUTION.md
    docs/project-brief.md
    docs/scope.md
    docs/inspiration.md
    docs/product-name.md
    docs/assumptions-and-questions.md
    docs/current-model-map.md
    docs/tokens.md
    docs/process-feedback.md
    docs/qc/checklist.md
    docs/qc/legal-checklist.md
    docs/assets/licence-manifest.md
    .github/PULL_REQUEST_TEMPLATE.md
    .github/workflows/ci.yml
    .github/workflows/release.yml
)

missing=0
for f in "${required[@]}"; do
    if [ ! -f "$f" ]; then
        echo "ERROR: required file missing: $f" >&2
        missing=1
    fi
done

if [ "$missing" -ne 0 ]; then
    echo "Guide §11/§12 marker check failed; restore or justify via DECISIONS.md." >&2
    exit 1
fi

echo "marker check: ok (${#required[@]} required files present)"
