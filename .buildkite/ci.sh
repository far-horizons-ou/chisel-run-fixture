#!/usr/bin/env bash
# The `ci` step of chisel-run-fixture (pipeline.yml), as the fh-ci user on shipyard-runner, on the host's Node 22: install,
# build, test. A branch build tests its merge with main, as GitHub's pull_request checkout did.
set -euo pipefail
export CI=true

if [ "${BUILDKITE_BRANCH:-}" != main ]; then
  head=$(git rev-parse HEAD)
  git fetch --quiet origin main
  git checkout --quiet --detach FETCH_HEAD
  git -c user.name="chisel-run-fixture ci" -c user.email=ci@chisel-run-fixture.invalid merge --quiet --no-ff --no-edit "$head" ||
    { echo "This branch conflicts with main: rebase it on main and push again." >&2; exit 1; }
fi

node --version
npm ci
npm run build
npm test
