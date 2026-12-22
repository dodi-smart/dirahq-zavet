#!/bin/sh
# PostToolUse on Read: name the decisions that guard the file just read.
#
# Once per decision per agent, titles only. The edit guard still holds the first
# edit; this lets the agent plan around a decision instead of meeting it late.
# Never blocks, and fails open like every hook here.
set -u

# shellcheck disable=SC1007
ZAVET="${CLAUDE_PLUGIN_ROOT:-$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)}/bin/zavet"
[ -x "$ZAVET" ] || exit 0

"$ZAVET" hook note-read --flavor claude 2>/dev/null || exit 0
exit 0
