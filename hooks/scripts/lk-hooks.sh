#!/bin/bash
# LakumIA Framework Hooks
# Simple, no-dependency hook handlers using macOS system sounds

EVENT="$1"

case "$EVENT" in
  Stop|StopFailure)
    # Pleasant completion sound
    afplay /System/Library/Sounds/Glass.aiff 2>/dev/null &
    ;;
  SubagentStart)
    # Subtle notification
    afplay /System/Library/Sounds/Tink.aiff 2>/dev/null &
    ;;
  SubagentStop)
    # Agent completion
    afplay /System/Library/Sounds/Pop.aiff 2>/dev/null &
    ;;
  Elicitation)
    # User input needed — soft nudge
    afplay /System/Library/Sounds/Blow.aiff 2>/dev/null &
    ;;
  SessionStart)
    # No sound — just log
    ;;
esac
