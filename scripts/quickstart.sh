#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="220"
SKILL_SLUG="dat-log-event-taxonomy-tracking"
REPO_URL="https://github.com/vbc-official/dat-log-event-taxonomy-tracking.git"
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
  printf '  - %s: %s\n' "Product Surface & Journeys" "Core user flows (acquisition, onboarding, core action, billing) across Web/iOS/Android."
  printf '  - %s: %s\n' "Analytics Platform" "Target destination (PostHog, Amplitude, Mixpanel, Segment, BigQuery)."
  printf '  - %s: %s\n' "Key Questions" "Funnels, retention metrics, and feature adoption KPIs the tracking must answer."
  printf '  - %s: %s\n' "Privacy/PII Constraints" "GDPR/CCPA rules and prohibited fields (emails, raw tokens, credit cards)."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Structured Tracking Plan table (Event Name, Trigger, Source [Client/Server], Properties, Types, Required)."
  printf '%s\n' "2. [ ] Global context properties and user identity resolution specification."
  printf '%s\n' "3. [ ] PII redaction and governance rules."
  printf '%s\n' "4. [ ] Engineering QA verification checklist for staging tests."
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
