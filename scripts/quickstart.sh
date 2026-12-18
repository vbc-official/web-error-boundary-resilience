#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="025"
SKILL_SLUG="web-error-boundary-resilience"
REPO_URL="https://github.com/vbc-official/web-error-boundary-resilience.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Critical User Flows" "Routes, widgets, and mutations requiring fault isolation, skeletons, or optimistic updates."
  printf '  - %s: %s\n' "Error Telemetry Stack" "Error reporting service (Sentry, Datadog, OpenTelemetry) and PII-scrubbing rules."
  printf '  - %s: %s\n' "Data & Mutation Layer" "TanStack Query, React 19 `useOptimistic`, Server Actions, or custom fetch layer."
  printf '  - %s: %s\n' "Recovery UX Standards" "Retry button behavior, offline/degraded banners, and stale-deployment reload prompts."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Tiered Error Boundary components with `resetKeys`, retry actions, and telemetry reporting."
  printf '%s\n' "2. [ ] Guarded `ChunkLoadError` recovery handler."
  printf '%s\n' "3. [ ] Dimension-matched skeleton components with zero CLS jump."
  printf '%s\n' "4. [ ] Tested optimistic mutation rollback with accessible error/retry toast."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
