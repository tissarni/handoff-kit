#!/usr/bin/env bash
# The sandbox must switch off git's terminal prompt, both in the env -i environment the
# kit scripts run under and in the case's own. Without it the suite hangs when run from a
# shell: a git call against an https remote waits for a username on the terminal.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/../lib.sh"
sandbox_init
_sbx_env

inner="$(env -i "${SBX_ENV[@]}" bash -c 'printf %s "${GIT_TERMINAL_PROMPT-unset}"')"
[ "$inner" = 0 ] || fail "SBX_ENV leaves GIT_TERMINAL_PROMPT as '$inner', not 0"
[ "${GIT_TERMINAL_PROMPT-unset}" = 0 ] || fail "the case's own GIT_TERMINAL_PROMPT is '${GIT_TERMINAL_PROMPT-unset}', not 0"
echo ok
