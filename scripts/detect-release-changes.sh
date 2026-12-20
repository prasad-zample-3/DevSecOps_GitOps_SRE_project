
#!/usr/bin/env bash

set -euo pipefail

AFTER_SHA="${1:?Current commit SHA is required}"

BEFORE_SHA=$(sed -nE \
    's/^[[:space:]]*newTag:[[:space:]]*"?([a-f0-9]{40})"?[[:space:]]*$/\1/p' \
    gitops/base/kustomization.yaml)

RELEASE_REQUIRED=false

if [[ ! "$BEFORE_SHA" =~ ^[a-f0-9]{40}$ ]] ||
   ! git cat-file -e "${BEFORE_SHA}^{commit}" 2>/dev/null; then

    echo "No valid release baseline found."
    RELEASE_REQUIRED=true

else
    echo "Release baseline: $BEFORE_SHA"
    echo "Validated commit: $AFTER_SHA"

    CHANGED_FILES=$(git diff --name-only "$BEFORE_SHA" "$AFTER_SHA")

    printf '%s\n' "$CHANGED_FILES"

    while IFS= read -r file; do
        case "$file" in
            devops-task-board/*|Dockerfile|.dockerignore|.github/workflows/release.yaml)
                RELEASE_REQUIRED=true
                break
                ;;
        esac
    done <<< "$CHANGED_FILES"
fi

echo "Release required: $RELEASE_REQUIRED"
echo "release_required=$RELEASE_REQUIRED" >> "$GITHUB_OUTPUT"
