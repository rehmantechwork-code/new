#!/bin/bash
# ============================================================
#  create-ticket.sh — Create a detailed GitHub Issue ticket
# ============================================================
#  Usage:  ./create-ticket.sh
#  Env:    GH_TOKEN, GITHUB_REPOSITORY, and the variables below
# ============================================================

set -euo pipefail

# Required env vars
DEPENDENCY="${DEPENDENCY_NAME:?DEPENDENCY_NAME is required}"
UPDATE_TYPE="${UPDATE_TYPE:-version-update}"
SEVERITY="${SEVERITY:-unknown}"
CVE_ID="${CVE_ID:-N/A}"
PR_NUM="${PR_NUMBER:?PR_NUMBER is required}"
PR_URL="${PR_URL:?PR_URL is required}"
PR_TITLE="${PR_TITLE:-Dependabot update}"
DOCKER_IMG="${DOCKER_IMAGE:-ubuntu:latest}"
INSTALL_CMD="${INSTALL_COMMAND:-N/A}"
TEST_CMD="${TEST_COMMAND:-N/A}"
REPO="${GITHUB_REPOSITORY:?GITHUB_REPOSITORY is required}"
RUN_URL="${RUN_URL:-}"

ISSUE_BODY=$(cat <<EOF
## 🤖 Automated Dependabot Fix — Applied & Verified

| Field | Details |
|-------|---------|
| **Dependency** | \`${DEPENDENCY}\` |
| **Update Type** | ${UPDATE_TYPE} |
| **Severity** | ${SEVERITY} |
| **CVE** | ${CVE_ID} |
| **Source PR** | [#${PR_NUM}](${PR_URL}) |
| **Status** | ✅ Tests passed — auto-merged |

### What happened

1. Dependabot detected a vulnerability / outdated dependency
2. PR **${PR_TITLE}** was automatically opened
3. The Auto-Fixer Agent ran the full test suite in a Docker container
4. All tests **passed** ✅
5. The PR was **auto-merged** and this ticket was created

### Test Environment

- **Docker Image**: \`${DOCKER_IMG}\`
- **Install Command**: \`${INSTALL_CMD}\`
- **Test Command**: \`${TEST_CMD}\`

### Verification Checklist

- [x] Dependency updated to patched version
- [x] Full test suite passed in container
- [x] PR auto-merged
- [x] Ticket created for tracking

---

> 🤖 *This ticket was automatically created by the Dependabot Auto-Fixer Agent.*
> *No human approval was required. Review the [workflow run](${RUN_URL}) if needed.*
EOF
)

gh issue create \
  --repo "${REPO}" \
  --title "🎫 [Auto-Fix] ${DEPENDENCY} — ${UPDATE_TYPE} (${SEVERITY})" \
  --body "${ISSUE_BODY}" \
  --label "auto-fix,dependencies,verified"

echo "✅ Ticket created for ${DEPENDENCY}"
