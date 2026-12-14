#!/usr/bin/env bash
# The §4 commands the launcher re-runs before a close get a session of their own, so they
# have no controlling terminal: a command that would ask a question on the terminal (git
# asking for a username) fails at once and cannot wait until the timeout.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/../lib.sh"
sandbox_init

B="$(make_brief testsub sess.md reported)"
cat >>"$B" <<'EOF'

## §4 Goal, and Done when

1. `python3 -c 'import os; print("sid", os.getsid(0))'` exits 0.

## §5 Step 0

Nothing.
EOF
REPORT="${B%.md}.report.md"
printf '=== COMPLETION REPORT ===\nbrief-revision: r1\noutcome: COMPLETE\naudit: 1 checked, 0 refuted, 0 unconfirmed\n--- NOT DONE ---\n- none\n=== END COMPLETION REPORT ===\n' >"$REPORT"
DW="${B%.md}.done-when.md"

OUT="$(launch close "$B" --backend claude 2>&1)"; RC=$?
[ "$RC" -eq 0 ] || fail "close exit $RC. Output:
$OUT"
assert_file "$DW"
theirs="$(/usr/bin/sed -n 's/^  | sid \([0-9][0-9]*\)$/\1/p' "$DW")"
mine="$(python3 -c 'import os; print(os.getsid(0))')"
[ -n "$theirs" ] || fail "no sid line in the results:
$(cat "$DW")"
[ "$theirs" != "$mine" ] || fail "the §4 command ran in this case's own session ($mine)"
echo ok
