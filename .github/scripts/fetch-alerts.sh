#!/bin/bash
# ============================================================
#  fetch-alerts.sh — Fetch open Dependabot alerts via GitHub API
# ============================================================
#  Usage:  ./fetch-alerts.sh [severity_filter]
#  Env:    GH_TOKEN, GITHUB_REPOSITORY
#  Output: JSON array of alerts to stdout
# ============================================================

set -euo pipefail

SEVERITY_FILTER="${1:-low}"
REPO="${GITHUB_REPOSITORY:?GITHUB_REPOSITORY env var is required}"

echo "🔍 Fetching Dependabot alerts for ${REPO}..." >&2
echo "   Severity filter: >= ${SEVERITY_FILTER}" >&2

# Fetch all open alerts
ALERTS=$(gh api \
  -H "Accept: application/vnd.github+json" \
  -H "X-GitHub-Api-Version: 2022-11-28" \
  "/repos/${REPO}/dependabot/alerts?state=open&sort=created&direction=desc&per_page=100" \
  2>/dev/null || echo "[]")

TOTAL=$(echo "$ALERTS" | jq 'length')
echo "   Found ${TOTAL} total open alerts" >&2

# Apply severity filter
case "$SEVERITY_FILTER" in
  critical)
    FILTER='select(.security_advisory.severity == "critical")'
    ;;
  high)
    FILTER='select(.security_advisory.severity == "critical" or .security_advisory.severity == "high")'
    ;;
  medium)
    FILTER='select(.security_advisory.severity != "low")'
    ;;
  low|*)
    FILTER='.'
    ;;
esac

FILTERED=$(echo "$ALERTS" | jq -c "[.[] | ${FILTER}]")
FILTERED_COUNT=$(echo "$FILTERED" | jq 'length')

echo "   ${FILTERED_COUNT} alerts match severity >= ${SEVERITY_FILTER}" >&2
echo "" >&2

# Output filtered alerts as JSON
echo "$FILTERED"
