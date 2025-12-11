#!/usr/bin/env bash
set -euo pipefail

# Print the script path for clarity
echo "🛠️ Running script: $0"

# 1⃣ Determine branch (CLI arg → env var → default)
BRANCH="${1:-${EMQX_BRANCH:-release-61}}"
echo "🔍 Building EMQX branch: ${BRANCH}"

# 2⃣ Ensure we're in the emqx source tree
if [ -d emqx ]; then
  echo "📂 Entering existing emqx/ directory"
  cd emqx
  echo "🌐 Fetching and checking out ${BRANCH}"
  git fetch origin --prune
  git checkout "${BRANCH}"
  git pull origin "${BRANCH}"
else
  echo "📥 Cloning EMQX repository..."
  git clone https://github.com/emqx/emqx.git
  cd emqx
  git checkout "${BRANCH}"
fi

# 3⃣ Stop any running EMQX instance (ignore errors)
if pgrep -f '_build/emqx-enterprise/rel/emqx/bin/emqx' >/dev/null 2>&1; then
  echo "⏹️ Stopping running EMQX..."
  _build/emqx-enterprise/rel/emqx/bin/emqx stop || true
fi

# 4⃣ Clean previous build artifacts
echo "🧹 Cleaning previous build artifacts..."
make clean-all

# 5⃣ Build EMQX Enterprise
echo "🔨 Building emqx-enterprise..."
make emqx-enterprise

# 6⃣ Start EMQX
echo "🚀 Starting EMQX..."
_build/emqx-enterprise/rel/emqx/bin/emqx start

echo "✅ Build & startup complete on branch '${BRANCH}'. EMQX is now running."
