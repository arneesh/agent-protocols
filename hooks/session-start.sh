#!/bin/bash
# agent-protocols session start hook
# Injects the meta-skill discovery protocol into every new session.
#
# The output is built with a JSON encoder (jq, falling back to python3), never
# by string concatenation: SKILL.md contains quotes, backslashes and newlines
# that would otherwise produce invalid JSON ("Unterminated string").

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILLS_DIR="$(dirname "$SCRIPT_DIR")/skills"
META_SKILL="$SKILLS_DIR/using-agent-skills/SKILL.md"
PREFIX="agent-protocols loaded. Use the skill discovery flowchart to find the right protocol for your task."

emit() {
  # $1 = context text
  if command -v jq >/dev/null 2>&1; then
    jq -n --arg ctx "$1" \
      '{hookSpecificOutput: {hookEventName: "SessionStart", additionalContext: $ctx}}'
  else
    python3 -c 'import json,sys; print(json.dumps({"hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": sys.argv[1]}}))' "$1"
  fi
}

if [ -f "$META_SKILL" ]; then
  emit "$PREFIX

$(cat "$META_SKILL")"
else
  emit "agent-protocols: meta-skill not found. Protocols may still be available individually."
fi
