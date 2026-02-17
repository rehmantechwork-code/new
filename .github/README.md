# 🤖 Dependabot Auto-Fixer Agent

> A fully automated GitHub Actions system that monitors Dependabot alerts, applies fixes, tests them in Docker containers, and creates tickets or notifications — **zero manual approval required**.

---

## 🏗️ Architecture

```
 ⏰ Schedule (every 6h)  ─┐
 📬 Dependabot PR opened ─┤──▶ 🔍 Fetch Alerts ──▶ 🔧 Apply Fix
 🖐️ Manual trigger ───────┘                            │
                                                        ▼
                                                 🐳 Run Tests
                                                 in Container
                                                   │       │
                                              ✅ Pass   ❌ Fail
                                                │         │
                                          🎫 Create    🔔 Create
                                          Ticket +     Notification
                                          Auto-merge   Issue + Label
```

---

## ⚡ Quick Setup

### 1. Copy to your repo

Copy the entire `.github/` folder into the **root** of your repository:

```bash
# From this project
cp -r .github/ /path/to/your-repo/.github/
```

### 2. Configure your project settings

Open `.github/workflows/dependabot-auto-fixer.yml` and edit the **4 variables** at the top:

```yaml
env:
  # ┌─────────────────────────────────────────────────────────┐
  # │  CONFIGURABLE VARIABLES — edit these for your project   │
  # └─────────────────────────────────────────────────────────┘

  # Your test command
  DEFAULT_TEST_COMMAND: "npm test"           # or: pytest, go test ./..., mvn test, dotnet test

  # Docker image matching your language
  DEFAULT_DOCKER_IMAGE: "node:20"            # or: python:3.12, golang:1.22, maven:3.9, etc.

  # Install dependencies command
  DEFAULT_INSTALL_COMMAND: "npm ci"          # or: pip install -r requirements.txt, go mod download

  # Minimum alert severity to auto-fix
  DEFAULT_SEVERITY: "low"                    # options: low, medium, high, critical
```

### 3. Configure Dependabot ecosystems

Edit `.github/dependabot.yml` — uncomment the ecosystems your project uses.

### 4. Create required labels

Create these labels in your GitHub repo (Settings → Labels):

| Label | Color | Description |
|-------|-------|-------------|
| `auto-fix` | `#0E8A16` | Auto-fixed by the agent |
| `verified` | `#1D76DB` | Fix verified by tests |
| `breaking-fix` | `#D93F0B` | Fix breaks tests |
| `needs-attention` | `#FBCA04` | Requires manual review |
| `dependencies` | `#0366D6` | Dependency updates |
| `scan-report` | `#C5DEF5` | Scheduled scan report |
| `priority:high` | `#B60205` | High priority |

### 5. Push and go!

```bash
git add .github/
git commit -m "🤖 Add Dependabot Auto-Fixer Agent"
git push
```

---

## 🔧 Configuration Examples

<details>
<summary><strong>Node.js / TypeScript</strong></summary>

```yaml
DEFAULT_TEST_COMMAND: "npm test"
DEFAULT_DOCKER_IMAGE: "node:20"
DEFAULT_INSTALL_COMMAND: "npm ci"
```
</details>

<details>
<summary><strong>Python</strong></summary>

```yaml
DEFAULT_TEST_COMMAND: "pytest -v"
DEFAULT_DOCKER_IMAGE: "python:3.12"
DEFAULT_INSTALL_COMMAND: "pip install -r requirements.txt"
```
</details>

<details>
<summary><strong>Go</strong></summary>

```yaml
DEFAULT_TEST_COMMAND: "go test ./..."
DEFAULT_DOCKER_IMAGE: "golang:1.22"
DEFAULT_INSTALL_COMMAND: "go mod download"
```
</details>

<details>
<summary><strong>Java (Maven)</strong></summary>

```yaml
DEFAULT_TEST_COMMAND: "mvn test"
DEFAULT_DOCKER_IMAGE: "maven:3.9-eclipse-temurin-21"
DEFAULT_INSTALL_COMMAND: "mvn dependency:resolve"
```
</details>

<details>
<summary><strong>.NET</strong></summary>

```yaml
DEFAULT_TEST_COMMAND: "dotnet test"
DEFAULT_DOCKER_IMAGE: "mcr.microsoft.com/dotnet/sdk:8.0"
DEFAULT_INSTALL_COMMAND: "dotnet restore"
```
</details>

<details>
<summary><strong>Rust</strong></summary>

```yaml
DEFAULT_TEST_COMMAND: "cargo test"
DEFAULT_DOCKER_IMAGE: "rust:1.76"
DEFAULT_INSTALL_COMMAND: "cargo build"
```
</details>

<details>
<summary><strong>PHP (Composer)</strong></summary>

```yaml
DEFAULT_TEST_COMMAND: "vendor/bin/phpunit"
DEFAULT_DOCKER_IMAGE: "php:8.3-cli"
DEFAULT_INSTALL_COMMAND: "composer install --no-interaction"
```
</details>

---

## 🔄 How It Works

### Path A — Dependabot PR Trigger

1. Dependabot opens a PR with a dependency update
2. The workflow automatically checks out the PR branch
3. Fetches PR metadata (package name, update type, severity)
4. Runs the full test suite inside a Docker container
5. **If tests pass** ✅ → Auto-approves, auto-merges, creates a ticket
6. **If tests fail** ❌ → Comments on PR, adds labels, creates a notification issue

### Path B — Scheduled Scan (every 6 hours)

1. Workflow fetches ALL open Dependabot alerts via the GitHub API
2. Filters by severity (configurable)
3. Checks if Dependabot PRs already exist for each alert
4. Creates a scan summary issue with all alert details
5. Individual alerts are processed when their PRs are opened

### Path C — Manual Trigger

1. Go to Actions → `🤖 Dependabot Auto-Fixer Agent` → Run workflow
2. Optionally override: test command, Docker image, auto-merge, severity filter
3. The workflow runs the same flow as Path B

---

## 📁 File Structure

```
.github/
├── dependabot.yml                          # Dependabot ecosystem config
├── workflows/
│   ├── dependabot-auto-fixer.yml           # Main orchestrator
│   ├── container-test.yml                  # Reusable: Docker test runner
│   └── notify-failure.yml                  # Reusable: GitHub notifications
├── scripts/
│   ├── fetch-alerts.sh                     # Fetch alerts from API
│   ├── apply-fix.sh                        # Apply version fix (multi-ecosystem)
│   ├── create-ticket.sh                    # Create GitHub Issue ticket
│   └── notify.sh                           # Send failure notifications
├── ISSUE_TEMPLATE/
│   └── dependabot-fix-ticket.md            # Template for auto-created tickets
└── README.md                               # This file
```

---

## 🔒 Required Permissions

The workflow uses `GITHUB_TOKEN` (automatically provided by GitHub Actions) with these permissions:

| Permission | Scope | Why |
|-----------|-------|-----|
| `contents: write` | Push merges | Auto-merge PRs |
| `pull-requests: write` | PR actions | Approve, comment, label PRs |
| `issues: write` | Issue actions | Create tickets and notifications |
| `security-events: read` | Dependabot | Read security alerts |

> No additional secrets are required. `GITHUB_TOKEN` handles everything.

---

## 🚨 FAQ

**Q: Will it merge dangerous updates without review?**
A: Only if your tests pass in the container. The safety net is your test suite — if tests fail, it creates a notification and does NOT merge.

**Q: Can I disable auto-merge?**
A: Yes. Set `auto_merge: false` when triggering manually, or remove the auto-merge step from the workflow.

**Q: What if I have multiple languages in one repo?**
A: Set your test command to run all test suites, e.g.: `DEFAULT_TEST_COMMAND: "npm test && pytest && go test ./..."`

**Q: How do I change the scan frequency?**
A: Edit the cron expression in `dependabot-auto-fixer.yml`: `cron: "0 */6 * * *"` (default: every 6 hours)

---

## 📜 License

MIT — Use freely in any project.
