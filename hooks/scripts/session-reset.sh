#!/bin/sh
# SessionStart after compaction: the records the agent had read are gone from
# its context, so forget that they were shown and let the guards show them again.
set -u

# shellcheck disable=SC1007
ZAVET="${CLAUDE_PLUGIN_ROOT:-$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)}/bin/zavet"
[ -x "$ZAVET" ] || exit 0

"$ZAVET" hook reset --flavor claude 2>/dev/null || exit 0
exit 0
