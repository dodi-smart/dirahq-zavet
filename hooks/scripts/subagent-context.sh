#!/bin/sh
# SubagentStart: a subagent starts without the session's context, so give it a
# short decision index. Read-only helper types are skipped.
set -u

# shellcheck disable=SC1007
ZAVET="${CLAUDE_PLUGIN_ROOT:-$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)}/bin/zavet"
[ -x "$ZAVET" ] || exit 0

"$ZAVET" hook subagent --flavor claude 2>/dev/null || exit 0
exit 0
