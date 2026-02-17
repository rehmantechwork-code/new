#!/bin/bash
# ============================================================
#  apply-fix.sh — Apply a dependency version fix
# ============================================================
#  Usage:  ./apply-fix.sh <package_name> <patched_version> <ecosystem>
#  This script attempts to bump the dependency to the patched
#  version in the appropriate manifest file.
# ============================================================

set -euo pipefail

PKG_NAME="${1:?Usage: apply-fix.sh <package_name> <patched_version> <ecosystem>}"
PATCHED_VERSION="${2:?Usage: apply-fix.sh <package_name> <patched_version> <ecosystem>}"
ECOSYSTEM="${3:?Usage: apply-fix.sh <package_name> <patched_version> <ecosystem>}"

echo "🔧 Applying fix: ${PKG_NAME} → ${PATCHED_VERSION} (${ECOSYSTEM})"

case "$ECOSYSTEM" in
  npm)
    if [ -f "package.json" ]; then
      echo "  📦 Updating package.json..."
      npm install "${PKG_NAME}@${PATCHED_VERSION}" --save 2>&1 || \
      npm install "${PKG_NAME}@${PATCHED_VERSION}" --save-dev 2>&1
      echo "  ✅ npm package updated"
    else
      echo "  ❌ No package.json found"
      exit 1
    fi
    ;;

  pip)
    if [ -f "requirements.txt" ]; then
      echo "  🐍 Updating requirements.txt..."
      sed -i "s/^${PKG_NAME}==.*/${PKG_NAME}==${PATCHED_VERSION}/" requirements.txt
      sed -i "s/^${PKG_NAME}>=.*/${PKG_NAME}>=${PATCHED_VERSION}/" requirements.txt
      echo "  ✅ pip requirement updated"
    elif [ -f "pyproject.toml" ]; then
      echo "  🐍 Updating pyproject.toml..."
      sed -i "s/\"${PKG_NAME}>=.*\"/\"${PKG_NAME}>=${PATCHED_VERSION}\"/" pyproject.toml
      sed -i "s/\"${PKG_NAME}==.*\"/\"${PKG_NAME}==${PATCHED_VERSION}\"/" pyproject.toml
      echo "  ✅ pyproject.toml updated"
    else
      echo "  ❌ No requirements.txt or pyproject.toml found"
      exit 1
    fi
    ;;

  gomod|go)
    if [ -f "go.mod" ]; then
      echo "  🔵 Updating Go module..."
      go get "${PKG_NAME}@v${PATCHED_VERSION}" 2>&1
      go mod tidy 2>&1
      echo "  ✅ Go module updated"
    else
      echo "  ❌ No go.mod found"
      exit 1
    fi
    ;;

  maven)
    if [ -f "pom.xml" ]; then
      echo "  ☕ Updating Maven dependency..."
      # Use Maven versions plugin if available, otherwise sed
      if command -v mvn &> /dev/null; then
        mvn versions:use-dep-version -Dincludes="${PKG_NAME}" -DdepVersion="${PATCHED_VERSION}" -DforceVersion=true 2>&1
      else
        sed -i "s/<version>.*<\/version>.*<!--.*${PKG_NAME}.*-->/<version>${PATCHED_VERSION}<\/version>/" pom.xml
      fi
      echo "  ✅ Maven dependency updated"
    else
      echo "  ❌ No pom.xml found"
      exit 1
    fi
    ;;

  nuget)
    if compgen -G "*.csproj" > /dev/null; then
      echo "  🟣 Updating NuGet package..."
      dotnet add package "${PKG_NAME}" --version "${PATCHED_VERSION}" 2>&1
      echo "  ✅ NuGet package updated"
    else
      echo "  ❌ No .csproj found"
      exit 1
    fi
    ;;

  composer)
    if [ -f "composer.json" ]; then
      echo "  🐘 Updating Composer package..."
      composer require "${PKG_NAME}:${PATCHED_VERSION}" 2>&1
      echo "  ✅ Composer package updated"
    else
      echo "  ❌ No composer.json found"
      exit 1
    fi
    ;;

  cargo)
    if [ -f "Cargo.toml" ]; then
      echo "  🦀 Updating Cargo dependency..."
      cargo update -p "${PKG_NAME}" 2>&1
      echo "  ✅ Cargo dependency updated"
    else
      echo "  ❌ No Cargo.toml found"
      exit 1
    fi
    ;;

  *)
    echo "  ⚠️  Unknown ecosystem: ${ECOSYSTEM}"
    echo "  Attempting generic version replacement..."
    grep -rl "${PKG_NAME}" . --include="*.json" --include="*.txt" --include="*.toml" --include="*.yml" --include="*.yaml" | head -5 | while read -r file; do
      echo "  📝 Checking ${file}..."
    done
    echo "  ⚠️  Manual intervention may be required"
    exit 1
    ;;
esac

echo ""
echo "✅ Fix applied: ${PKG_NAME} → ${PATCHED_VERSION}"
