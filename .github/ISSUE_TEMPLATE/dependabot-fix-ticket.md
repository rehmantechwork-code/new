---
name: "🎫 Dependabot Auto-Fix Ticket"
about: "Auto-created ticket for a verified Dependabot fix"
title: "🎫 [Auto-Fix] DEPENDENCY — UPDATE_TYPE"
labels: auto-fix, dependencies, verified
---

## 🤖 Automated Dependabot Fix — Applied & Verified

| Field | Details |
|-------|---------|
| **Dependency** | `DEPENDENCY_NAME` |
| **Update Type** | UPDATE_TYPE |
| **Severity** | SEVERITY |
| **CVE** | CVE_ID |
| **Source PR** | PR_LINK |
| **Status** | ✅ Tests passed — auto-merged |

### What happened

1. Dependabot detected a vulnerability / outdated dependency
2. A PR was automatically opened with the fix
3. The **Auto-Fixer Agent** ran the full test suite in a Docker container
4. All tests **passed** ✅
5. The PR was **auto-merged** and this ticket was created

### Test Environment

- **Docker Image**: `DOCKER_IMAGE`
- **Install Command**: `INSTALL_COMMAND`
- **Test Command**: `TEST_COMMAND`

### Verification

- [x] Dependency updated to patched version
- [x] Full test suite passed in container
- [x] PR auto-merged
- [x] Dependabot alert dismissed

---

> 🤖 *This ticket was automatically created by the Dependabot Auto-Fixer Agent.*
> *No human approval was required.*
