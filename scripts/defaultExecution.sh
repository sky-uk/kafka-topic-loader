#!/usr/bin/env bash
set -euo pipefail

phase=$1

# sbt-ci-release only does a stable release when a CI tag env var is set, which Jenkins doesn't do
CI_COMMIT_TAG=$(git describe --tags --exact-match 2>/dev/null || true)
export CI_COMMIT_TAG

if [[ -n "${SBT_MAVEN_MIRROR_URL:-}" ]]; then
  sbt_repositories=$(mktemp)
  trap 'rm -f "${sbt_repositories}"' EXIT
  cat > "${sbt_repositories}" <<EOF
[repositories]
  local
  mirror: ${SBT_MAVEN_MIRROR_URL}
EOF
  sbt -Dsbt.repository.config="${sbt_repositories}" -Dsbt.override.build.repos=true "${phase}"
else
  sbt "${phase}"
fi
