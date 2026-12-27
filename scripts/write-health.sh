#!/bin/sh
# Writes health.json so the deployed build can be identified from outside.
#
# WHY THIS EXISTS
# catalyst-calendar is a Render STATIC SITE, so there is no server process and no
# /health route to add. The equivalent is a small file generated at build time and
# published with the site. Without it there is no way to tell which commit is live,
# and a push that was never deployed looks exactly like one that was.
#
# Render sets RENDER_GIT_COMMIT and RENDER_GIT_BRANCH during the build. Run by hand
# they are empty, so both fall back to "local".
#
# This runs as the site's buildCommand, so a failure here FAILS THE DEPLOY. It is
# deliberately trivial: no network, no dependencies, POSIX sh only, and it cannot
# fail on an unset variable.

set -eu

commit=$(printf '%s' "${RENDER_GIT_COMMIT:-}" | cut -c1-7)
branch="${RENDER_GIT_BRANCH:-}"
built=$(date -u +%Y-%m-%dT%H:%M:%SZ)

[ -n "$commit" ] || commit="local"
[ -n "$branch" ] || branch="local"

printf '{"ok":true,"commit":"%s","branch":"%s","built":"%s"}\n' \
  "$commit" "$branch" "$built" > health.json

echo "wrote health.json: commit=$commit branch=$branch built=$built"
