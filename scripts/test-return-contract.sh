#!/usr/bin/env bash
# Fixture tests for hooks/check-return-contract. Runs the hook directly with crafted
# SubagentStop payloads and asserts on stdout and exit code. python3 only BUILDS payloads.
# Usage: bash scripts/test-return-contract.sh   (exit 0 = all cases pass)
set -u
cd "$(dirname "$0")/.." || exit 1
HOOK=hooks/check-return-contract
fails=0

# mk AGENT ACTIVE MESSAGE [ascii|utf8] -> SubagentStop payload on stdout
mk() {
  python3 -c '
import json, sys
a, act, m = sys.argv[1], sys.argv[2] == "true", sys.argv[3]
d = {"session_id": "s", "hook_event_name": "SubagentStop", "agent_id": "x", "agent_type": a,
     "stop_hook_active": act, "last_assistant_message": m, "background_tasks": []}
print(json.dumps(d, ensure_ascii=(len(sys.argv) < 5 or sys.argv[4] == "ascii")))' "$@"
}

# shape AGENT ACTIVE MESSAGE [with_effort] -> payload with the key set and order of a real
# SubagentStop payload (synthetic values); agent_type comes before background_tasks
shape() {
  python3 -c '
import json, sys
a, act, m = sys.argv[1], sys.argv[2] == "true", sys.argv[3]
d = {"session_id": "sess-0001", "transcript_path": "/t/main.jsonl", "cwd": "/w", "prompt_id": "p-0001",
     "permission_mode": "default", "agent_id": "ag-0001", "agent_type": a}
if len(sys.argv) > 4: d["effort"] = {"level": "high"}
d.update({"hook_event_name": "SubagentStop", "stop_hook_active": act, "agent_transcript_path": "/t/ag.jsonl",
          "last_assistant_message": m, "background_tasks": [], "session_crons": []})
print(json.dumps(d))' "$@"
}

# nested NESTED_TYPE MESSAGE -> payload where an object holding another agent_type comes
# before the top-level agent_type (comfanion:backend-developer)
nested() {
  python3 -c '
import json, sys
d = {"session_id": "s", "effort": {"agent_type": sys.argv[1]}, "agent_type": "comfanion:backend-developer",
     "stop_hook_active": False, "last_assistant_message": sys.argv[2]}
print(json.dumps(d))' "$@"
}

# check NAME PAYLOAD silent|block [REASON_SUBSTRING]
check() {
  local name="$1" payload="$2" want="$3" sub="${4:-}" out rc res
  out=$(printf '%s' "$payload" | /bin/bash "$HOOK" 2>/dev/null); rc=$?
  if [ "$rc" -ne 0 ]; then res="exit code $rc"
  elif [ "$want" = silent ]; then
    [ -z "$out" ] && res="" || res="expected no output, got: $out"
  elif [ -z "$out" ]; then res="expected block, got no output"
  else
    res=$(printf '%s' "$out" | python3 -c '
import json, sys
raw = sys.stdin.read()
if raw.count("\n") > 1: print("more than one line"); sys.exit()
d = json.loads(raw)
if list(d) != ["decision", "reason"] or d["decision"] != "block": print("bad object: " + raw); sys.exit()
if not d["reason"].startswith("Return contract incomplete: "): print("bad reason prefix"); sys.exit()
if not d["reason"].endswith(". End your reply with the Return contract block from your agent definition."): print("bad reason suffix"); sys.exit()
if sys.argv[1] not in d["reason"]: print("reason lacks [" + sys.argv[1] + "]: " + d["reason"])
' "$sub" 2>&1)
  fi
  if [ -z "$res" ]; then echo "PASS $name"; else echo "FAIL $name: $res"; fails=$((fails+1)); fi
}

DEV=comfanion:backend-developer
REV=comfanion:reviewer
FOOT=$'STATUS: DONE\nEVIDENCE:\n- `go test ./...` -> exit 0: ok\nCHANGED:\n- a.go:1-3 - fix'
HEAD=$'Did the work.\n\n'

check "a stop_hook_active true, no footer"        "$(mk $DEV true 'no footer here')" silent
check "b general-purpose, no footer"              "$(mk general-purpose false 'no footer here')" silent
check "c developer complete DONE footer"         "$(mk $DEV false "$HEAD$FOOT")" silent
check "d developer EVIDENCE none run"            "$(mk $DEV false $'STATUS: DONE\nEVIDENCE:\n- none run: docs only\nCHANGED:\n- none')" silent
check "e developer no STATUS"                    "$(mk $DEV false $'EVIDENCE:\n- x\nCHANGED:\n- none')" block "STATUS"
check "f developer DONE, no EVIDENCE"            "$(mk $DEV false $'STATUS: DONE\nCHANGED:\n- none')" block "EVIDENCE"
check "g developer DONE, EVIDENCE without dash"  "$(mk $DEV false $'STATUS: DONE\nEVIDENCE: ran tests\nCHANGED:')" block "dash"
check "h developer DONE, no CHANGED"             "$(mk $DEV false $'STATUS: DONE\nEVIDENCE:\n- x')" block "CHANGED"
check "i developer footer plus VERDICT"          "$(mk $DEV false "$FOOT"$'\nVERDICT: APPROVE')" block "VERDICT"
check "j reviewer DONE with VERDICT"             "$(mk $REV false "$FOOT"$'\nVERDICT: CHANGES_REQUESTED')" silent
check "k reviewer DONE, no VERDICT"              "$(mk $REV false "$FOOT")" block "VERDICT"
check "l reviewer VERDICT: APPROVED"             "$(mk $REV false "$FOOT"$'\nVERDICT: APPROVED')" block "VERDICT"
check "m NEEDS_CONTEXT with QUESTIONS"           "$(mk $DEV false $'STATUS: NEEDS_CONTEXT\nQUESTIONS:\n1. Which branch? - recommended: main')" silent
check "n NEEDS_CONTEXT without QUESTIONS"        "$(mk $DEV false $'STATUS: NEEDS_CONTEXT')" block "QUESTIONS"
check "o STATUS: BLOCKED alone"                  "$(mk $DEV false $'STATUS: BLOCKED')" silent
check "p indented STATUS"                        "$(mk $DEV false $'  STATUS: DONE\nEVIDENCE:\n- x\nCHANGED:\n- none')" block "STATUS"
check "p STATUS inside a line"                   "$(mk $DEV false $'text STATUS: DONE\nEVIDENCE:\n- x\nCHANGED:\n- none')" block "STATUS"
check "p keys indented, none at line start"      "$(mk $DEV false $'  STATUS: DONE\n  EVIDENCE:\n  - x\n  CHANGED:\n  - none')" block "STATUS"

TRICKY=$'He said "hi" and used C:\\dir\\file.\r\n\u00e9\u4e2d \u2713 non-ascii: \u043f\u0440\u0438\u0432\u0435\u0442\r\n'
check "q escapes + CRLF + unicode, footer ok (ascii JSON)" "$(mk $DEV false "$TRICKY${FOOT//$'\n'/$'\r\n'}")" silent
check "q escapes + CRLF + unicode, footer ok (utf8 JSON)"  "$(mk $DEV false "$TRICKY${FOOT//$'\n'/$'\r\n'}" utf8)" silent
check "q escapes + CRLF + unicode, no footer (ascii JSON)" "$(mk $DEV false "$TRICKY" )" block "STATUS"
check "q escapes + CRLF + unicode, no footer (utf8 JSON)"  "$(mk $DEV false "$TRICKY" utf8)" block "STATUS"
check "q message mentioning stop_hook_active text, no footer" "$(mk $DEV false 'quote: "stop_hook_active": true')" block "STATUS"
check "q unicode-escaped newline before STATUS"  '{"agent_type":"comfanion:tester","stop_hook_active":false,"last_assistant_message":"x\u000aSTATUS: BLOCKED"}' silent

check "r empty stdin"                            "" silent
check "r stdin not JSON"                         "this is not json {" silent
check "r truncated JSON"                         '{"agent_type":"comfanion:tester","last_assistant_message":"STATUS: DO' silent

# s: synthetic payloads with the key set and order of real SubagentStop payloads
check "s with effort: NEEDS_CONTEXT + QUESTIONS + 1."  "$(shape $DEV false $'STATUS: NEEDS_CONTEXT\nQUESTIONS:\n1. Which branch? - recommended: main' e)" silent
check "s without effort: no footer"                    "$(shape $DEV false 'Did the work, no footer.')" block "STATUS"
check "s stop_hook_active true: no retry"              "$(shape $DEV true 'Did the work, no footer.' e)" silent

# F1, F2, F4: footer shape rules
check "t NEEDS_CONTEXT, QUESTIONS with a dash line only" "$(mk $DEV false $'STATUS: NEEDS_CONTEXT\nQUESTIONS:\n- what?')" block "numbered"
check "t STATUS: FINISHED is not a status"             "$(mk $DEV false "${FOOT/STATUS: DONE/STATUS: FINISHED}")" block "STATUS"
check "t DONE, empty EVIDENCE, dash line under CHANGED" "$(mk $DEV false $'STATUS: DONE\nEVIDENCE:\nCHANGED:\n- a.py:1')" block "EVIDENCE"

# F5: role in doubt when agent_type values differ
check "u nested reviewer before developer, developer footer"  "$(nested comfanion:reviewer "$FOOT")" silent
check "u nested general-purpose before developer, no footer"  "$(nested general-purpose 'no footer here')" block "STATUS"
check "u nested reviewer before developer, footer + VERDICT"  "$(nested comfanion:reviewer "$FOOT"$'\nVERDICT: APPROVE')" silent

# G1-G3: text after the value, repeated EVIDENCE:, bullets and scope end
BUL=$'\nEVIDENCE:\n- x\nCHANGED:\n- none'
check "w STATUS: DONE with a note"                 "$(mk $DEV false $'STATUS: DONE (all criteria met)'"$BUL")" silent
check "w DONE_WITH_CONCERNS with a note"           "$(mk $DEV false $'STATUS: DONE_WITH_CONCERNS (see below)'"$BUL")" silent
check "w DONE_WITH_CONCERNS with a note, no CHANGED" "$(mk $DEV false $'STATUS: DONE_WITH_CONCERNS (see below)\nEVIDENCE:\n- x')" block "CHANGED"
check "w reviewer VERDICT with a note"             "$(mk $REV false "$FOOT"$'\nVERDICT: APPROVE (no findings above Minor)')" silent
check "w STATUS: DONEish"                          "$(mk $DEV false $'STATUS: DONEish'"$BUL")" block "STATUS"
check "w unfilled STATUS template"                 "$(mk $DEV false $'STATUS: DONE | DONE_WITH_CONCERNS | NEEDS_CONTEXT | BLOCKED'"$BUL")" block "STATUS"
check "w unfilled VERDICT template"                "$(mk $REV false $'STATUS: DONE\nVERDICT: APPROVE | CHANGES_REQUESTED | BLOCKED   (reviewer only)'"$BUL")" block "VERDICT"
check "w body line EVIDENCE: above the footer"     "$(mk $DEV false $'EVIDENCE: see the table below.\n\n'"$FOOT")" silent
check "x empty EVIDENCE in the footer after a body EVIDENCE with a bullet" "$(mk $DEV false $'EVIDENCE: see below\n- ran a thing\n\nSTATUS: DONE\nEVIDENCE:\nCHANGED:\n- none')" block "EVIDENCE"
check "w bullets indented two spaces"              "$(mk $DEV false $'STATUS: DONE\nEVIDENCE:\n  - x\nCHANGED:\n  - none')" silent
check "w star bullets"                             "$(mk $DEV false $'STATUS: DONE\nEVIDENCE:\n* x\nCHANGED:\n* none')" silent
check "w NOTE: line does not end EVIDENCE"         "$(mk $DEV false $'STATUS: DONE\nEVIDENCE:\nNOTE: flaky on CI\n- pytest -> exit 0\nCHANGED:\n- none')" silent
check "w indented numbered question"               "$(mk $DEV false $'STATUS: NEEDS_CONTEXT\nQUESTIONS:\n  1. Which branch? - recommended: main')" silent
check "w reviewer VERDICT note holding a pipe"     "$(mk $REV false "$FOOT"$'\nVERDICT: CHANGES_REQUESTED (2 Important | 3 Minor)')" silent
check "w STATUS note holding a pipe"               "$(mk $DEV false $'STATUS: DONE (unit | integration tests pass)'"$BUL")" silent
check "w STATUS: DONE|BLOCKED, no spaces"          "$(mk $DEV false $'STATUS: DONE|BLOCKED'"$BUL")" block "STATUS"
check "w developer VERDICT with a note"            "$(mk $DEV false "$FOOT"$'\nVERDICT: APPROVE (looks fine)')" block "VERDICT"

# F6: oversized reply is skipped, quickly
# Build the whole payload in Python to stay below Linux's per-argument limit.
BIG=$(python3 -c 'import json,sys; print(json.dumps({"agent_type":sys.argv[1],"stop_hook_active":False,"last_assistant_message":"x"*300000}))' "$DEV") || exit 1
t0=$SECONDS
check "v 300 KB message, no footer" "$BIG" silent
[ $((SECONDS - t0)) -lt 2 ] && echo "PASS v 300 KB run under 2 s" || { echo "FAIL v 300 KB run took $((SECONDS - t0)) s"; fails=$((fails+1)); }

if [ "$fails" -eq 0 ]; then echo "ALL PASS"; exit 0; fi
echo "$fails case(s) FAILED"; exit 1
