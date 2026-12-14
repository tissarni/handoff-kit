#!/usr/bin/env bash
# A message from a Fable model is priced at the fable family's rates, not counted as unpriced.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$DIR/../lib.sh"
sandbox_init

T="$SANDBOX/tmp/33333333-3333-4333-8333-333333333333.jsonl"
python3 - "$T" <<'PY'
import json, sys
r = {"type": "assistant", "message": {"id": "m1", "model": "claude-fable-5-2",
     "usage": {"input_tokens": 10, "cache_creation_input_tokens": 1000,
               "cache_creation": {"ephemeral_1h_input_tokens": 1000},
               "cache_read_input_tokens": 1000, "output_tokens": 100}}}
open(sys.argv[1], 'w').write(json.dumps(r) + "\n")
PY
U() { env -i PATH=/usr/bin:/bin python3 "$SANDBOX/kit/handoff-usage.py" "$@"; }

OUT="$(U "$T" b1 run)"; RC=$?
[ "$RC" -eq 0 ] || fail "fable: exit $RC. Output: $OUT"
assert_eq "$OUT" 'USAGE b1 run turns=1 in=10 cw=1000 cr=1000 out=100 cost=0.0203' "fable"

echo ok
