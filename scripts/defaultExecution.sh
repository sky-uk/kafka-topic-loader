#!/usr/bin/env bash
set -euo pipefail

phase=$1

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
