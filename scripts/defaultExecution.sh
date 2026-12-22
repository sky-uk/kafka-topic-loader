#!/usr/bin/env bash
set -euo pipefail

phase=$1

if [[ "${phase}" == "cdBuild" ]]; then
  # ci-release silently skips publishing without this
  if [[ -z "${PGP_SECRET:-}" ]]; then
    echo "PGP_SECRET is not set, refusing to run cdBuild" >&2
    exit 1
  fi

  checkout_status=$(git status --porcelain)
  if [[ -n "${checkout_status}" ]]; then
    echo "Checkout is dirty, refusing to run cdBuild:" >&2
    git status --short >&2
    exit 1
  fi

  # Same pattern sbt-dynver uses to pick the version
  release_tags=$(git tag --points-at HEAD --list 'v[0-9]*')
  if (( $(awk 'NF' <<< "${release_tags}" | wc -l) > 1 )); then
    echo "Multiple release tags on HEAD, refusing to run cdBuild:" >&2
    echo "${release_tags}" >&2
    exit 1
  fi

  # sbt-ci-release only does a stable release when a CI tag env var is set, which Jenkins doesn't do
  export CI_COMMIT_TAG="${release_tags}"
fi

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
